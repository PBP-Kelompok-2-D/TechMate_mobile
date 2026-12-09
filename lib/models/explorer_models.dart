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
