// Holds the list of games and handles the error for whole application
import 'package:flutter/foundation.dart';
import 'package:gamevault/models/game_model.dart';
import 'package:gamevault/repositories/game_repository.dart';
import 'package:gamevault/services/api_service.dart';

class GamesProvider extends ChangeNotifier {
  final GameRepository _repository = GameRepository();

  String? _token;
  List<Game> _games = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Game> get allGames => _games;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Already released games
  List<Game> get releasedGames => _games.where((g) => !g.isUpcoming).toList();

  // Upcoming games
  List<Game> get upcomingGames {
    final list = _games.where((g) => g.isUpcoming).toList();
    list.sort((a, b) => _compareDates(a.releaseDate, b.releaseDate));
    return list;
  }

  // The 10 highly rated  games
  List<Game> get topRated {
    final list = releasedGames..sort((a, b) => b.rating.compareTo(a.rating));
    return list.take(10).toList();
  }

  // The 10 most recently released games
  List<Game> get newReleases {
    final list = releasedGames
      ..sort((a, b) => _compareDates(b.releaseDate, a.releaseDate));
    return list.take(10).toList();
  }

  // All game genres eg: action, horror
  List<String> get genres {
    final set = releasedGames.map((g) => g.genre).toSet().toList();
    set.sort();
    return set;
  }

  // Search by title or folter the game by genre
  List<Game> filterReleased({String query = '', String? genre}) {
    final q = query.trim().toLowerCase();
    return releasedGames.where((g) {
      final matchesGenre = genre == null || g.genre.toLowerCase() == genre.toLowerCase();
      final matchesQuery = q.isEmpty || g.title.toLowerCase().contains(q);
      return matchesGenre && matchesQuery;
    }).toList();
  }

  // Compares two dates
  int _compareDates(DateTime? a, DateTime? b) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    return a.compareTo(b);
  }

  // If login status change, then this function will called automatically
  void updateToken(String? token) {
    if (token == _token) return;
    _token = token;
    if (token == null) {
      // If user logged out, then all data will forget
      _games = [];
      _errorMessage = null;
      _isLoading = false;
    }
  }

  // Loads the all games from the server
  Future<void> loadGames() async {
    final token = _token;
    if (token == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _games = await _repository.fetchGames(token);
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Could not load games. Please try again.';
    }

    _isLoading = false;
    notifyListeners();
  }
}