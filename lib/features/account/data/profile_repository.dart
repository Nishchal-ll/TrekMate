import 'package:flutter/foundation.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/state/app_session.dart';

/// Repository handling profile updates, avatar uploads, and password changes.
class ProfileRepository {
  final ApiClient _client;

  ProfileRepository({ApiClient? client}) : _client = client ?? ApiClient();

  Future<ApiActionResult> updateProfile({
    required String name,
    required String email,
    String? phone,
  }) async {
    try {
      final response = await _client.putJson(
        ApiConstants.trekkerProfile,
        {
          'name': name.trim(),
          'email': email.trim(),
          'phone': phone?.trim() ?? '',
        },
      );
      final decoded = _client.tryDecodeMap(response.body);
      if (response.statusCode == 200) {
        final data = decoded?['data'] as Map<String, dynamic>?;
        final user =
            (data?['trekker'] ?? data?['customer'] ?? data) as Map<String, dynamic>?;
        await AppSession().setAuthenticatedUser(
          name: user?['name']?.toString() ?? name.trim(),
          email: user?['email']?.toString() ?? email.trim(),
          phone: user?['phone']?.toString() ?? phone?.trim(),
          avatarUrl: ApiConstants.normalizeImageUrl(
            user?['avatar_url']?.toString() ?? AppSession().avatarUrl,
          ),
        );
        return ApiActionResult(
          success: true,
          message: decoded?['message']?.toString() ?? 'Profile updated.',
        );
      }

      return ApiActionResult(
        success: false,
        message:
            _client.extractErrorMessage(decoded) ?? 'Unable to update profile.',
      );
    } catch (e) {
      debugPrint('ProfileRepository.updateProfile error: $e');
      return const ApiActionResult(
        success: false,
        message: 'Network error while updating profile.',
      );
    }
  }

  Future<ApiActionResult> uploadAvatar(String filePath) async {
    try {
      final response = await _client.postMultipartFile(
        ApiConstants.trekkerAvatar,
        fieldName: 'avatar',
        filePath: filePath,
      );
      final decoded = _client.tryDecodeMap(response.body);
      if (response.statusCode == 200) {
        final data = decoded?['data'] as Map<String, dynamic>?;
        final user =
            (data?['trekker'] ?? data?['customer'] ?? data) as Map<String, dynamic>?;
        final rawAvatar = user?['avatar_url']?.toString() ??
            data?['avatar_url']?.toString() ??
            '';
        final session = AppSession();
        await session.setAuthenticatedUser(
          name: session.userName,
          email: session.email,
          phone: session.phone,
          avatarUrl: ApiConstants.normalizeImageUrl(rawAvatar),
        );
        return ApiActionResult(
          success: true,
          message: decoded?['message']?.toString() ?? 'Photo updated.',
        );
      }

      return ApiActionResult(
        success: false,
        message:
            _client.extractErrorMessage(decoded) ?? 'Unable to upload photo.',
      );
    } catch (e) {
      debugPrint('ProfileRepository.uploadAvatar error: $e');
      return const ApiActionResult(
        success: false,
        message: 'Network error while uploading photo.',
      );
    }
  }

  Future<ApiActionResult> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      final response = await _client.putJson(
        ApiConstants.trekkerPassword,
        {
          'current_password': currentPassword,
          'password': newPassword,
          'password_confirmation': confirmPassword,
        },
      );
      final decoded = _client.tryDecodeMap(response.body);
      if (response.statusCode == 200) {
        return ApiActionResult(
          success: true,
          message: decoded?['message']?.toString() ?? 'Password updated.',
        );
      }
      return ApiActionResult(
        success: false,
        message: _client.extractErrorMessage(decoded) ??
            'Unable to update password.',
      );
    } catch (e) {
      debugPrint('ProfileRepository.changePassword error: $e');
      return const ApiActionResult(
        success: false,
        message: 'Network error while changing password.',
      );
    }
  }
}
