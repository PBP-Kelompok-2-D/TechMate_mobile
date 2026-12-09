/// Model untuk satu item laptop pada data explorer.
///
/// Field mengikuti persis respons JSON dari sumber data (npoint.io) yang juga
/// dipakai model `Laptop` di TechMate web: `cpu`, `name`, `price`, `ram_gb`,
/// `vram_gb`, `storage_gb`, dan `recommended_for`.
class Laptop {
  Laptop({
    required this.name,
    required this.cpu,
    required this.price,
    required this.ramGb,
    required this.vramGb,
    required this.storageGb,
    required this.recommendedFor,
  });

  final String name;
  final String cpu;
  final double price;
  final int ramGb;
  final int vramGb;
  final int storageGb;
  final String recommendedFor;

  factory Laptop.fromJson(Map<String, dynamic> json) {
    return Laptop(
      name: json['name'] as String? ?? 'Unknown Laptop',
      cpu: json['cpu'] as String? ?? 'Unknown CPU',
      price: _parsePrice(json['price']),
      ramGb: _parseGb(json['ram_gb']),
      vramGb: _parseGb(json['vram_gb']),
      storageGb: _parseGb(json['storage_gb']),
      recommendedFor: json['recommended_for'] as String? ?? '',
    );
  }

  /// Respons API bisa berupa `int` (mis. `575`) maupun `double`
  /// (mis. `1339.69`), atau string berisi simbol mata uang seperti
  /// `"$1,299.99"`. Meniru `_to_decimal` di versi web.
  static double _parsePrice(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) {
      final cleaned = value
          .replaceAll('\$', '')
          .replaceAll('€', '')
          .replaceAll(',', '')
          .trim();
      return double.tryParse(cleaned) ?? 0;
    }
    return 0;
  }

  /// Nilai `ram_gb`/`vram_gb`/`storage_gb` bisa `int`, `double`, atau string
  /// messy seperti `"16 GB"` atau `"1 TB"`. Meniru `_to_int` di versi web:
  /// ambil angka pertama, kalau tidak ada pakai 0.
  static int _parseGb(Object? value) {
    if (value is num) return value.toInt();
    if (value is String) {
      final match = RegExp(r'-?\d+').firstMatch(value.trim());
      return match != null ? int.parse(match.group(0)!) : 0;
    }
    return 0;
  }
}

/// Menyaring daftar laptop berdasarkan kebutuhan pengguna — versi client-side
/// dari logika filter `explorer_search` di TechMate web: minimum RAM/storage/
/// VRAM dan pencocokan use case (substring, case-insensitive).
///
/// Catatan: opsi VRAM `0` di web ("No dedicated GPU") tidak sengaja tidak
/// menyaring apa pun karena string `"0"` dianggap truthy di Python. Di sini
/// kita mengikuti maksud labelnya: laptop harus tanpa GPU dedikasi
/// (`vramGb == 0`).
List<Laptop> filterLaptops(
  List<Laptop> laptops, {
  int? minRamGb,
  int? minStorageGb,
  int? minVramGb,
  String useCase = '',
}) {
  final query = useCase.trim().toLowerCase();
  return laptops.where((laptop) {
    if (minRamGb != null && minRamGb > 0 && laptop.ramGb < minRamGb) {
      return false;
    }
    if (minStorageGb != null &&
        minStorageGb > 0 &&
        laptop.storageGb < minStorageGb) {
      return false;
    }
    if (minVramGb != null) {
      if (minVramGb == 0) {
        // "No dedicated GPU": laptop tidak boleh punya GPU dedikasi.
        if (laptop.vramGb != 0) return false;
      } else if (laptop.vramGb < minVramGb) {
        return false;
      }
    }
    if (query.isNotEmpty &&
        !laptop.recommendedFor.toLowerCase().contains(query)) {
      return false;
    }
    return true;
  }).toList();
}
