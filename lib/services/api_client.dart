import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:techmate_mobile/config.dart';
import 'package:techmate_mobile/models/profile.dart';
import 'package:techmate_mobile/models/report.dart';
import 'package:techmate_mobile/models/market.dart';

class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode):$message';
}

class ApiClient {
  ApiClient({http.Client? client, this.baseUrl = apiBaseUrl})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    throw ApiException(response.statusCode, response.body);
  }

  Future<({String token, String profileId})> obtainToken(
    String username,
    String password,
  ) async {
    final response = await _client.post(
      _uri('/api/v1/auth/token/'),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode({'username': username, 'password': password}),
    );
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return (
      token: decoded['token'] as String,
      profileId: decoded['profile_id'] as String,
    );
  }

  Future<void> logout({required String token}) async {
    final response = await _client.post(
      _uri('/api/v1/auth/logout/'),
      headers: {'Accept': 'application/json', 'Authorization': 'Token $token'},
    );
    _ensureSuccess(response);
  }

  Future<Profile> getProfileDetail(String profileId) async {
    final response = await _client.get(
      _uri('/api/v1/profile/$profileId/'),
      headers: const {'Accept': 'application/json'},
    );
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return Profile.fromJson(decoded);
  }

  Future<String?> getProfileIdByUsername(String username) async {
    final uri = _uri('/api/v1/profile/')
        .replace(queryParameters: {'username': username});
    final response = await _client.get(
      uri,
      headers: const {'Accept': 'application/json'},
    );
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body) as List<dynamic>;
    for (final item in decoded) {
      final profile = Profile.fromJson(item as Map<String, dynamic>);
      if (profile.username.toLowerCase() == username.toLowerCase()) {
        return profile.id;
      }
    }
    return null;
  }

  Future<Profile> updateProfile(
    String profileId, {
    required String bio,
    String? avatar,
    required String token,
  }) async {
    final trimmedAvatar = avatar?.trim();
    final response = await _client.patch(
      _uri('/api/v1/profile/$profileId/'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Token $token',
      },
      body: jsonEncode({
        'bio': bio,
        'avatar': (trimmedAvatar == null || trimmedAvatar.isEmpty)
            ? null
            : trimmedAvatar,
      }),
    );
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return Profile.fromJson(decoded);
  }

  Future<Report> createReport(
    Report report,
    String profileId, {
    required String token,
  }) async {
    final response = await _client.post(
      _uri('/api/v1/profile/$profileId/report/'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Token $token',
      },
      body: jsonEncode(report.toJson()),
    );
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return Report.fromJson(decoded);
  }

  Future<Market> getProductDetail(String productId) async {
    final response = await _client.get(
      _uri('/api/v1/market/$productId/'),
      headers: const {'Accept': 'application/json'},
    );
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return Market.fromJson(decoded);
  }

  Future<Market> createProduct(
    Market market,
    String productId, {
    required String token,
  }) async {
    final response = await _client.post(
      _uri('/api/v1/market/$productId/report/'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Token $token',
      },
      body: jsonEncode(market.toJson()),
    );
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return Market.fromJson(decoded);
  }
}
