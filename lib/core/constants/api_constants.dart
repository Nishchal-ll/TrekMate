/// Base API configuration and endpoint paths for Celtic Trekking.
class ApiConstants {
  ApiConstants._();

  /// Candidate hosts tried in order.
  static const List<String> candidateHosts = [
    'https://celtictrekking.com.np',
    'http://celtictrekking.com.np',
  ];

  /// Currently active and validated host base.
  static String activeHost = 'https://celtictrekking.com.np';

  /// Base API URL.
  static String get baseUrl => '$activeHost/api/v1';

  // Public Catalog & Info Endpoints
  static const String home = '/home';
  static const String destinations = '/destinations';
  static const String treks = '/treks';
  static const String departures = '/departures';
  static const String reviews = '/reviews';
  static const String faqs = '/faqs';
  static const String agency = '/agency';
  static const String legal = '/legal';
  static const String contactInfo = '/contact/info';
  static const String contactSend = '/contact/send';

  // Auth Endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String authMe = '/auth/me';
  static const String logout = '/auth/logout';

  // Trekker Portal Endpoints (Bearer Required)
  static const String trekkerProfile = '/trekker/profile';
  static const String trekkerAvatar = '/trekker/avatar';
  static const String trekkerPassword = '/trekker/password';
  static const String trekkerBookings = '/trekker/bookings';
  static const String trekkerMessages = '/trekker/messages';
  static const String trekkerReviews = '/trekker/reviews';

  /// Normalizes and percent-encodes backend image URLs and relative paths.
  static String normalizeImageUrl(String? url) {
    if (url == null || url.trim().isEmpty) return '';
    var resolved = url.trim();

    if (resolved.startsWith('http://127.0.0.1:8080') ||
        resolved.startsWith('http://localhost:8080') ||
        resolved.startsWith('http://127.0.0.1:8000') ||
        resolved.startsWith('http://localhost:8000')) {
      final uri = Uri.tryParse(resolved);
      if (uri != null) {
        resolved = '$activeHost${uri.path}';
      }
    } else if (resolved.startsWith('http://celtictrekking.com.np') &&
        activeHost.startsWith('https://')) {
      resolved = resolved.replaceFirst('http://', 'https://');
    } else if (resolved.startsWith('/uploads/') ||
        resolved.startsWith('/storage/')) {
      resolved = '$activeHost$resolved';
    } else if (resolved.startsWith('uploads/') ||
        resolved.startsWith('storage/')) {
      resolved = '$activeHost/$resolved';
    }

    // Percent-encode non-ASCII characters (e.g. "népal" -> "n%C3%A9pal") and
    // spaces cleanly without double-encoding already-escaped sequences.
    final parsed = Uri.tryParse(resolved);
    if (parsed != null && parsed.hasScheme && parsed.host.isNotEmpty) {
      return parsed.toString();
    }
    return Uri.encodeFull(resolved);
  }
}
