import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-wide session persisted via [SharedPreferences] for auth & language ('en' / 'fr').
class AppSession extends ChangeNotifier {
  static final AppSession _instance = AppSession._internal();
  factory AppSession() => _instance;
  AppSession._internal();

  static const _kTokenKey = 'auth_token';
  static const _kUserIdKey = 'auth_user_id';
  static const _kNameKey = 'auth_name';
  static const _kEmailKey = 'auth_email';
  static const _kPhoneKey = 'auth_phone';
  static const _kAvatarKey = 'auth_avatar_url';
  static const _kLocaleKey = 'app_locale';

  bool _isLoggedIn = false;
  int? _userId;
  String _userName = 'Guest Trekker';
  String _email = '';
  String _phone = '';
  String? _avatarUrl;
  String? _token;
  String _locale = 'en';

  bool get isLoggedIn => _isLoggedIn;
  int? get userId => _userId;
  String get userName => _userName;
  String get email => _email;
  String get phone => _phone;
  String? get avatarUrl => _avatarUrl;
  String? get token => _token;
  String get locale => _locale;
  bool get isFrench => _locale == 'fr';

  /// Loads persisted auth token, user profile, and locale on app launch.
  Future<void> restoreFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLocale = prefs.getString(_kLocaleKey);
      if (savedLocale == 'fr' || savedLocale == 'en') {
        _locale = savedLocale!;
      }

      final savedToken = prefs.getString(_kTokenKey);
      if (savedToken != null && savedToken.isNotEmpty) {
        _token = savedToken;
        _isLoggedIn = true;
        _userId = prefs.getInt(_kUserIdKey);
        _userName = prefs.getString(_kNameKey) ?? 'Trekker';
        _email = prefs.getString(_kEmailKey) ?? '';
        _phone = prefs.getString(_kPhoneKey) ?? '';
        final avatar = prefs.getString(_kAvatarKey);
        _avatarUrl = (avatar != null && avatar.isNotEmpty) ? avatar : null;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('AppSession.restoreFromStorage error: $e');
    }
  }

  Future<void> setLocale(String locale) async {
    final normalized = locale == 'fr' ? 'fr' : 'en';
    if (_locale == normalized) return;
    _locale = normalized;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kLocaleKey, _locale);
    } catch (_) {}
  }

  Future<void> toggleLocale() async {
    await setLocale(_locale == 'en' ? 'fr' : 'en');
  }

  Future<void> setAuthenticatedUser({
    int? id,
    required String name,
    required String email,
    String? phone,
    String? avatarUrl,
    String? token,
  }) async {
    _isLoggedIn = true;
    _userId = id ?? _userId;
    _userName = name.trim().isNotEmpty ? name.trim() : 'Trekker';
    _email = email.trim();
    _phone = phone?.trim() ?? '';
    _avatarUrl = (avatarUrl != null && avatarUrl.isNotEmpty) ? avatarUrl : null;
    if (token != null && token.isNotEmpty) {
      _token = token;
    }
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      if (_token != null) await prefs.setString(_kTokenKey, _token!);
      if (_userId != null) await prefs.setInt(_kUserIdKey, _userId!);
      await prefs.setString(_kNameKey, _userName);
      await prefs.setString(_kEmailKey, _email);
      await prefs.setString(_kPhoneKey, _phone);
      if (_avatarUrl != null) {
        await prefs.setString(_kAvatarKey, _avatarUrl!);
      } else {
        await prefs.remove(_kAvatarKey);
      }
    } catch (e) {
      debugPrint('AppSession.setAuthenticatedUser storage error: $e');
    }
  }

  Future<void> clearSession() async {
    _isLoggedIn = false;
    _userId = null;
    _userName = 'Guest Trekker';
    _email = '';
    _phone = '';
    _avatarUrl = null;
    _token = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kTokenKey);
      await prefs.remove(_kUserIdKey);
      await prefs.remove(_kNameKey);
      await prefs.remove(_kEmailKey);
      await prefs.remove(_kPhoneKey);
      await prefs.remove(_kAvatarKey);
    } catch (e) {
      debugPrint('AppSession.clearSession storage error: $e');
    }
  }
}
