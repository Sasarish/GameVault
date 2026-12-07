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

  // True = if the list came from the device, not the server
  bool _isShowingSavedData = false;
  bool get isShowingSavedData => _isShowingSavedData;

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
    _isShowingSavedData = false;
    if (token == null) {
      // If user logged out, then all data will forget
      _games = [];
      _errorMessage = null;
      _isLoading = false;
    }
  }

  // Loads the all games from the server
  //If server connection failed, the saved copy stays on screen.
  Future<void> loadGames() async {
    final token = _token;
    if (token == null) return;

    _isLoading = true;
    _errorMessage = null;

    // Displays the saved copy
    if (_games.isEmpty) {
      _games = await _repository.readCachedGames();
    }
    notifyListeners();

    try {
      // Refresh the saved copy refreshes the saved copy
      _games = await _repository.fetchGames(token);
      _isShowingSavedData = false;
    } on ApiException catch (e) {
      if (e.isNetworkError && _games.isNotEmpty) {
        _isShowingSavedData = true;
      } else {
        _errorMessage = e.message;
      }
    } catch (_) {
      _errorMessage = 'Could not load games. Please try again.';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Admin functions

  Future<String?> addGame(Map<String, dynamic> data) async {
    final token = _token;
    if (token == null) return 'You are not logged in.';
    try {
      final game = await _repository.createGame(token, data);
      _games.insert(0, game);
      notifyListeners();
      await _repository.saveCachedGames(_games);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not save the game. Please try again.';
    }
  }

  Future<String?> updateGame(String id, Map<String, dynamic> data) async {
    final token = _token;
    if (token == null) return 'You are not logged in.';
    try {
      final updated = await _repository.updateGame(token, id, data);
      final index = _games.indexWhere((g) => g.id == id);
      if (index != -1) _games[index] = updated;
      notifyListeners();
      await _repository.saveCachedGames(_games);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not update the game. Please try again.';
    }
  }

  Future<String?> deleteGame(String id) async {
    final token = _token;
    if (token == null) return 'You are not logged in.';
    try {
      await _repository.deleteGame(token, id);
      _games.removeWhere((g) => g.id == id);
      notifyListeners();
      await _repository.saveCachedGames(_games);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not delete the game. Please try again.';
    }
  }
}