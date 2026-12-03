import 'package:flutter/foundation.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/state/app_session.dart';
import '../../treks/data/models/trek_detail.dart';
import 'models/booking_item.dart';

class BookingCreateResult {
  final bool success;
  final String message;
  final BookingItem? booking;

  const BookingCreateResult({
    required this.success,
    required this.message,
    this.booking,
  });
}

/// Repository handling departures and authenticated trekker bookings.
class BookingRepository {
  final ApiClient _client;

  BookingRepository({ApiClient? client}) : _client = client ?? ApiClient();

  Future<List<TrekDeparture>> fetchTrekDepartures(String trekSlug) async {
    final decoded = await _client.getJson(
      '${ApiConstants.treks}/$trekSlug/departures',
      queryParams: {'locale': AppSession().locale},
    );
    if (decoded == null || decoded['data'] is! List) {
      return [];
    }
    return (decoded['data'] as List)
        .whereType<Map<String, dynamic>>()
        .map(TrekDeparture.fromJson)
        .toList();
  }

  Future<List<BookingItem>> fetchMyBookings() async {
    final response = await _client.getRaw(
      ApiConstants.trekkerBookings,
      queryParams: {'per_page': '50', 'locale': AppSession().locale},
    );

    if (response.statusCode == 401) {
      throw Exception('Unauthenticated');
    }
    if (response.statusCode != 200) {
      throw Exception('Failed to load bookings.');
    }

    final decoded = _client.tryDecodeMap(response.body);
    final raw = decoded?['data'];
    if (raw is! List) return [];

    return raw
        .whereType<Map<String, dynamic>>()
        .map(BookingItem.fromJson)
        .toList();
  }

  Future<BookingCreateResult> createBooking({
    required int trekId,
    int? departureId,
    String? preferredStartDate,
    String? circuitName,
    required int persons,
    String? emergencyContact,
    String? specialRequests,
  }) async {
    try {
      final body = <String, dynamic>{
        'trek_id': trekId,
        'departure_id': ?departureId,
        if (preferredStartDate != null && preferredStartDate.isNotEmpty)
          'preferred_start_date': preferredStartDate,
        if (circuitName != null && circuitName.isNotEmpty)
          'circuit_name': circuitName,
        'persons': persons,
        'currency': 'EUR',
        if (emergencyContact != null && emergencyContact.trim().isNotEmpty)
          'emergency_contact': emergencyContact.trim(),
        if (specialRequests != null && specialRequests.trim().isNotEmpty)
          'special_requests': specialRequests.trim(),
      };

      final response = await _client.postJson(ApiConstants.trekkerBookings, body);
      final decoded = _client.tryDecodeMap(response.body);

      if ((response.statusCode == 201 || response.statusCode == 200) &&
          decoded?['data'] is Map<String, dynamic>) {
        return BookingCreateResult(
          success: true,
          message: decoded?['message']?.toString() ??
              'Booking created successfully.',
          booking: BookingItem.fromJson(
            decoded!['data'] as Map<String, dynamic>,
          ),
        );
      }

      return BookingCreateResult(
        success: false,
        message: _client.extractErrorMessage(decoded) ??
            'Unable to create booking.',
      );
    } catch (e) {
      debugPrint('BookingRepository.createBooking error: $e');
      return const BookingCreateResult(
        success: false,
        message: 'Network error while submitting booking.',
      );
    }
  }

  Future<ApiActionResult> cancelBooking(
    int bookingId, {
    String? reason,
  }) async {
    try {
      final response = await _client.postJson(
        '${ApiConstants.trekkerBookings}/$bookingId/cancel',
        {
          if (reason != null && reason.trim().isNotEmpty)
            'reason': reason.trim(),
        },
      );
      final decoded = _client.tryDecodeMap(response.body);
      if (response.statusCode == 200) {
        return ApiActionResult(
          success: true,
          message:
              decoded?['message']?.toString() ?? 'Booking cancelled.',
        );
      }
      return ApiActionResult(
        success: false,
        message: _client.extractErrorMessage(decoded) ??
            'Unable to cancel booking.',
      );
    } catch (_) {
      return const ApiActionResult(
        success: false,
        message: 'Network error while cancelling booking.',
      );
    }
  }
}
