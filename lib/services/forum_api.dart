import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:techmate_mobile/models/forum_models.dart';
import 'package:techmate_mobile/services/api_client.dart';

extension ForumApi on ApiClient {
  Map<String, String> _headers({String? token, bool withJsonBody = false}) {
    return {
      'Accept': 'application/json',
      if (withJsonBody) 'Content-Type': 'application/json; charset=UTF-8',
      if (token != null && token.isNotEmpty) 'Authorization': 'Token $token',
    };
  }

  void _checkResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    throw ApiException(response.statusCode, response.body);
  }

  Future<List<ForumThread>> getThreads({
    String query = '',
    String? token,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/community/threads/').replace(
      queryParameters: query.trim().isNotEmpty ? {'q': query.trim()} : null,
    );
    final response = await http.get(uri, headers: _headers(token: token));
    _checkResponse(response);
    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded
        .map((item) => ForumThread.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<ForumThread> getThreadDetail(String slug, {String? token}) async {
    final uri = Uri.parse('$baseUrl/api/v1/community/threads/$slug/');
    final response = await http.get(uri, headers: _headers(token: token));
    _checkResponse(response);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return ForumThread.fromJson(decoded);
  }

  Future<ForumThread> createThread({
    required String title,
    String? description,
    required String content,
    required String token,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/community/threads/');
    final response = await http.post(
      uri,
      headers: _headers(token: token, withJsonBody: true),
      body: jsonEncode({
        'title': title,
        'description': description ?? '',
        'content': content,
      }),
    );
    _checkResponse(response);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return ForumThread.fromJson(decoded);
  }

  Future<ForumThread> updateThread({
    required String slug,
    required String title,
    String? description,
    required String content,
    required String token,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/community/threads/$slug/');
    final response = await http.patch(
      uri,
      headers: _headers(token: token, withJsonBody: true),
      body: jsonEncode({
        'title': title,
        'description': description ?? '',
        'content': content,
      }),
    );
    _checkResponse(response);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return ForumThread.fromJson(decoded);
  }

  Future<void> deleteThread({
    required String slug,
    required String token,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/community/threads/$slug/');
    final response = await http.delete(uri, headers: _headers(token: token));
    _checkResponse(response);
  }

  Future<({bool upvoted, int upvotesCount})> toggleUpvote({
    required String slug,
    required String token,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/community/threads/$slug/upvote/');
    final response = await http.post(uri, headers: _headers(token: token));
    _checkResponse(response);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return (
      upvoted: decoded['upvoted'] as bool? ?? false,
      upvotesCount: decoded['upvotes_count'] as int? ?? 0,
    );
  }

  Future<ForumComment> addComment({
    required String slug,
    required String content,
    int? parentId,
    required String token,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/community/threads/$slug/comments/');
    final response = await http.post(
      uri,
      headers: _headers(token: token, withJsonBody: true),
      body: jsonEncode({'content': content, 'parent_id': ?parentId}),
    );
    _checkResponse(response);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return ForumComment.fromJson(decoded);
  }

  Future<List<GadgetReview>> getReviews({
    String query = '',
    String? token,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/community/reviews/').replace(
      queryParameters: query.trim().isNotEmpty ? {'q': query.trim()} : null,
    );
    final response = await http.get(uri, headers: _headers(token: token));
    _checkResponse(response);
    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded
        .map((item) => GadgetReview.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<GadgetReview> createReview({
    required String deviceName,
    required int rating,
    required bool isDurable,
    required String reviewText,
    required String token,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/community/reviews/');
    final response = await http.post(
      uri,
      headers: _headers(token: token, withJsonBody: true),
      body: jsonEncode({
        'device_name': deviceName,
        'rating': rating,
        'is_durable': isDurable,
        'review_text': reviewText,
      }),
    );
    _checkResponse(response);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return GadgetReview.fromJson(decoded);
  }

  Future<void> deleteReview({
    required int reviewId,
    required String token,
  }) async {
    final uri = Uri.parse('$baseUrl/api/v1/community/reviews/$reviewId/');
    final response = await http.delete(uri, headers: _headers(token: token));
    _checkResponse(response);
  }
}
