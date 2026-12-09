import 'package:flutter/foundation.dart';
import 'package:techmate_mobile/services/api_client.dart';

class AuthState extends ChangeNotifier {
  AuthState(this._apiClient, {String? initialToken, String? initialProfileId})
    : _token = initialToken,
      _profileId = initialProfileId;

  final ApiClient _apiClient;
  String? _token;
  String? _profileId;

  String? get token => _token;
  String? get profileId => _profileId;
  bool get isLoggedIn => _token != null;

  Future<void> login(String username, String password) async {
    final result = await _apiClient.obtainToken(username, password);
    _token = result.token;
    _profileId = result.profileId;
    notifyListeners();
  }

  Future<void> logout() async {
    final current = _token;
    if (current == null) return;

    try {
      await _apiClient.logout(token: current);
    } on ApiException {
      // mengambil pesan error
    } finally {
      _token = null;
      _profileId = null;
      notifyListeners();
    }
  }
}
