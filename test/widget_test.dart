import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:demo/app/app.dart';
import 'package:demo/core/constants/api_constants.dart';
import 'package:demo/core/widgets/app_buttons.dart';
import 'package:demo/core/widgets/brand_logo.dart';
import 'package:demo/features/info/data/info_repository.dart';

final Uint8List _transparentImage = Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82
]);

class _MockHttpResponse extends Fake implements HttpClientResponse {
  final int _statusCode;
  final List<int> _bytes;

  _MockHttpResponse(this._statusCode, this._bytes);

  @override
  int get statusCode => _statusCode;

  @override
  String get reasonPhrase => 'OK';

  @override
  bool get isRedirect => false;

  @override
  List<RedirectInfo> get redirects => const [];

  @override
  List<Cookie> get cookies => const [];

  @override
  bool get persistentConnection => false;

  @override
  HttpHeaders get headers => _MockHttpHeaders();

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  int get contentLength => _bytes.length;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.value(_bytes).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }
}

class _MockHttpRequest extends Fake implements HttpClientRequest {
  final Uri _uri;
  final String _method;
  final List<int> _bodyBytes = [];

  _MockHttpRequest(this._uri, this._method);

  @override
  bool followRedirects = true;

  @override
  int maxRedirects = 5;

  @override
  bool persistentConnection = true;

  @override
  int contentLength = -1;

  @override
  final HttpHeaders headers = _MockHttpHeaders();

  @override
  Encoding encoding = utf8;

  @override
  void add(List<int> data) => _bodyBytes.addAll(data);

  @override
  Future<void> addStream(Stream<List<int>> stream) async {
    await for (final chunk in stream) {
      _bodyBytes.addAll(chunk);
    }
  }

  @override
  Future<HttpClientResponse> close() async {
    final path = _uri.path;
    if (path.endsWith('.jpg') || path.endsWith('.png')) {
      return _MockHttpResponse(HttpStatus.ok, _transparentImage);
    }

    if (path.endsWith('/api/v1/home')) {
      return _jsonResponse(200, {
        'success': true,
        'data': {
          'slides': [
            {
              'id': 1,
              'title': 'Chitwan',
              'subtitle': 'Discover the oldest national park in Nepal',
              'button_text': 'Our trekking in Nepal',
              'image_url': 'https://celtictrekking.com.np/storage/Chitwan1.jpg',
              'link': '/trekking/nepal',
            },
            {
              'id': 2,
              'title': 'Manaslu',
              'subtitle': 'Athletes, Dare to tour the 8th summit of the world',
              'button_text': 'Learn More',
              'image_url': 'https://celtictrekking.com.np/storage/manaslu.jpg',
              'link': '/trekking/nepal',
            },
          ],
          'destinations': [
            {
              'id': 1,
              'name': 'Nepal',
              'slug': 'nepal',
              'image_url': 'https://celtictrekking.com.np/storage/nepal.jpg',
              'treks_count': 1,
              'circuits_count': 1,
            },
          ],
          'featured_testimonials': [
            {
              'id': 1041,
              'name': 'Philippe Rome',
              'content': 'A journey that stays with you long after the boots come off.',
              'rating': 5,
            },
          ],
          'popular_treks': ['Annapurna Tower'],
        },
      });
    }

    if (path.endsWith('/api/v1/destinations')) {
      return _jsonResponse(200, {
        'success': true,
        'data': [
          {
            'id': 1,
            'name': 'Nepal',
            'slug': 'nepal',
            'image_url': 'https://celtictrekking.com.np/storage/nepal.jpg',
            'treks_count': 1,
            'circuits_count': 1,
          },
        ],
      });
    }

    if (path.endsWith('/api/v1/treks')) {
      return _jsonResponse(200, {
        'success': true,
        'data': [
          {
            'id': 4,
            'name': 'Nepal',
            'slug': 'nepal',
            'description': '<p>Himalayan trails across Nepal.</p>',
            'image_url': 'https://celtictrekking.com.np/storage/nepal.jpg',
            'destination': {'id': 1, 'name': 'Nepal', 'slug': 'nepal'},
            'departures': [
              {
                'id': 7,
                'trek_id': 4,
                'formatted_date_range': '07 Dec - 21 Dec 2026',
                'spots_available': 2,
                'is_available': true,
              },
            ],
          },
        ],
      });
    }

    if (path.endsWith('/api/v1/treks/nepal')) {
      return _jsonResponse(200, {
        'success': true,
        'data': {
          'id': 4,
          'name': 'Nepal',
          'slug': 'nepal',
          'description': '<p>Himalayan trails across Nepal.</p>',
          'image_url': 'https://celtictrekking.com.np/storage/nepal.jpg',
          'gallery': [
            'https://celtictrekking.com.np/storage/nepal.jpg',
            'https://celtictrekking.com.np/storage/tibet.jpg',
          ],
          'destination': {'id': 1, 'name': 'Nepal', 'slug': 'nepal'},
          'parsed_circuits': [
            {
              'name': 'Annapurna Circuit',
              'slug': 'annapurna-circuit',
              'overview': 'Classic Himalayan circuit.',
              'metrics': {
                'duration': {'label': '15 days'},
                'max_altitude': {'label': '5,416 m'},
                'difficulty': {'label': 'Challenging'},
              },
              'timeline': [
                {
                  'day': 1,
                  'label': 'Day 01',
                  'title': 'Arrive in Kathmandu',
                  'altitude': '1,400 m',
                  'duration': 'Arrival',
                  'description': 'Meet your team and settle into the city.',
                  'max_meters': 1400,
                },
                {
                  'day': 2,
                  'label': 'Day 02',
                  'title': 'Trek to Chame',
                  'altitude': '2,670 m',
                  'duration': '5-6 hrs',
                  'description': 'Pine forests and traditional villages.',
                  'max_meters': 2670,
                },
              ],
              'map_waypoints': [
                {'name': 'Kathmandu', 'lat': 27.7172, 'lng': 85.324, 'day': 1},
                {'name': 'Thorong La', 'lat': 28.7926, 'lng': 83.9372, 'day': 9},
              ],
              'elevation_profile': [
                {'day': 1, 'meters': 1400},
                {'day': 9, 'meters': 5416},
              ],
            },
          ],
          'departures': [
            {
              'id': 7,
              'trek_id': 4,
              'departure_date': '2026-12-07',
              'formatted_date_range': '07 Dec - 21 Dec 2026',
              'spots_available': 4,
              'is_available': true,
              'status': 'confirmed',
              'notes': 'Starts in Kathmandu',
            },
          ],
        },
      });
    }

    if (path.endsWith('/api/v1/treks/nepal/departures')) {
      return _jsonResponse(200, {
        'success': true,
        'data': [
          {
            'id': 7,
            'trek_id': 4,
            'departure_date': '2026-12-07',
            'formatted_date_range': '07 Dec - 21 Dec 2026',
            'spots_available': 4,
            'is_available': true,
            'status': 'confirmed',
            'notes': 'Starts in Kathmandu',
          },
        ],
      });
    }

    if (path.endsWith('/api/v1/trekker/bookings')) {
      return _jsonResponse(200, {'success': true, 'data': []});
    }

    if (path.endsWith('/api/v1/trekker/messages')) {
      return _jsonResponse(200, {'success': true, 'data': []});
    }

    if (path.endsWith('/api/v1/trekker/reviews') ||
        path.endsWith('/api/v1/reviews')) {
      return _jsonResponse(200, {'success': true, 'data': []});
    }

    if (path.endsWith('/api/v1/faqs')) {
      return _jsonResponse(200, {
        'success': true,
        'data': [
          {
            'id': 1,
            'trek_id': null,
            'question': 'How does a booking request work?',
            'answer': 'Choose a fixed departure or private dates.',
          },
        ],
      });
    }

    if (path.endsWith('/api/v1/agency')) {
      return _jsonResponse(200, {
        'success': true,
        'data': {
          'title': 'Celtic Trekking',
          'intro_content': 'Guided mountain journeys.',
          'ethics_content': 'Responsible trekking.',
          'pull_quote': 'Walk with respect.',
          'team_members': [],
        },
      });
    }

    if (path.endsWith('/api/v1/legal')) {
      return _jsonResponse(200, {
        'success': true,
        'data': {'terms': {}, 'legal_notice': {'blocks': []}},
      });
    }

    if (path.endsWith('/api/v1/contact/info')) {
      return _jsonResponse(200, {
        'success': true,
        'data': {
          'site_name': 'Celtic Trekking',
          'address': 'Thamel, Kathmandu',
          'address_line_2': 'Nepal',
          'phone': '+977-1-4701205',
          'email': 'office@celtictrekking.com',
          'opening_time': '08:00',
          'closing_time': '18:00',
          'working_days': 'Sunday - Friday',
          'contacts': [],
        },
      });
    }

    if (path.endsWith('/api/v1/auth/register') && _method == 'POST') {
      return _jsonResponse(201, {
        'success': true,
        'message': 'Registration successful',
        'data': {
          'trekker': {
            'id': 12,
            'name': 'Marie Curie',
            'email': 'marie@example.com',
            'phone': '+33 6 12 34 56 78',
            'avatar_url': null,
          },
          'token': '12|testToken123',
          'token_type': 'Bearer',
        },
      });
    }

    if (path.endsWith('/api/v1/auth/logout') && _method == 'POST') {
      return _jsonResponse(200, {
        'success': true,
        'message': 'Logged out successfully',
      });
    }

    return _jsonResponse(404, {'success': false, 'message': 'Not found'});
  }

  _MockHttpResponse _jsonResponse(int code, Map<String, dynamic> body) {
    return _MockHttpResponse(code, utf8.encode(json.encode(body)));
  }
}

class _MockHttpHeaders extends Fake implements HttpHeaders {
  final Map<String, List<String>> _map = {};

  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {
    _map[name.toLowerCase()] = [value.toString()];
  }

  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {
    _map.putIfAbsent(name.toLowerCase(), () => []).add(value.toString());
  }

  @override
  String? value(String name) => _map[name.toLowerCase()]?.first;

  @override
  void forEach(void Function(String name, List<String> values) action) {
    _map.forEach(action);
  }
}

class _MockHttpClient extends Fake implements HttpClient {
  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async =>
      _MockHttpRequest(url, method);

  @override
  Future<HttpClientRequest> getUrl(Uri url) async =>
      _MockHttpRequest(url, 'GET');

  @override
  Future<HttpClientRequest> postUrl(Uri url) async =>
      _MockHttpRequest(url, 'POST');
}

class _TestHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _MockHttpClient();
}

void main() {
  setUpAll(() {
    HttpOverrides.global = _TestHttpOverrides();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'Full flow: Register, live Homepage, Treks Detail, Account menu, and Sign out',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CelticTrekkingApp());
    await tester.pumpAndSettle();

    // 1. Landing with BrandLogo, custom AppPrimaryButton, and EN/FR switch
    expect(find.byType(BrandLogo), findsOneWidget);
    expect(find.byType(AppPrimaryButton), findsOneWidget);
    await tester.tap(find.text('FR'));
    await tester.pumpAndSettle();
    expect(find.text('Explorer les voyages'), findsOneWidget);
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('Explore journeys'), findsOneWidget);

    // 2. Login screen cleanup & Register flow
    await tester.tap(find.text('Sign in to my account'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.textContaining('Demo account'), findsNothing);
    expect(find.textContaining('Continue exploring'), findsNothing);

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    expect(find.text('Join the adventure'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Marie Curie');
    await tester.enterText(fields.at(1), 'marie@example.com');
    await tester.enterText(fields.at(2), '+33 6 12 34 56 78');
    await tester.enterText(fields.at(3), 'SecurePass123!');
    await tester.enterText(fields.at(4), 'SecurePass123!');

    await tester.ensureVisible(find.text('Create my account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create my account'));
    await tester.pumpAndSettle();

    // 3. Live Homepage & auto-sliding hero banner
    expect(find.byType(BrandLogo), findsOneWidget);
    expect(find.text('Chitwan'), findsOneWidget);
    expect(find.text('Find your next horizon'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Manaslu'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('auth_token'), '12|testToken123');

    // 3b. Globe icon opens LanguageScreen -> switch FR -> back -> switch EN
    await tester.tap(find.byIcon(Icons.language).first);
    await tester.pumpAndSettle();
    expect(find.text('Adventure speaks\nyour language.'), findsOneWidget);
    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminé'));
    await tester.pumpAndSettle();
    expect(find.text('Trouvez votre prochain horizon'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.language).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Find your next horizon'), findsOneWidget);

    // 4. Explore Treks -> Trek Detail tabs (Overview, Itinerary, Route, Photos) -> Choose dates
    await tester.tap(find.text('Treks'));
    await tester.pumpAndSettle();
    expect(find.text('Explore treks'), findsOneWidget);

    await tester.tap(find.text('Nepal').last);
    await tester.pumpAndSettle();
    expect(find.text('Annapurna Circuit'), findsWidgets);

    await tester.tap(find.text('Itinerary'));
    await tester.pumpAndSettle();
    expect(find.text('Every day, a new perspective.'), findsOneWidget);
    expect(find.text('01'), findsOneWidget);

    await tester.tap(find.text('Route'));
    await tester.pumpAndSettle();
    expect(find.text('The journey in elevation'), findsOneWidget);

    await tester.tap(find.text('Photos'));
    await tester.pumpAndSettle();
    expect(find.text('Annapurna Circuit, a new perspective.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Plan this journey'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plan this journey'));
    await tester.pumpAndSettle();
    expect(find.text('Make room for adventure.'), findsOneWidget);

    // Back to MainShell -> Account -> Sign out
    await tester.tap(find.byType(AppBackButton).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AppBackButton).last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(find.text('My Celtic'), findsOneWidget);
    expect(find.text('Marie Curie'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Sign out'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(prefs.getString('auth_token'), isNull);
  });

  test('ApiConstants.normalizeImageUrl encodes UTF-8 paths and relative paths cleanly', () {
    expect(
      ApiConstants.normalizeImageUrl(
        'https://celtictrekking.com.np/storage/voyage-celtic-trekking-népal--1024x430.jpg',
      ),
      'https://celtictrekking.com.np/storage/voyage-celtic-trekking-n%C3%A9pal--1024x430.jpg',
    );
    expect(
      ApiConstants.normalizeImageUrl(
        'https://celtictrekking.com.np/storage/voyage-celtic-trekking-n%C3%A9pal--1024x430.jpg',
      ),
      'https://celtictrekking.com.np/storage/voyage-celtic-trekking-n%C3%A9pal--1024x430.jpg',
    );
    expect(
      ApiConstants.normalizeImageUrl('storage/nepal.jpg'),
      'https://celtictrekking.com.np/storage/nepal.jpg',
    );
    expect(
      ApiConstants.normalizeImageUrl('http://celtictrekking.com.np/storage/tibet.jpg'),
      'https://celtictrekking.com.np/storage/tibet.jpg',
    );
  });

  test('LegalBlock.fromJson strips HTML tags and decodes entities', () {
    final block = LegalBlock.fromJson({
      'title': '<strong>CELTIC TREKKING</strong>',
      'paragraphs': [
        'Host: 1&amp;1 Internet SARL &mdash; <a href="https://example.com">link</a>',
      ],
    });
    expect(block.title, 'CELTIC TREKKING');
    expect(block.paragraphs.first.contains('<strong>'), isFalse);
    expect(block.paragraphs.first.contains('1&1 Internet SARL'), isTrue);
    expect(block.paragraphs.first.contains('<a '), isFalse);
  });
}
