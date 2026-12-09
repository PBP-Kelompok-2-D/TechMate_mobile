import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:techmate_mobile/config.dart';
import 'package:techmate_mobile/models/explorer_models.dart';
import 'package:techmate_mobile/services/api_client.dart';

/// Extension `on ApiClient` untuk fitur explorer, mengikuti pola
/// `ForumApi` di `forum_api.dart`.
extension ExplorerApi on ApiClient {
  /// Mengambil seluruh laptop dari sumber data explorer dan mem-parse-nya
  /// menjadi `List<Laptop>`.
  ///
  /// Respons diharapkan berupa JSON array of objects (persis seperti di
  /// versi web). Sebagai pengaman, jika respons dibungkus dictionary,
  /// kita coba baca key `results` atau `laptops` seperti yang dilakukan
  /// view `explorer_search` di TechMate web.
  ///
  /// Parameter [client] opsional hanya untuk keperluan testing (MockClient);
  /// pemanggilan normal tidak perlu mengirimkannya.
  Future<List<Laptop>> getLaptops({http.Client? client}) async {
    final httpClient = client ?? http.Client();
    final response = await httpClient.get(
      Uri.parse(explorerLaptopsUrl),
      headers: const {'Accept': 'application/json'},
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      // Sertakan URL yang diminta supaya error 404/CORS langsung
      // kelihatan endpoint mana yang tidak tersedia.
      throw ApiException(
        response.statusCode,
        'GET $explorerLaptopsUrl gagal: ${response.body}',
      );
    }

    final dynamic decoded = jsonDecode(response.body);
    List<dynamic> items;
    if (decoded is List<dynamic>) {
      items = decoded;
    } else if (decoded is Map<String, dynamic>) {
      items =
          decoded['results'] as List<dynamic>? ??
          decoded['laptops'] as List<dynamic>? ??
          [];
    } else {
      items = const [];
    }

    return items
        .whereType<Map<String, dynamic>>()
        .map((item) => Laptop.fromJson(item))
        .toList();
  }
}
