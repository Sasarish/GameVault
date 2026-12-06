// This file is works between the providers and the API, and keeps an offline copy for offline use.
import 'package:gamevault/models/game_model.dart';
import 'package:gamevault/services/api_service.dart';
import 'package:gamevault/services/local_cache_service.dart';

class GameRepository {
  final ApiService _api = ApiService();
  final LocalCacheService _cache = LocalCacheService();
  static const _cacheKey = 'cache_games';

  // This function will fetches every game from the server and will saves a copy for offline use
  Future<List<Game>> fetchGames(String token) async {
    final data = await _api.get('/games', token: token);
    final games = (data as List<dynamic>)
        .map((item) => Game.fromJson(item as Map<String, dynamic>))
        .toList();
    await saveCachedGames(games);
    return games;
  }

  // This is the saved copy
  Future<List<Game>> readCachedGames() async {
    final saved = await _cache.readList(_cacheKey);
    return saved.map(Game.fromJson).toList();
  }

  Future<void> saveCachedGames(List<Game> games) =>
      _cache.saveJson(_cacheKey, games.map((g) => g.toJson()).toList());

  // Admin functions
  Future<Game> createGame(String token, Map<String, dynamic> data) async {
    final json = await _api.post('/games', body: data, token: token);
    return Game.fromJson(json as Map<String, dynamic>);
  }

  Future<Game> updateGame(String token, String id, Map<String, dynamic> data) async {
    final json = await _api.put('/games/$id', body: data, token: token);
    return Game.fromJson(json as Map<String, dynamic>);
  }

  Future<void> deleteGame(String token, String id) async {
    await _api.delete('/games/$id', token: token);
  }
}