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

  Future<void> loadNews() async {
    final token = _token;
    if (token == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _articles = await _repository.fetchNews(token);
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Could not load news. Please try again.';
    }

    _isLoading = false;
    notifyListeners();
  }
}