import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthSession {
  const AuthSession({required this.token, required this.user});

  final String token;
  final Map<String, dynamic> user;

  String get username => user['username'] as String;
}

class ApiService {
  ApiService._();

  static final ApiService instance = ApiService._();

  static String get baseUrl {
    if (kIsWeb) return 'http://localhost/daystar_api';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2/daystar_api';
    }
    return 'http://localhost/daystar_api';
  }

  Future<AuthSession> login(String identifier, String password) async {
    final response = await _post('login.php', {
      'identifier': identifier,
      'password': password,
    }, requiresAuth: false);
    final user = response['user'];
    final token = response['token'];
    if (user is! Map<String, dynamic> ||
        user['username'] is! String ||
        token is! String ||
        token.isEmpty) {
      throw const ApiException(
        'The server returned an invalid login response.',
      );
    }
    return AuthSession(token: token, user: user);
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
  }) async {
    await _post('register.php', {
      'username': username,
      'email': email,
      'password': password,
    }, requiresAuth: false);
  }

  Future<List<Map<String, dynamic>>> getCars({int? categoryId}) async {
    final categoryQuery = categoryId == null ? '' : '?category_id=$categoryId';
    final response = await _get(
      'readcars.php$categoryQuery',
      requiresAuth: false,
    );
    return _readRows(response, 'cars');
  }

  Future<Map<String, dynamic>> getProfile() async {
    final response = await _get('readprofile.php');
    return _readObject(response, 'profile');
  }

  Future<Map<String, dynamic>> updateProfile({
    required String username,
    required String email,
    String? phone,
    String? address,
  }) async {
    final response = await _post('updateprofile.php', {
      'username': username,
      'email': email,
      'phone': phone ?? '',
      'address': address ?? '',
    }, requiresAuth: true);
    return _readObject(response, 'profile');
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _post('changepassword.php', {
      'current_password': currentPassword,
      'new_password': newPassword,
    }, requiresAuth: true);
  }

  Future<List<Map<String, dynamic>>> getOrders() async {
    final response = await _get('readorders.php');
    return _readRows(response, 'orders');
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    final response = await _get('readcategories.php');
    return _readRows(response, 'categories');
  }

  Future<Map<String, dynamic>> getDashboard() async {
    final response = await _get('readdashboard.php');
    return _readObject(response, 'dashboard');
  }

  Future<Map<String, dynamic>> reserveCar(int carId) async {
    final response = await _post('reservecar.php', {
      'car_id': '$carId',
    }, requiresAuth: true);
    return _readObject(response, 'reservation');
  }

  Future<void> logout() async {
    await _post('logout.php', const {}, requiresAuth: true);
  }

  Future<Map<String, dynamic>> _get(
    String endpoint, {
    bool requiresAuth = true,
  }) {
    return _request(
      (headers) => http.get(Uri.parse('$baseUrl/$endpoint'), headers: headers),
      requiresAuth: requiresAuth,
    );
  }

  Future<Map<String, dynamic>> _post(
    String endpoint,
    Map<String, String> data, {
    bool requiresAuth = false,
  }) {
    return _request(
      (headers) => http.post(
        Uri.parse('$baseUrl/$endpoint'),
        headers: {...headers, 'Content-Type': 'application/json'},
        body: jsonEncode(data),
      ),
      requiresAuth: requiresAuth,
    );
  }

  Future<Map<String, dynamic>> _request(
    Future<http.Response> Function(Map<String, String> headers) send, {
    required bool requiresAuth,
  }) async {
    final headers = <String, String>{};
    if (requiresAuth) {
      final token = GetStorage().read('authToken');
      if (token is! String || token.isEmpty) {
        throw const ApiException('Please log in to continue.');
      }
      headers['Authorization'] = 'Bearer $token';
    }

    late final http.Response response;
    try {
      response = await send(headers).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const ApiException('The server took too long to respond.');
    } on http.ClientException {
      throw const ApiException(
        'Could not reach the API. Check that Apache and MySQL are running and the API URL is correct.',
      );
    }

    late final Map<String, dynamic> body;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected a JSON object.');
      }
      body = decoded;
    } on FormatException {
      throw ApiException(
        'The API returned an invalid response (HTTP ${response.statusCode}).',
      );
    }

    final successful = body['success'] == true || body['success'] == 1;
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        !successful) {
      final message = body['message'];
      throw ApiException(
        message is String
            ? message
            : 'API request failed (${response.statusCode}).',
      );
    }
    return body;
  }

  List<Map<String, dynamic>> _readRows(
    Map<String, dynamic> response,
    String resource,
  ) {
    final rows = response['data'];
    if (rows is! List) {
      throw ApiException('The server returned an invalid $resource response.');
    }
    return rows.map((row) {
      if (row is! Map<String, dynamic>) {
        throw ApiException('The server returned an invalid $resource record.');
      }
      return row;
    }).toList();
  }

  Map<String, dynamic> _readObject(
    Map<String, dynamic> response,
    String resource,
  ) {
    final object = response['data'];
    if (object is! Map<String, dynamic>) {
      throw ApiException('The server returned an invalid $resource response.');
    }
    return object;
  }
}
