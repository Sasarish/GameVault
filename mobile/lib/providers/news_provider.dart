// This file holds the list of news articles and the loading/error state.
import 'package:flutter/foundation.dart';
import 'package:gamevault/models/news_model.dart';
import 'package:gamevault/repositories/news_repository.dart';
import 'package:gamevault/services/api_service.dart';

class NewsProvider extends ChangeNotifier {
  final NewsRepository _repository = NewsRepository();

  String? _token;
  List<NewsArticle> _articles = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<NewsArticle> get articles => _articles;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // This function will called when login status changes
  void updateToken(String? token) {
    if (token == _token) return;
    _token = token;
    if (token == null) {
      _articles = [];
      _errorMessage = null;
      _isLoading = false;
    }
  }

  // Loads the news = first show the saved copy, then refresh from the server
  Future<void> loadNews() async {
    final token = _token;
    if (token == null) return;

    _isLoading = true;
    _errorMessage = null;

    if (_articles.isEmpty) {
      _articles = await _repository.readCachedNews();
    }
    notifyListeners();

    try {
      _articles = await _repository.fetchNews(token);
    } on ApiException catch (e) {
      // Offline status = displays saved articles on screen
      if (!(e.isNetworkError && _articles.isNotEmpty)) _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Could not load news. Please try again.';
    }

    _isLoading = false;
    notifyListeners();
  }

  //Admin functions

  Future<String?> addNews(Map<String, dynamic> data) async {
    final token = _token;
    if (token == null) return 'You are not logged in.';
    try {
      final article = await _repository.createNews(token, data);
      _articles.insert(0, article);
      notifyListeners();
      await _repository.saveCachedNews(_articles);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not save the article. Please try again.';
    }
  }

  Future<String?> updateNews(String id, Map<String, dynamic> data) async {
    final token = _token;
    if (token == null) return 'You are not logged in.';
    try {
      final updated = await _repository.updateNews(token, id, data);
      final index = _articles.indexWhere((a) => a.id == id);
      if (index != -1) _articles[index] = updated;
      notifyListeners();
      await _repository.saveCachedNews(_articles);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not update the article. Please try again.';
    }
  }

  Future<String?> deleteNews(String id) async {
    final token = _token;
    if (token == null) return 'You are not logged in.';
    try {
      await _repository.deleteNews(token, id);
      _articles.removeWhere((a) => a.id == id);
      notifyListeners();
      await _repository.saveCachedNews(_articles);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not delete the article. Please try again.';
    }
  }
}