import 'package:flutter/foundation.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/state/app_session.dart';
import 'models/contact_info.dart';
import 'models/enquiry_message.dart';

/// Repository handling live office contact details and enquiry submissions.
class ContactRepository {
  final ApiClient _client;

  ContactRepository({ApiClient? client}) : _client = client ?? ApiClient();

  Future<ContactInfo> fetchContactInfo() async {
    final locale = AppSession().locale;
    final decoded = await _client.getJson(
      ApiConstants.contactInfo,
      queryParams: {'locale': locale},
    );
    if (decoded == null || decoded['data'] is! Map<String, dynamic>) {
      throw Exception('Failed to load contact info from server.');
    }
    return ContactInfo.fromJson(decoded['data'] as Map<String, dynamic>);
  }

  Future<List<EnquiryMessage>> fetchMyMessages() async {
    final response = await _client.getRaw(
      ApiConstants.trekkerMessages,
      queryParams: {'per_page': '50', 'locale': AppSession().locale},
    );
    if (response.statusCode == 401) {
      throw Exception('Unauthenticated');
    }
    if (response.statusCode != 200) {
      throw Exception('Failed to load enquiries.');
    }
    final decoded = _client.tryDecodeMap(response.body);
    final raw = decoded?['data'];
    if (raw is! List) return [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(EnquiryMessage.fromJson)
        .toList();
  }

  Future<ApiActionResult> submitContact({
    required String name,
    required String email,
    String? phone,
    required String message,
  }) async {
    try {
      final body = <String, dynamic>{
        'name': name.trim(),
        'email': email.trim(),
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
        'message': message.trim(),
      };
      final response = await _client.postJson(ApiConstants.contactSend, body);
      final decoded = _client.tryDecodeMap(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return ApiActionResult(
          success: true,
          message:
              decoded?['message']?.toString() ?? 'Message sent successfully.',
        );
      }

      return ApiActionResult(
        success: false,
        message: _client.extractErrorMessage(decoded) ??
            'Unable to send message right now.',
      );
    } catch (e) {
      debugPrint('ContactRepository.submitContact error: $e');
      return const ApiActionResult(
        success: false,
        message: 'Network error. Please check your connection and try again.',
      );
    }
  }
}
