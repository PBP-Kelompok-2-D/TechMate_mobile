import 'package:flutter/foundation.dart' show kIsWeb;

/// Base URL API, default platform-aware (pola Tutorial 7/10):
/// - Android emulator : http://10.0.2.2:8000 (alias host PC)
/// - Flutter Web      : http://localhost:8000
/// Override kapan pun tanpa mengubah kode, mis. device fisik:
///   `fvm flutter run --dart-define=API_BASE_URL=http://<IP-LAN-PC>:8000`
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: kIsWeb ? 'http://localhost:8000' : 'http://10.0.2.2:8000',
);

/// Sumber data explorer: API Django kita (pola Tutorial 7), di-fetch dari
/// Flutter dengan header yang benar (pola Tutorial 10).
/// Bisa dioverride saat build: `flutter run --dart-define=EXPLORER_LAPTOPS_URL=...`.
const String explorerLaptopsUrl = String.fromEnvironment(
  'EXPLORER_LAPTOPS_URL',
  defaultValue: '$apiBaseUrl/api/v1/explorer/laptops/',
);