import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/app_exception.dart';
import '../../core/constants.dart';


class ApiService {
  final http.Client client;
  final String databaseUrl;

  ApiService(this.client, {this.databaseUrl = AppConstants.databaseUrl});

  /// "menu" -> https://....firebaseio.com/menu.json
  Uri makeUrl(String path) {
    return Uri.parse('$databaseUrl/$path.json');
  }

  // ---------- Realtime Database (CRUD) ----------

  Future<dynamic> get(String path) {
    return _handle(client.get(makeUrl(path)));
  }

  Future<dynamic> post(String path, Map<String, dynamic> data) {
    return _handle(client.post(makeUrl(path), body: jsonEncode(data)));
  }

  Future<dynamic> put(String path, Map<String, dynamic> data) {
    return _handle(client.put(makeUrl(path), body: jsonEncode(data)));
  }

  Future<dynamic> delete(String path) {
    return _handle(client.delete(makeUrl(path)));
  }

  // ---------- Firebase Authentication ----------

  /// action is "signUp" (register) or "signInWithPassword" (login).
  Future<Map<String, dynamic>> auth(
      String action, String email, String password) async {
    final url = Uri.parse(
        '${AppConstants.authUrl}/accounts:$action?key=${AppConstants.apiKey}');
    final body = jsonEncode({
      'email': email,
      'password': password,
      'returnSecureToken': true,
    });
    final data = await _handle(client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    ));
    return Map<String, dynamic>.from(data);
  }

  // ---------- All error handling is here, in one place ----------

  Future<dynamic> _handle(Future<http.Response> request) async {
    http.Response response;

    // 1. Wait for the server. If there is no internet we get an error here.
    try {
      response = await request.timeout(AppConstants.timeout);
    } on SocketException {
      throw const AppException('No internet connection', isNetworkError: true);
    } on TimeoutException {
      throw const AppException('The server is taking too long',
          isNetworkError: true);
    } on http.ClientException {
      throw const AppException('Could not reach the server',
          isNetworkError: true);
    }

    // 2. Turn the JSON text into Dart data.
    //    utf8.decode keeps emojis like 🍊 correct.
    final text = utf8.decode(response.bodyBytes);
    dynamic data;
    if (text.isNotEmpty) {
      try {
        data = jsonDecode(text);
      } on FormatException {
        throw const AppException('The server sent an invalid response');
      }
    }

    // 3. Status 200-299 means OK.
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }
    throw AppException(_errorMessage(response.statusCode, text));
  }

  /// Turns a Firebase error into a message the user can understand.
  String _errorMessage(int statusCode, String text) {
    if (text.contains('EMAIL_EXISTS')) {
      return 'This email is already registered';
    }
    if (text.contains('INVALID_LOGIN_CREDENTIALS') ||
        text.contains('INVALID_PASSWORD') ||
        text.contains('EMAIL_NOT_FOUND')) {
      return 'Wrong email or password';
    }
    if (text.contains('WEAK_PASSWORD')) {
      return 'Password is too weak';
    }
    if (text.contains('TOO_MANY_ATTEMPTS')) {
      return 'Too many tries. Please wait a little and try again';
    }
    if (statusCode == 401 || statusCode == 403) {
      return 'Permission denied by the server (check Firebase rules)';
    }
    if (statusCode == 404) {
      return 'Not found on the server';
    }
    return 'Server error ($statusCode). Please try again';
  }
}
