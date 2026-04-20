import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Override this in main.dart inside ProviderScope.overrides.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'Initialize sharedPreferences in main.dart ProviderScope overrides',
  );
});

final sharePrefProvider = Provider<SharePref>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SharePref(prefs);
});

class SharePref {
  SharePref(this._sharedPreferences);

  final SharedPreferences _sharedPreferences;

  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';

  Future<bool> setAccessToken(String value) =>
      _sharedPreferences.setString(_accessTokenKey, value);

  String? getAccessToken() => _sharedPreferences.getString(_accessTokenKey);

  Future<bool> setRefreshToken(String value) =>
      _sharedPreferences.setString(_refreshTokenKey, value);

  String? getRefreshToken() => _sharedPreferences.getString(_refreshTokenKey);
}
