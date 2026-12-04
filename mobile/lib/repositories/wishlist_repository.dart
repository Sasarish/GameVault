
//This file will call wishlist API .
import 'package:gamevault/models/game_model.dart';
import 'package:gamevault/services/api_service.dart';

class WishlistRepository {
  final ApiService _api = ApiService();

  Future<List<Game>> fetchWishlist(String token) async =>
      _parse(await _api.get('/wishlist', token: token));

  Future<List<Game>> addGame(String token, String gameId) async =>
      _parse(await _api.post('/wishlist/$gameId', token: token));

  Future<List<Game>> removeGame(String token, String gameId) async =>
      _parse(await _api.delete('/wishlist/$gameId', token: token));

  // This function will converts the recieved json list into Game objects
  List<Game> _parse(dynamic data) => (data as List<dynamic>)
      .map((item) => Game.fromJson(item as Map<String, dynamic>))
      .toList();
}