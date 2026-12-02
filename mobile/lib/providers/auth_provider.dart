
// This file handle the login state. Widgets changes and rebuild
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gamevault/models/user_model.dart';
import 'package:gamevault/services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  UserModel? _user;
  String? _token;
  bool _isLoading = false;
  bool _isInitialising = true;
  String? _errorMessage;

  // Read only access for the screens. cannot modify
  UserModel? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isInitialising => _isInitialising;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _token != null && _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;

  // This will called when the app start and restores the saved login details from the phone.
  // It will not contact the server. Therefore, the app also opens when offline.
  Future<void> loadSavedLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('token');
    final savedUser = prefs.getString('user');

    if (savedToken != null && savedUser != null) {
      try {
        _user = UserModel.fromJson(jsonDecode(savedUser));
        _token = savedToken;
      } catch (_) {
        //If the saved data was corrupted it will start fresh
        await prefs.remove('token');
        await prefs.remove('user');
      }
    }
    _isInitialising = false;
    notifyListeners();
  }

  Future<bool> login(String identifier, String password) =>
      _authenticate('/auth/login', {'identifier': identifier, 'password': password});

  Future<bool> register(String username, String email, String password) =>
      _authenticate('/auth/register',
          {'username': username, 'email': email, 'password': password});

  // login and register will return a token and a user.
  // Returns true on success, false on failure.
  Future<bool> _authenticate(String path, Map<String, dynamic> body) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _api.post(path, body: body);
      _token = data['token'] as String;
      _user = UserModel.fromJson(data['user']);
      await _saveLogin();
      _isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Saves the token and user on the phone locally.
  Future<void> _saveLogin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', _token!);
    await prefs.setString('user', jsonEncode(_user!.toJson()));
  }

  // Clears everything and redirect to login screen
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user');
    _token = null;
    _user = null;
    notifyListeners();
  }
}