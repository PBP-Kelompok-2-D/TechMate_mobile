import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:techmate_mobile/models/explorer_models.dart';

/// Sampel respons nyata dari https://api.npoint.io/fc69ade369c7beaf7d28
/// (index 0 dan 5), plus satu item ekstra dengan nilai messy untuk
/// menguji parsing defensif.
const String _sampleJson = r'''
[
  {
    "cpu": "Intel Core i5 2.3GHz",
    "name": "Apple Macbook Pro",
    "price": 1339.69,
    "ram_gb": 8,
    "vram_gb": 0,
    "storage_gb": 128,
    "recommended_for": "Graphic Design, Programming"
  },
  {
    "cpu": "AMD A9-Series 9420 3GHz",
    "name": "Acer Aspire 3",
    "price": 400,
    "ram_gb": 4,
    "vram_gb": 2,
    "storage_gb": 500,
    "recommended_for": "Office, Student"
  },
  {
    "cpu": "Intel Core i3",
    "name": "Messy Laptop",
    "price": "$1,299.99",
    "ram_gb": "16 GB",
    "vram_gb": null,
    "storage_gb": "1 TB",
    "recommended_for": null
  }
]
''';

void main() {
  group('Laptop.fromJson', () {
    test('parses real npoint.io items correctly', () {
      final data = jsonDecode(_sampleJson) as List<dynamic>;

      final macbook = Laptop.fromJson(data[0] as Map<String, dynamic>);
      expect(macbook.name, 'Apple Macbook Pro');
      expect(macbook.cpu, 'Intel Core i5 2.3GHz');
      expect(macbook.price, 1339.69);
      expect(macbook.ramGb, 8);
      expect(macbook.vramGb, 0);
      expect(macbook.storageGb, 128);
      expect(macbook.recommendedFor, 'Graphic Design, Programming');

      final acer = Laptop.fromJson(data[1] as Map<String, dynamic>);
      // price berupa int di JSON tetap jadi double.
      expect(acer.price, 400.0);
      expect(acer.ramGb, 4);
      expect(acer.vramGb, 2);
      expect(acer.recommendedFor, 'Office, Student');
    });

    test('handles messy values defensively', () {
      final data = jsonDecode(_sampleJson) as List<dynamic>;
      final messy = Laptop.fromJson(data[2] as Map<String, dynamic>);

      // "$1,299.99" -> bersihkan simbol & koma.
      expect(messy.price, 1299.99);
      // "16 GB" -> ambil angka pertama.
      expect(messy.ramGb, 16);
      // null -> fallback 0.
      expect(messy.vramGb, 0);
      // "1 TB" -> angka pertama saja, meniru _to_int di versi web.
      expect(messy.storageGb, 1);
      // null -> string kosong.
      expect(messy.recommendedFor, '');
    });

    test('falls back to placeholder when fields are missing', () {
      final laptop = Laptop.fromJson({});

      expect(laptop.name, 'Unknown Laptop');
      expect(laptop.cpu, 'Unknown CPU');
      expect(laptop.price, 0);
      expect(laptop.ramGb, 0);
      expect(laptop.vramGb, 0);
      expect(laptop.storageGb, 0);
      expect(laptop.recommendedFor, '');
    });
  });

  group('filterLaptops', () {
    final laptops = [
      Laptop(
        name: 'Budget',
        cpu: 'Intel Core i3',
        price: 300,
        ramGb: 4,
        vramGb: 0,
        storageGb: 1024,
        recommendedFor: 'Programming, Office',
      ),
      Laptop(
        name: 'Gaming',
        cpu: 'Intel Core i7',
        price: 1500,
        ramGb: 16,
        vramGb: 2,
        storageGb: 512,
        recommendedFor: 'Gaming',
      ),
      Laptop(
        name: 'Office',
        cpu: 'Intel Core i5',
        price: 500,
        ramGb: 8,
        vramGb: 0,
        storageGb: 256,
        recommendedFor: 'Office, Student',
      ),
    ];

    test('returns everything when no filter is set', () {
      expect(filterLaptops(laptops), hasLength(3));
    });

    test('filters by minimum RAM, storage, and VRAM', () {
      expect(filterLaptops(laptops, minRamGb: 8), hasLength(2));
      expect(filterLaptops(laptops, minStorageGb: 512), hasLength(2));
      // minVramGb 0 berarti "No dedicated GPU".
      expect(filterLaptops(laptops, minVramGb: 0), hasLength(2));
      // Laptop tanpa GPU dedikasi tidak lolos filter VRAM >= 2.
      expect(filterLaptops(laptops, minVramGb: 2), hasLength(1));
    });

    test('matches use case case-insensitively', () {
      expect(filterLaptops(laptops, useCase: 'gaming'), hasLength(1));
      expect(filterLaptops(laptops, useCase: 'Office'), hasLength(2));
      expect(filterLaptops(laptops, useCase: 'Video Editing'), isEmpty);
    });

    test('combines multiple filters', () {
      final result = filterLaptops(
        laptops,
        minRamGb: 8,
        minStorageGb: 256,
        minVramGb: 0,
        useCase: 'Office',
      );
      expect(result, hasLength(1));
      expect(result.single.name, 'Office');
    });
  });
}
