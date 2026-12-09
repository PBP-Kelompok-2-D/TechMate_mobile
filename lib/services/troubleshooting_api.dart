import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:techmate_mobile/models/troubleshooting_models.dart';
import 'package:techmate_mobile/services/api_client.dart';

/// Pemanggilan REST API modul Troubleshooting (/api/v1/troubleshooting/).
extension TroubleshootingApi on ApiClient {
  Map<String, String> _tsHeaders({String? token, bool withJsonBody = false}) {
    return {
      'Accept': 'application/json',
      if (withJsonBody) 'Content-Type': 'application/json; charset=UTF-8',
      if (token != null && token.isNotEmpty) 'Authorization': 'Token $token',
    };
  }

  void _tsCheck(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    throw ApiException(response.statusCode, response.body);
  }

  String get _tsBase => '$baseUrl/api/v1/troubleshooting/articles/';

  Future<List<TroubleshootingArticle>> getTroubleshootingArticles({
    String query = '',
    String? device,
    String? category,
    bool bookmarkedOnly = false,
    String? token,
  }) async {
    final params = <String, String>{
      if (query.trim().isNotEmpty) 'q': query.trim(),
      if (device != null && device.isNotEmpty) 'device': device,
      if (category != null && category.isNotEmpty) 'category': category,
      if (bookmarkedOnly) 'bookmarked': 'true',
    };
    final uri = Uri.parse(_tsBase)
        .replace(queryParameters: params.isEmpty ? null : params);
    final response = await http.get(uri, headers: _tsHeaders(token: token));
    _tsCheck(response);
    final decoded =
        jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
    return decoded
        .map((e) => TroubleshootingArticle.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<TroubleshootingArticle> getTroubleshootingDetail(
    String slug, {
    String? token,
  }) async {
    final uri = Uri.parse('$_tsBase$slug/');
    final response = await http.get(uri, headers: _tsHeaders(token: token));
    _tsCheck(response);
    final decoded =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    return TroubleshootingArticle.fromJson(decoded);
  }

  /// Simpan / hapus bookmark. Mengembalikan status bookmark terbaru.
  Future<bool> toggleTroubleshootingBookmark({
    required String slug,
    required String token,
  }) async {
    final uri = Uri.parse('$_tsBase$slug/bookmark/');
    final response = await http.post(uri, headers: _tsHeaders(token: token));
    _tsCheck(response);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return decoded['is_bookmarked'] as bool? ?? false;
  }

  /// Kirim atau perbarui catatan pengalaman servis milik user.
  Future<ArticleFeedback> submitTroubleshootingFeedback({
    required String slug,
    required bool isSolved,
    int? actualRepairCost,
    required String comment,
    required String token,
  }) async {
    final uri = Uri.parse('$_tsBase$slug/feedback/');
    final response = await http.post(
      uri,
      headers: _tsHeaders(token: token, withJsonBody: true),
      body: jsonEncode({
        'is_solved': isSolved,
        'actual_repair_cost': actualRepairCost,
        'comment': comment,
      }),
    );
    _tsCheck(response);
    final decoded =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    return ArticleFeedback.fromJson(decoded);
  }

  Future<void> deleteTroubleshootingFeedback({
    required String slug,
    required String token,
  }) async {
    final uri = Uri.parse('$_tsBase$slug/feedback/');
    final response = await http.delete(uri, headers: _tsHeaders(token: token));
    _tsCheck(response);
  }

  /// Tambah hitungan "Panduan ini membantu". Mengembalikan jumlah terbaru.
  Future<int> markTroubleshootingHelpful(String slug) async {
    final uri = Uri.parse('$_tsBase$slug/helpful/');
    final response = await http.post(uri, headers: _tsHeaders());
    _tsCheck(response);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return decoded['helpful_count'] as int? ?? 0;
  }
}
