import '../../../../core/constants/api_constants.dart';

/// Booking model matching /api/v1/trekker/bookings responses.
class BookingItem {
  final int id;
  final String bookingReference;
  final int trekId;
  final int? departureId;
  final String trekName;
  final String destinationName;
  final String imageUrl;
  final String dateRange;
  final String preferredStartDate;
  final int persons;
  final double? totalPrice;
  final String currency;
  final String status;
  final String paymentStatus;
  final String emergencyContact;
  final String specialRequests;
  final bool isCancellable;

  const BookingItem({
    required this.id,
    required this.bookingReference,
    required this.trekId,
    required this.departureId,
    required this.trekName,
    required this.destinationName,
    required this.imageUrl,
    required this.dateRange,
    required this.preferredStartDate,
    required this.persons,
    required this.totalPrice,
    required this.currency,
    required this.status,
    required this.paymentStatus,
    required this.emergencyContact,
    required this.specialRequests,
    required this.isCancellable,
  });

  bool get isFixedDeparture => departureId != null;

  bool get isUpcoming =>
      status.toLowerCase() == 'pending' || status.toLowerCase() == 'confirmed';

  String get displayStatus {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending confirmation';
      case 'confirmed':
        return 'Confirmed';
      case 'cancelled':
        return 'Cancelled';
      case 'completed':
        return 'Completed';
      default:
        return status;
    }
  }

  factory BookingItem.fromJson(Map<String, dynamic> json) {
    final trek = json['trek'] as Map<String, dynamic>?;
    final departure = json['departure'] as Map<String, dynamic>?;
    final destination = trek?['destination'] as Map<String, dynamic>?;

    final trekName = trek?['name']?.toString().trim() ?? 'Trek Booking';
    final destName = destination?['name']?.toString().trim() ?? '';
    final rawImage =
        trek?['image_url']?.toString() ?? trek?['image']?.toString() ?? '';

    final depRange =
        departure?['formatted_date_range']?.toString().trim() ?? '';
    final prefDate = json['preferred_start_date']?.toString().trim() ?? '';

    return BookingItem(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      bookingReference: json['booking_reference']?.toString().trim() ?? '',
      trekId: int.tryParse(json['trek_id']?.toString() ?? '0') ?? 0,
      departureId: int.tryParse(json['departure_id']?.toString() ?? ''),
      trekName: trekName,
      destinationName: destName,
      imageUrl: ApiConstants.normalizeImageUrl(rawImage),
      dateRange: depRange.isNotEmpty ? depRange : prefDate,
      preferredStartDate: prefDate,
      persons: int.tryParse(json['persons']?.toString() ?? '1') ?? 1,
      totalPrice: double.tryParse(json['total_price']?.toString() ?? ''),
      currency: json['currency']?.toString().trim() ?? 'EUR',
      status: json['status']?.toString().trim() ?? 'pending',
      paymentStatus: json['payment_status']?.toString().trim() ?? 'unpaid',
      emergencyContact: json['emergency_contact']?.toString().trim() ?? '',
      specialRequests: json['special_requests']?.toString().trim() ?? '',
      isCancellable: json['is_cancellable'] == true ||
          (json['status']?.toString().toLowerCase() == 'pending' ||
              json['status']?.toString().toLowerCase() == 'confirmed'),
    );
  }
}
