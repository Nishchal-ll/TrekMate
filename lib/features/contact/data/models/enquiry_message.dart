/// Enquiry message item returned by GET /api/v1/trekker/messages.
class EnquiryMessage {
  final int id;
  final String subject;
  final String message;
  final String status;
  final String createdAt;

  const EnquiryMessage({
    required this.id,
    required this.subject,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  factory EnquiryMessage.fromJson(Map<String, dynamic> json) {
    final trek = json['trek'] as Map<String, dynamic>?;
    final rawSubject = json['subject']?.toString().trim() ??
        trek?['name']?.toString().trim() ??
        'Trek Enquiry';
    final rawDate = json['created_at']?.toString() ?? '';
    final dateShort = rawDate.length >= 10 ? rawDate.substring(0, 10) : rawDate;

    return EnquiryMessage(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      subject: rawSubject,
      message: json['message']?.toString().trim() ?? '',
      status: json['status']?.toString().trim() ?? 'Received',
      createdAt: dateShort,
    );
  }
}
