// This file will saves and reads lists of data on the device offline
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalCacheService {
  // Saves any JSON value
  Future<void> saveJson(String key, Object value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(value));
  }

  //This function will reads a saved list of maps
  Future<List<Map<String, dynamic>>> readList(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(key);
    if (text == null) return [];
    try {
      final decoded = jsonDecode(text) as List<dynamic>;
      return decoded.map((item) => Map<String, dynamic>.from(item as Map)).toList();
    } catch (_) {
      return [];
    }
  }
}