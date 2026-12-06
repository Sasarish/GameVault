// This file handles the wishlist API calls and the wishlist  will be saved on the device.
import 'package:gamevault/models/game_model.dart';
import 'package:gamevault/services/api_service.dart';
import 'package:gamevault/services/local_cache_service.dart';

class WishlistRepository {
  final ApiService _api = ApiService();
  final LocalCacheService _cache = LocalCacheService();

  // Server calls
  Future<List<Game>> fetchWishlist(String token) async =>
      _parse(await _api.get('/wishlist', token: token));

  Future<List<Game>> addGame(String token, String gameId) async =>
      _parse(await _api.post('/wishlist/$gameId', token: token));

  Future<List<Game>> removeGame(String token, String gameId) async =>
      _parse(await _api.delete('/wishlist/$gameId', token: token));

  List<Game> _parse(dynamic data) => (data as List<dynamic>)
      .map((item) => Game.fromJson(item as Map<String, dynamic>))
      .toList();

  // Wishlist List will saved on the device
  Future<List<Game>> readCachedWishlist(String userId) async {
    final saved = await _cache.readList('cache_wishlist_$userId');
    return saved.map(Game.fromJson).toList();
  }

  Future<void> saveCachedWishlist(String userId, List<Game> games) =>
      _cache.saveJson('cache_wishlist_$userId', games.map((g) => g.toJson()).toList());

  // Changes will be made while offline that, still need to be sent to the server.
  Future<List<Map<String, String>>> readPending(String userId) async {
    final saved = await _cache.readList('pending_wishlist_$userId');
    try {
      return saved
          .map((item) => {
        'action': item['action'] as String,
        'gameId': item['gameId'] as String,
      })
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> savePending(String userId, List<Map<String, String>> pending) =>
      _cache.saveJson('pending_wishlist_$userId', pending);
}