// This file works between the providers and the API.
import 'package:gamevault/models/game_model.dart';
import 'package:gamevault/services/api_service.dart';

class GameRepository {
  final ApiService _api = ApiService();

  // This function will fetch every game from the server and converts the JSON into Game objects
  Future<List<Game>> fetchGames(String token) async {
    final data = await _api.get('/games', token: token);
    return (data as List<dynamic>)
        .map((item) => Game.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  //Admin functions

  // Creates game
  Future<Game> createGame(String token, Map<String, dynamic> data) async {
    final json = await _api.post('/games', body: data, token: token);
    return Game.fromJson(json as Map<String, dynamic>);
  }

  // Updates game
  Future<Game> updateGame(String token, String id, Map<String, dynamic> data) async {
    final json = await _api.put('/games/$id', body: data, token: token);
    return Game.fromJson(json as Map<String, dynamic>);
  }

  Future<void> deleteGame(String token, String id) async {
    await _api.delete('/games/$id', token: token);
  }
}