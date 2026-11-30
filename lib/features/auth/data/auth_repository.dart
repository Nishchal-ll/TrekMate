import 'package:flutter/foundation.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/state/app_session.dart';

/// Repository handling trekker authentication against /api/v1/auth/*.
class AuthRepository {
  final ApiClient _client;

  AuthRepository({ApiClient? client}) : _client = client ?? ApiClient();

  /// Signs in a trekker via POST /api/v1/auth/login and persists session.
  Future<ApiActionResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.postJson(
        ApiConstants.login,
        {
          'email': email.trim(),
          'password': password,
          'device_name': 'Celtic Trekking Mobile',
        },
      );

      final decoded = _client.tryDecodeMap(response.body);
      if (response.statusCode == 200 &&
          decoded?['data'] is Map<String, dynamic>) {
        await _persistAuthPayload(
          decoded!['data'] as Map<String, dynamic>,
          fallbackEmail: email.trim(),
        );
        return ApiActionResult(
          success: true,
          message: decoded['message']?.toString() ?? 'Login successful.',
        );
      }

      return ApiActionResult(
        success: false,
        message:
            _client.extractErrorMessage(decoded) ?? 'Invalid email or password.',
      );
    } catch (e) {
      debugPrint('AuthRepository.login error: $e');
      return const ApiActionResult(
        success: false,
        message: 'Could not reach server. Please try again.',
      );
    }
  }

  /// Registers a new trekker via POST /api/v1/auth/register and persists session.
  Future<ApiActionResult> register({
    required String name,
    required String email,
    String? phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final body = <String, dynamic>{
        'name': name.trim(),
        'email': email.trim(),
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
        'password': password,
        'password_confirmation': passwordConfirmation,
        'device_name': 'Celtic Trekking Mobile',
      };

      final response = await _client.postJson(ApiConstants.register, body);
      final decoded = _client.tryDecodeMap(response.body);

      if ((response.statusCode == 201 || response.statusCode == 200) &&
          decoded?['data'] is Map<String, dynamic>) {
        await _persistAuthPayload(
          decoded!['data'] as Map<String, dynamic>,
          fallbackEmail: email.trim(),
          fallbackName: name.trim(),
          fallbackPhone: phone?.trim(),
        );
        return ApiActionResult(
          success: true,
          message: decoded['message']?.toString() ?? 'Registration successful.',
        );
      }

      return ApiActionResult(
        success: false,
        message: _client.extractErrorMessage(decoded) ??
            'Unable to create account. Please check your details.',
      );
    } catch (e) {
      debugPrint('AuthRepository.register error: $e');
      return const ApiActionResult(
        success: false,
        message: 'Could not reach server. Please try again.',
      );
    }
  }

  /// Validates the persisted Bearer token via GET /api/v1/auth/me.
  /// Clears the stored session if the server returns 401/403.
  Future<bool> refreshCurrentUser() async {
    final session = AppSession();
    if (!session.isLoggedIn || (session.token?.isEmpty ?? true)) {
      return false;
    }

    try {
      final response = await _client.getRaw(ApiConstants.authMe);
      if (response.statusCode == 200) {
        final decoded = _client.tryDecodeMap(response.body);
        final data = decoded?['data'];
        if (data is Map<String, dynamic>) {
          await _persistAuthPayload(data, fallbackEmail: session.email);
        }
        return true;
      }

      if (response.statusCode == 401 || response.statusCode == 403) {
        await session.clearSession();
        return false;
      }
    } catch (e) {
      debugPrint('AuthRepository.refreshCurrentUser offline/error: $e');
      // Keep locally cached session when offline
      return true;
    }

    return session.isLoggedIn;
  }

  /// Revokes the active Bearer token via POST /api/v1/auth/logout and clears local storage.
  Future<void> logout() async {
    final session = AppSession();
    try {
      if (session.token != null && session.token!.isNotEmpty) {
        await _client.postJson(ApiConstants.logout, {});
      }
    } catch (e) {
      debugPrint('AuthRepository.logout network error: $e');
    } finally {
      await session.clearSession();
    }
  }

  Future<void> _persistAuthPayload(
    Map<String, dynamic> data, {
    required String fallbackEmail,
    String? fallbackName,
    String? fallbackPhone,
  }) async {
    final user = (data['trekker'] ?? data['customer']) as Map<String, dynamic>?;
    final token = data['token']?.toString();

    await AppSession().setAuthenticatedUser(
      id: int.tryParse(user?['id']?.toString() ?? ''),
      name: user?['name']?.toString() ?? fallbackName ?? 'Trekker',
      email: user?['email']?.toString() ?? fallbackEmail,
      phone: user?['phone']?.toString() ?? fallbackPhone,
      avatarUrl:
          ApiConstants.normalizeImageUrl(user?['avatar_url']?.toString()),
      token: token,
    );
  }
}
