// This class contact with backend
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:gamevault/config/api_config.dart';

// Error message to user
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});
  bool get isNetworkError => statusCode == null;

  @override
  String toString() => message;
}

class ApiService {
  //  This method will builds request headers and adds the login token when we have one
  Map<String, String> _headers(String? token) => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  Future<dynamic> get(String path, {String? token}) =>
      _send(() => http.get(_uri(path), headers: _headers(token)));

  Future<dynamic> post(String path, {Map<String, dynamic>? body, String? token}) =>
      _send(() => http.post(_uri(path),
          headers: _headers(token), body: jsonEncode(body ?? {})));

  Future<dynamic> put(String path, {Map<String, dynamic>? body, String? token}) =>
      _send(() => http.put(_uri(path),
          headers: _headers(token), body: jsonEncode(body ?? {})));

  Future<dynamic> delete(String path, {String? token}) =>
      _send(() => http.delete(_uri(path), headers: _headers(token)));

  // This method will Sends the request, then turns every outcome into  data or ApiException error
  Future<dynamic> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(const Duration(seconds: 15));
      final data = response.body.isNotEmpty ? jsonDecode(response.body) : null;

      // success response
      if (response.statusCode >= 200 && response.statusCode < 300) return data;

      // using backend error message fields
      final message = (data is Map && data['message'] != null)
          ? data['message'].toString()
          : 'Something went wrong';

      throw ApiException(message, statusCode: response.statusCode);
    } on SocketException {
      throw ApiException('Cannot reach the server. Check your connection.');
    } on http.ClientException {
      throw ApiException('Cannot reach the server. Check your connection.');
    } on TimeoutException {
      throw ApiException('The server took too long to respond.');
    } on FormatException {
      throw ApiException('Unexpected response from the server.');
    }

  }
}