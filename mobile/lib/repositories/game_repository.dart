// This file work between the providers and the API.
import 'package:gamevault/models/game_model.dart';
import 'package:gamevault/services/api_service.dart';

class GameRepository {
  final ApiService _api = ApiService();

  // This function will fetches every game from the server and converts the JSON into Game objects
  Future<List<Game>> fetchGames(String token) async {
    final data = await _api.get('/games', token: token);
    return (data as List<dynamic>)
        .map((item) => Game.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}