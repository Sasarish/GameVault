// This provider handles  wishlist and works offline.
import 'package:flutter/foundation.dart';
import 'package:gamevault/models/game_model.dart';
import 'package:gamevault/repositories/wishlist_repository.dart';
import 'package:gamevault/services/api_service.dart';

// wishlist status changes
enum WishlistChange { synced, savedOffline, failed }

class WishlistProvider extends ChangeNotifier {
  final WishlistRepository _repository = WishlistRepository();

  String? _token;
  String? _userId;
  // loading of the saved copy
  Future<void>? _restoring;
  List<Game> _items = [];
  //New changes waiting to be sent
  List<Map<String, String>> _pending = [];
  bool _isLoading = false;
  String? _errorMessage;


  List<Game> get items => _items.reversed.toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get pendingCount => _pending.length;

  bool contains(String gameId) => _items.any((g) => g.id == gameId);

  // Called by ProxyProvider when the login status changes
  void updateSession(String? token, String? userId) {
    if (token == _token && userId == _userId) return;
    final userChanged = userId != _userId;
    _token = token;
    _userId = userId;

    if (userChanged) {
      _items = [];
      _pending = [];
      _restoring = null;
      _errorMessage = null;
      _isLoading = false;
    }
  }

  // This function will Loads the wishlist and the pending changes saved on the device
  Future<void> _restoreFromStorage() => _restoring ??= _readStorage();

  Future<void> _readStorage() async {
    final userId = _userId;
    if (userId == null) return;

    final savedItems = await _repository.readCachedWishlist(userId);
    final savedPending = await _repository.readPending(userId);

    if (userId != _userId) return;
    _items = savedItems;
    _pending = savedPending;
  }

  // This function will send the waiting changes to the server.
  Future<bool> _syncPending(String token, String userId) async {
    while (_pending.isNotEmpty) {
      final change = _pending.first;
      try {
        if (change['action'] == 'add') {
          await _repository.addGame(token, change['gameId']!);
        } else {
          await _repository.removeGame(token, change['gameId']!);
        }
      } on ApiException catch (e) {
        final status = e.statusCode;
        final rejected = status != null && status >= 400 && status < 500 && status != 401;
        if (!rejected) return false;
      } catch (_) {
        return false;
      }
      _pending.remove(change);
      await _repository.savePending(userId, _pending);
    }
    return true;
  }

  // This function will displays the saved wishlist first
  Future<void> loadWishlist() async {
    final token = _token;
    final userId = _userId;
    if (token == null || userId == null) return;

    _isLoading = true;
    _errorMessage = null;
    await _restoreFromStorage();
    notifyListeners();

    try {
      final allSent = await _syncPending(token, userId);
      if (allSent) {
        _items = await _repository.fetchWishlist(token);
        await _repository.saveCachedWishlist(userId, _items);
      }
    } on ApiException catch (e) {
      if (!e.isNetworkError) _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Could not load your wishlist. Please try again.';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Adds the game
  Future<WishlistChange> toggle(Game game) async {
    final token = _token;
    final userId = _userId;
    if (token == null || userId == null) return WishlistChange.failed;

    await _restoreFromStorage();
    final wasSaved = contains(game.id);

    // step1 = Change the local list at once
    if (wasSaved) {
      _items.removeWhere((g) => g.id == game.id);
    } else {
      _items.add(game);
    }

    // step 2 Queue the change
    _pending.removeWhere((change) => change['gameId'] == game.id);
    _pending.add({'action': wasSaved ? 'remove' : 'add', 'gameId': game.id});
    notifyListeners();
    await _repository.saveCachedWishlist(userId, _items);
    await _repository.savePending(userId, _pending);

    // step 3 Try to send the queue
    final allSent = await _syncPending(token, userId);
    return allSent ? WishlistChange.synced : WishlistChange.savedOffline;
  }
}