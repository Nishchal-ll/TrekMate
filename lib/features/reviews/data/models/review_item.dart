/// Review item model parsed from /api/v1/reviews and /api/v1/trekker/reviews.
class ReviewItem {
  final int id;
  final String authorName;
  final String trekName;
  final String content;
  final int rating;
  final String status;
  final String submittedDate;

  const ReviewItem({
    required this.id,
    required this.authorName,
    required this.trekName,
    required this.content,
    required this.rating,
    required this.status,
    required this.submittedDate,
  });

  String get displayStatus {
    if (status == 'pending_moderation') return 'Pending moderation';
    if (status == 'approved') return 'Approved';
    return status;
  }

  factory ReviewItem.fromJson(Map<String, dynamic> json) {
    final trek = json['trek'] as Map<String, dynamic>?;
    final rawDate = json['created_at']?.toString() ?? '';
    final shortDate = rawDate.length >= 10 ? rawDate.substring(0, 10) : rawDate;

    return ReviewItem(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      authorName: json['name']?.toString().trim() ?? 'Traveller',
      trekName: trek?['name']?.toString().trim() ??
          json['location']?.toString().trim() ??
          'Celtic Trekking',
      content: json['content']?.toString().trim() ?? '',
      rating: (int.tryParse(json['rating']?.toString() ?? '5') ?? 5).clamp(1, 5),
      status: json['status']?.toString().trim() ?? 'approved',
      submittedDate: shortDate,
    );
  }
}
