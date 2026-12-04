//This class will fetches news from the API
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
}