import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api.dart';
import 'models.dart';

/// Who is signed in, and their restaurant. The token lives in the platform keystore.
class Session extends ChangeNotifier {
  static const _storage = FlutterSecureStorage();
  static const _key = 'token';

  final api = Api(null);
  Restaurant? restaurant;
  String? userName;

  /// False until the stored token has been checked at start-up.
  bool ready = false;

  bool get signedIn => api.token != null && restaurant != null;

  Session() {
    api.onUnauthorized = _signedOut;
  }

  Future<void> restore() async {
    api.token = await _storage.read(key: _key);
    if (api.token != null) {
      try {
        _setUser(await api.get('/user') as Map<String, dynamic>);
      } on ApiException catch (e) {
        // Offline: keep the token and try again on the next call. Revoked: signed out by onUnauthorized.
        if (e.status != 0) await _forget();
      }
    }
    ready = true;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final data = await api.post('/login', {'email': email, 'password': password, 'device_name': _device()});
    await _signIn(data as Map<String, dynamic>);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String restaurantName,
  }) async {
    final data = await api.post('/register', {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': password,
      'restaurant_name': restaurantName,
      'device_name': _device(),
    });
    await _signIn(data as Map<String, dynamic>);
  }

  Future<void> logout() async {
    try {
      await api.post('/logout');
    } on ApiException {
      // Signing out locally is enough if the server can't be reached.
    }
    await _forget();
    notifyListeners();
  }

  void setRestaurant(Map<String, dynamic> json) {
    restaurant = Restaurant.fromJson(json);
    notifyListeners();
  }

  Future<void> _signIn(Map<String, dynamic> data) async {
    api.token = data['token'] as String;
    await _storage.write(key: _key, value: api.token);
    _setUser(data);
    notifyListeners();
  }

  void _setUser(Map<String, dynamic> data) {
    userName = data['name'] as String?;
    restaurant = Restaurant.fromJson(data['restaurant'] as Map<String, dynamic>);
  }

  Future<void> _forget() async {
    api.token = null;
    restaurant = null;
    userName = null;
    await _storage.delete(key: _key);
  }

  void _signedOut() {
    if (api.token == null) return;
    _forget().then((_) => notifyListeners());
  }

  static String _device() => 'Menüle ${Platform.operatingSystem}';
}
