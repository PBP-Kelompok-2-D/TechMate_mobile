const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8000',
);

/// Sumber data explorer (npoint.io), pengganti `NPOINT_API` di versi web.
/// Bisa dioverride saat build: `flutter run --dart-define=EXPLORER_LAPTOPS_URL=...`.
/// Nanti saat backend DRF siap, tinggal ganti default-nya ke endpoint DRF,
/// mis. `$apiBaseUrl/api/v1/explorer/laptops/` — service tidak perlu diubah.
const String explorerLaptopsUrl = String.fromEnvironment(
  'EXPLORER_LAPTOPS_URL',
  defaultValue: 'https://api.npoint.io/fc69ade369c7beaf7d28',
);