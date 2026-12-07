import '../../../../core/constants/api_constants.dart';

/// Full trek detail payload returned by GET /api/v1/treks/{slug}.
class TrekDetail {
  final int id;
  final String name;
  final String slug;
  final String destinationName;
  final String destinationSlug;
  final String descriptionHtml;
  final String imageUrl;
  final List<String> gallery;
  final List<ParsedCircuit> circuits;
  final List<TrekDeparture> departures;

  const TrekDetail({
    required this.id,
    required this.name,
    required this.slug,
    required this.destinationName,
    required this.destinationSlug,
    required this.descriptionHtml,
    required this.imageUrl,
    required this.gallery,
    required this.circuits,
    required this.departures,
  });

  factory TrekDetail.fromJson(Map<String, dynamic> json) {
    final destination = json['destination'] as Map<String, dynamic>?;
    final rawGallery = json['gallery'];
    final galleryList = rawGallery is List
        ? rawGallery
            .map((e) => ApiConstants.normalizeImageUrl(e?.toString()))
            .where((e) => e.isNotEmpty)
            .toList()
        : <String>[];

    final rawCircuits = json['parsed_circuits'];
    final circuitsList = rawCircuits is List
        ? rawCircuits
            .whereType<Map<String, dynamic>>()
            .map(ParsedCircuit.fromJson)
            .toList()
        : <ParsedCircuit>[];

    final rawDeps = json['departures'];
    final depsList = rawDeps is List
        ? rawDeps
            .whereType<Map<String, dynamic>>()
            .map(TrekDeparture.fromJson)
            .toList()
        : <TrekDeparture>[];

    final heroRaw =
        json['image_url']?.toString() ?? json['image']?.toString() ?? '';
    final normalizedHero = ApiConstants.normalizeImageUrl(heroRaw);

    return TrekDetail(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString().trim() ?? '',
      slug: json['slug']?.toString().trim() ?? '',
      destinationName: destination?['name']?.toString().trim() ?? '',
      destinationSlug: destination?['slug']?.toString().trim() ?? '',
      descriptionHtml: stripHtml(json['description']?.toString() ?? ''),
      imageUrl: normalizedHero.isNotEmpty
          ? normalizedHero
          : (galleryList.isNotEmpty ? galleryList.first : ''),
      gallery: galleryList,
      circuits: circuitsList,
      departures: depsList,
    );
  }

  static String stripHtml(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}

class ElevationPoint {
  final int day;
  final int meters;

  const ElevationPoint({
    required this.day,
    required this.meters,
  });

  factory ElevationPoint.fromJson(Map<String, dynamic> json) {
    return ElevationPoint(
      day: int.tryParse(json['day']?.toString() ?? '0') ?? 0,
      meters: int.tryParse(json['meters']?.toString() ?? '0') ?? 0,
    );
  }
}

class ParsedCircuit {
  final String name;
  final String slug;
  final String overview;
  final String durationLabel;
  final String maxAltitudeLabel;
  final String difficultyLabel;
  final String accommodation;
  final String meals;
  final String season;
  final List<TimelineDay> timeline;
  final List<MapWaypoint> waypoints;
  final List<ElevationPoint> elevationProfile;

  const ParsedCircuit({
    required this.name,
    required this.slug,
    required this.overview,
    required this.durationLabel,
    required this.maxAltitudeLabel,
    required this.difficultyLabel,
    required this.accommodation,
    required this.meals,
    required this.season,
    required this.timeline,
    required this.waypoints,
    required this.elevationProfile,
  });

  factory ParsedCircuit.fromJson(Map<String, dynamic> json) {
    final metrics = json['metrics'] as Map<String, dynamic>? ?? const {};
    final duration = _readMetricLabel(metrics['duration']);
    final maxAlt = _readMetricLabel(metrics['max_altitude']);
    final difficulty = _readMetricLabel(metrics['difficulty']);

    final rawTimeline = json['timeline'];
    final timelineList = rawTimeline is List
        ? rawTimeline
            .whereType<Map<String, dynamic>>()
            .map(TimelineDay.fromJson)
            .toList()
        : <TimelineDay>[];

    final rawWaypoints = json['map_waypoints'];
    final waypointsList = rawWaypoints is List
        ? rawWaypoints
            .whereType<Map<String, dynamic>>()
            .map(MapWaypoint.fromJson)
            .toList()
        : <MapWaypoint>[];

    final rawElev = json['elevation_profile'];
    var elevationList = rawElev is List
        ? rawElev
            .whereType<Map<String, dynamic>>()
            .map(ElevationPoint.fromJson)
            .where((e) => e.meters > 0)
            .toList()
        : <ElevationPoint>[];

    if (elevationList.isEmpty && timelineList.isNotEmpty) {
      elevationList = timelineList
          .where((d) => d.maxMeters > 0)
          .map((d) => ElevationPoint(day: d.day, meters: d.maxMeters))
          .toList();
    }

    return ParsedCircuit(
      name: json['name']?.toString().trim() ?? '',
      slug: json['slug']?.toString().trim() ?? '',
      overview: TrekDetail.stripHtml(json['overview']?.toString() ?? ''),
      durationLabel: duration,
      maxAltitudeLabel: maxAlt,
      difficultyLabel: difficulty,
      accommodation: metrics['accommodation']?.toString().trim() ?? '',
      meals: metrics['meals']?.toString().trim() ?? '',
      season: metrics['season']?.toString().trim() ?? '',
      timeline: timelineList,
      waypoints: waypointsList,
      elevationProfile: elevationList,
    );
  }

  static String _readMetricLabel(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value['label']?.toString().trim() ??
          value['meters']?.toString().trim() ??
          '';
    }
    return value?.toString().trim() ?? '';
  }
}

class TimelineDay {
  final int day;
  final String label;
  final String title;
  final String altitude;
  final String duration;
  final String description;
  final int maxMeters;

  const TimelineDay({
    required this.day,
    required this.label,
    required this.title,
    required this.altitude,
    required this.duration,
    required this.description,
    required this.maxMeters,
  });

  factory TimelineDay.fromJson(Map<String, dynamic> json) {
    return TimelineDay(
      day: int.tryParse(json['day']?.toString() ?? '0') ?? 0,
      label: json['label']?.toString().trim() ?? '',
      title: TrekDetail.stripHtml(json['title']?.toString() ?? ''),
      altitude: json['altitude']?.toString().trim() ?? '',
      duration: json['duration']?.toString().trim() ?? '',
      description: TrekDetail.stripHtml(json['description']?.toString() ?? ''),
      maxMeters: int.tryParse(json['max_meters']?.toString() ?? '0') ?? 0,
    );
  }
}

class MapWaypoint {
  final String name;
  final int day;
  final double? lat;
  final double? lng;

  const MapWaypoint({
    required this.name,
    required this.day,
    this.lat,
    this.lng,
  });

  factory MapWaypoint.fromJson(Map<String, dynamic> json) {
    return MapWaypoint(
      name: json['name']?.toString().trim() ?? '',
      day: int.tryParse(json['day']?.toString() ?? '0') ?? 0,
      lat: double.tryParse(json['lat']?.toString() ?? ''),
      lng: double.tryParse(json['lng']?.toString() ?? ''),
    );
  }
}

class TrekDeparture {
  final int id;
  final int trekId;
  final String departureDate;
  final String returnDate;
  final String formattedDateRange;
  final double? price;
  final int spotsAvailable;
  final bool isAvailable;
  final String status;
  final String notes;

  const TrekDeparture({
    required this.id,
    required this.trekId,
    required this.departureDate,
    required this.returnDate,
    required this.formattedDateRange,
    required this.price,
    required this.spotsAvailable,
    required this.isAvailable,
    required this.status,
    required this.notes,
  });

  factory TrekDeparture.fromJson(Map<String, dynamic> json) {
    return TrekDeparture(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      trekId: int.tryParse(json['trek_id']?.toString() ?? '0') ?? 0,
      departureDate: json['departure_date']?.toString() ?? '',
      returnDate: json['return_date']?.toString() ?? '',
      formattedDateRange:
          json['formatted_date_range']?.toString().trim() ?? '',
      price: double.tryParse(json['price']?.toString() ?? ''),
      spotsAvailable:
          int.tryParse(json['spots_available']?.toString() ?? '0') ?? 0,
      isAvailable: json['is_available'] == true,
      status: json['status']?.toString().trim() ?? '',
      notes: json['notes']?.toString().trim() ?? '',
    );
  }
}
