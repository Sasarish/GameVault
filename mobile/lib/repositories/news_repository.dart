// This file will fetches and changes news through the API
import 'package:gamevault/models/news_model.dart';
import 'package:gamevault/services/api_service.dart';

class NewsRepository {
  final ApiService _api = ApiService();

  Future<List<NewsArticle>> fetchNews(String token) async {
    final data = await _api.get('/news', token: token);
    return (data as List<dynamic>)
        .map((item) => NewsArticle.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // Admin functions

  //Create news
  Future<NewsArticle> createNews(String token, Map<String, dynamic> data) async {
    final json = await _api.post('/news', body: data, token: token);
    return NewsArticle.fromJson(json as Map<String, dynamic>);
  }

  //Update news
  Future<NewsArticle> updateNews(String token, String id, Map<String, dynamic> data) async {
    final json = await _api.put('/news/$id', body: data, token: token);
    return NewsArticle.fromJson(json as Map<String, dynamic>);
  }

  //Delete news
  Future<void> deleteNews(String token, String id) async {
    await _api.delete('/news/$id', token: token);
  }
}