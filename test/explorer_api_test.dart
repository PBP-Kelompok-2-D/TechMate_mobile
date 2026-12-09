import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:techmate_mobile/config.dart';
import 'package:techmate_mobile/services/api_client.dart';
import 'package:techmate_mobile/services/explorer_api.dart';

const String _sampleJson = r'''
[
  {"cpu": "Intel Core i5 2.3GHz", "name": "Apple Macbook Pro", "price": 1339.69, "ram_gb": 8, "vram_gb": 0, "storage_gb": 128, "recommended_for": "Graphic Design, Programming"},
  {"cpu": "AMD A9-Series 9420 3GHz", "name": "Acer Aspire 3", "price": 400, "ram_gb": 4, "vram_gb": 2, "storage_gb": 500, "recommended_for": "Office, Student"}
]
''';

void main() {
  group('ExplorerApi.getLaptops', () {
    test('returns parsed list from a JSON array response', () async {
      final mockClient = MockClient((request) async {
        return http.Response(_sampleJson, 200);
      });

      final laptops = await ApiClient().getLaptops(client: mockClient);

      expect(laptops, hasLength(2));
      expect(laptops.first.name, 'Apple Macbook Pro');
      expect(laptops[1].price, 400.0);
    });

    test('unwraps dictionary responses with results/laptops keys', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'results': jsonDecode(_sampleJson)}),
          200,
        );
      });

      final laptops = await ApiClient().getLaptops(client: mockClient);

      expect(laptops, hasLength(2));
    });

    test('requests the configured Django endpoint', () async {
      Uri? requestedUri;
      final mockClient = MockClient((request) async {
        requestedUri = request.url;
        return http.Response(_sampleJson, 200);
      });

      await ApiClient().getLaptops(client: mockClient);

      expect(requestedUri.toString(), explorerLaptopsUrl);
      expect(requestedUri!.path, '/api/v1/explorer/laptops/');
    });

    test('throws ApiException on non-2xx responses', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Not Found', 404);
      });

      expect(
        ApiClient().getLaptops(client: mockClient),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 404)
              .having(
                (e) => e.message,
                'message',
                contains(explorerLaptopsUrl),
              ),
        ),
      );
    });
  });
}
