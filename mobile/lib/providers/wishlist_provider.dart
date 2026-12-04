// This file handles the logged-in customer's wishlist. (CRUD operation)
import 'package:flutter/foundation.dart';
import 'package:gamevault/models/game_model.dart';
import 'package:gamevault/repositories/wishlist_repository.dart';
import 'package:gamevault/services/api_service.dart';

class WishlistProvider extends ChangeNotifier {
  final WishlistRepository _repository = WishlistRepository();

  String? _token;
  List<Game> _items = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Newest saved game will displays on top
  List<Game> get items => _items.reversed.toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Is this game already in the wishlist?
  bool contains(String gameId) => _items.any((g) => g.id == gameId);

  // This function will call when the login status change
  void updateToken(String? token) {
    if (token == _token) return;
    _token = token;
    if (token == null) {
      _items = [];
      _errorMessage = null;
      _isLoading = false;
    }
  }

  Future<void> loadWishlist() async {
    final token = _token;
    if (token == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _repository.fetchWishlist(token);
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Could not load your wishlist. Please try again.';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Adds the game if it is not saved, removes it if it is.
  // Returns true if the server accepted the change.
  Future<bool> toggle(Game game) async {
    final token = _token;
    if (token == null) return false;

    final wasSaved = contains(game.id);
    final previous = List<Game>.from(_items); // backup in case we must undo

    // 1) Update the screen straight away
    if (wasSaved) {
      _items.removeWhere((g) => g.id == game.id);
    } else {
      _items.add(game);
    }
    _errorMessage = null;
    notifyListeners();

    // 2) Tell the server; use its answer as the truth
    try {
      _items = wasSaved
          ? await _repository.removeGame(token, game.id)
          : await _repository.addGame(token, game.id);
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Could not update your wishlist.';
    }

    // 3) Failed: undo the change
    _items = previous;
    notifyListeners();
    return false;
  }
}