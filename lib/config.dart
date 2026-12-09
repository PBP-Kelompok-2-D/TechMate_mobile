const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8000',
);

/// Sumber data explorer: API Django kita (pola Tutorial 7), di-fetch dari
/// Flutter dengan header yang benar (pola Tutorial 10).
/// Bisa dioverride saat build: `flutter run --dart-define=EXPLORER_LAPTOPS_URL=...`.
const String explorerLaptopsUrl = String.fromEnvironment(
  'EXPLORER_LAPTOPS_URL',
  defaultValue: '$apiBaseUrl/api/v1/explorer/laptops/',
);