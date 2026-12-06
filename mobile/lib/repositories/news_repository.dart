// This class fetches news  and keeps an offline copy for offline use
import 'package:gamevault/models/news_model.dart';
import 'package:gamevault/services/api_service.dart';
import 'package:gamevault/services/local_cache_service.dart';

class NewsRepository {
  final ApiService _api = ApiService();
  final LocalCacheService _cache = LocalCacheService();
  static const _cacheKey = 'cache_news';

  Future<List<NewsArticle>> fetchNews(String token) async {
    final data = await _api.get('/news', token: token);
    final articles = (data as List<dynamic>)
        .map((item) => NewsArticle.fromJson(item as Map<String, dynamic>))
        .toList();
    await saveCachedNews(articles);
    return articles;
  }

  Future<List<NewsArticle>> readCachedNews() async {
    final saved = await _cache.readList(_cacheKey);
    return saved.map(NewsArticle.fromJson).toList();
  }

  Future<void> saveCachedNews(List<NewsArticle> articles) =>
      _cache.saveJson(_cacheKey, articles.map((a) => a.toJson()).toList());

  // Admin functions
  Future<NewsArticle> createNews(String token, Map<String, dynamic> data) async {
    final json = await _api.post('/news', body: data, token: token);
    return NewsArticle.fromJson(json as Map<String, dynamic>);
  }

  Future<NewsArticle> updateNews(String token, String id, Map<String, dynamic> data) async {
    final json = await _api.put('/news/$id', body: data, token: token);
    return NewsArticle.fromJson(json as Map<String, dynamic>);
  }

  Future<void> deleteNews(String token, String id) async {
    await _api.delete('/news/$id', token: token);
  }
}