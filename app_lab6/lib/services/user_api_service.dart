import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/app_user.dart';

class UserApiException implements Exception {
  const UserApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class UserApiService {
  UserApiService({required String baseUrl})
    : baseUrl = _normalizeBaseUrl(baseUrl);

  final String baseUrl;
  static const _timeout = Duration(seconds: 5);

  Uri _uri([Object? id]) {
    final path = id == null ? '/api/users' : '/api/users/$id';
    return Uri.parse('$baseUrl$path');
  }

  Future<List<AppUser>> fetchUsers() async {
    final response = await _send(() => http.get(_uri()));
    _throwWhenFailed(response, expectedStatuses: {200});

    final data = jsonDecode(response.body);
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(AppUser.fromJson)
          .toList();
    }

    throw const UserApiException('API did not return a user list.');
  }

  Future<AppUser> fetchUser(int id) async {
    final response = await _send(() => http.get(_uri(id)));
    _throwWhenFailed(response, expectedStatuses: {200});

    final data = jsonDecode(response.body);
    if (data is Map<String, dynamic>) {
      return AppUser.fromJson(data);
    }

    throw const UserApiException('API did not return a user object.');
  }

  Future<AppUser> createUser(AppUser user) async {
    final response = await _send(
      () =>
          http.post(_uri(), headers: _headers, body: jsonEncode(user.toJson())),
    );
    _throwWhenFailed(response, expectedStatuses: {200, 201});

    if (response.body.isEmpty) {
      return user;
    }

    final data = jsonDecode(response.body);
    return data is Map<String, dynamic> ? AppUser.fromJson(data) : user;
  }

  Future<void> updateUser(AppUser user) async {
    if (user.id == null) {
      throw const UserApiException('Select a user before updating.');
    }

    final response = await _send(
      () => http.put(
        _uri(user.id),
        headers: _headers,
        body: jsonEncode(user.toJson()),
      ),
    );
    _throwWhenFailed(response, expectedStatuses: {200, 204});
  }

  Future<void> deleteUser(int id) async {
    final response = await _send(() => http.delete(_uri(id)));
    _throwWhenFailed(response, expectedStatuses: {200, 204});
  }

  static const _headers = {'Content-Type': 'application/json'};

  static String _normalizeBaseUrl(String value) {
    var url = value.trim();
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }

  static Future<http.Response> _send(
    Future<http.Response> Function() request,
  ) async {
    try {
      return await request().timeout(_timeout);
    } on Object catch (error) {
      throw UserApiException(
        'Cannot connect to API. Check the base URL and make sure the backend is running. Detail: $error',
      );
    }
  }

  static void _throwWhenFailed(
    http.Response response, {
    required Set<int> expectedStatuses,
  }) {
    if (expectedStatuses.contains(response.statusCode)) {
      return;
    }

    final body = response.body.trim();
    final detail = body.isEmpty ? 'No response body' : body;
    throw UserApiException('HTTP ${response.statusCode}: $detail');
  }
}
