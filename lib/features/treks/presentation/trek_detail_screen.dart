import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../data/models/trek_detail.dart';
import '../data/treks_repository.dart';

/// Trek & Circuit Detail screen (Image 3) showing Overview, Itinerary, Route, and Photos.
class TrekDetailScreen extends StatefulWidget {
  final String trekSlug;
  final String initialTitle;
  final VoidCallback onOpenReviews;
  final ValueChanged<TrekDetail> onChooseDates;

  const TrekDetailScreen({
    super.key,
    required this.trekSlug,
    required this.initialTitle,
    required this.onOpenReviews,
    required this.onChooseDates,
  });

  @override
  State<TrekDetailScreen> createState() => _TrekDetailScreenState();
}

class _TrekDetailScreenState extends State<TrekDetailScreen> {
  final _repository = TreksRepository();

  TrekDetail? _detail;
  int _selectedCircuitIndex = 0;
  int _activeTab = 0; // 0: Overview, 1: Itinerary, 2: Route, 3: Photos
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final detail = await _repository.fetchTrekDetail(widget.trekSlug);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AppSession().isFrench
            ? 'Impossible de charger les détails du trek.'
            : 'Unable to load trek details.';
      });
    }
  }

  void _openGalleryViewer(List<String> images, {int initialIndex = 0}) {
    if (images.isEmpty) return;
    final pageController = PageController(
      initialPage: initialIndex.clamp(0, images.length - 1),
    );
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            PageView.builder(
              controller: pageController,
              itemCount: images.length,
              itemBuilder: (_, index) => InteractiveViewer(
                child: Center(
                  child: AppNetworkImage(
                    imageUrl: images[index],
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  icon: const Icon(Icons.close, color: Colors.white, size: 28),
                ),
              ),
            ),
          ],
        ),
      ),
    ).whenComplete(pageController.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final isFrench = AppSession().isFrench;
    final detail = _detail;
    final circuit = (detail != null && detail.circuits.isNotEmpty)
        ? detail.circuits[_selectedCircuitIndex.clamp(0, detail.circuits.length - 1)]
        : null;

    final title = circuit != null && circuit.name.isNotEmpty
        ? circuit.name
        : (detail?.name ?? widget.initialTitle);

    final headerTitle = switch (_activeTab) {
      1 => isFrench ? 'Votre itinéraire' : 'Your itinerary',
      2 => isFrench ? 'Parcours & altitude' : 'Route & altitude',
      3 => isFrench ? 'Sur le sentier' : 'On the trail',
      _ => title,
    };

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: _loading
            ? Column(
                children: [
                  _buildHeader(widget.initialTitle),
                  const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                ],
              )
            : _error != null || detail == null
                ? Column(
                    children: [
                      _buildHeader(widget.initialTitle),
                      Expanded(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _error ?? 'Error',
                                  style: AppTextStyles.body,
                                ),
                                const SizedBox(height: 14),
                                AppSecondaryButton(
                                  label: isFrench ? 'Réessayer' : 'Retry',
                                  onPressed: _load,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      _buildHeader(headerTitle),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                          children: [
                            if (_activeTab == 0) ...[
                              _buildHeroCard(detail, isFrench),
                              const SizedBox(height: 14),
                              if (detail.destinationName.isNotEmpty)
                                _buildDestinationPill(detail.destinationName),
                              const SizedBox(height: 10),
                              Text(
                                title,
                                style: AppTextStyles.displayHero
                                    .copyWith(fontSize: 27),
                              ),
                              const SizedBox(height: 8),
                              _buildStoriesRow(isFrench),
                              if (detail.circuits.length > 1)
                                _buildCircuitSelector(detail),
                              if (circuit != null &&
                                  (circuit.durationLabel.isNotEmpty ||
                                      circuit.maxAltitudeLabel.isNotEmpty ||
                                      circuit.difficultyLabel.isNotEmpty))
                                _buildMetricsCard(circuit, isFrench),
                              const SizedBox(height: 18),
                            ] else if (detail.circuits.length > 1) ...[
                              _buildCircuitSelector(detail),
                              const SizedBox(height: 12),
                            ],
                            _buildTabBar(isFrench),
                            const SizedBox(height: 18),
                            _buildTabBody(detail, circuit, title, isFrench),
                          ],
                        ),
                      ),
                      if (_activeTab <= 1)
                        _buildBottomActionBar(detail, isFrench),
                    ],
                  ),
      ),
    );
  }

  Widget _buildHeroCard(TrekDetail detail, bool isFrench) {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(18),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (detail.imageUrl.isNotEmpty)
            AppNetworkImage(imageUrl: detail.imageUrl),
          if (detail.gallery.isNotEmpty)
            Positioned(
              right: 12,
              bottom: 12,
              child: GestureDetector(
                onTap: () => _openGalleryViewer(detail.gallery),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlueLight,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    isFrench ? 'Voir la galerie' : 'View gallery',
                    style: const TextStyle(
                      color: AppColors.primaryBlue,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDestinationPill(String destinationName) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.primaryBlueLight,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          destinationName.toUpperCase(),
          style: const TextStyle(
            color: AppColors.primaryBlue,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }

  Widget _buildStoriesRow(bool isFrench) {
    return GestureDetector(
      onTap: widget.onOpenReviews,
      child: Row(
        children: [
          ...List.generate(
            5,
            (_) => const Icon(
              Icons.star_rounded,
              color: AppColors.primaryBlue,
              size: 16,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            isFrench ? 'Récits de voyageurs' : 'Traveller stories',
            style: const TextStyle(
              color: AppColors.primaryBlue,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircuitSelector(TrekDetail detail) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(
            detail.circuits.length,
            (idx) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: AppFilterPill(
                label: detail.circuits[idx].name,
                selected: idx == _selectedCircuitIndex,
                onTap: () => setState(() => _selectedCircuitIndex = idx),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricsCard(ParsedCircuit circuit, bool isFrench) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: AppTextStyles.cardShadow,
        ),
        child: Row(
          children: [
            if (circuit.durationLabel.isNotEmpty)
              _MetricCol(
                value: circuit.durationLabel,
                label: isFrench ? 'Durée' : 'Duration',
              ),
            if (circuit.maxAltitudeLabel.isNotEmpty)
              _MetricCol(
                value: circuit.maxAltitudeLabel,
                label: isFrench ? 'Altitude max' : 'Max altitude',
              ),
            if (circuit.difficultyLabel.isNotEmpty)
              _MetricCol(
                value: circuit.difficultyLabel,
                label: isFrench ? 'Niveau' : 'Difficulty',
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar(bool isFrench) {
    const tabPadding = EdgeInsets.symmetric(horizontal: 14, vertical: 9);
    return SizedBox(
      width: double.infinity,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            AppFilterPill(
              label: isFrench ? 'Aperçu' : 'Overview',
              selected: _activeTab == 0,
              padding: tabPadding,
              onTap: () => setState(() => _activeTab = 0),
            ),
            const SizedBox(width: 8),
            AppFilterPill(
              label: isFrench ? 'Itinéraire' : 'Itinerary',
              selected: _activeTab == 1,
              padding: tabPadding,
              onTap: () => setState(() => _activeTab = 1),
            ),
            const SizedBox(width: 8),
            AppFilterPill(
              label: isFrench ? 'Parcours' : 'Route',
              selected: _activeTab == 2,
              padding: tabPadding,
              onTap: () => setState(() => _activeTab = 2),
            ),
            const SizedBox(width: 8),
            AppFilterPill(
              label: 'Photos',
              selected: _activeTab == 3,
              padding: tabPadding,
              onTap: () => setState(() => _activeTab = 3),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActionBar(TrekDetail detail, bool isFrench) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isFrench ? 'Tarif sur demande' : 'Price on request',
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isFrench
                        ? 'Adapté à votre groupe'
                        : 'Tailored to your group',
                    style: AppTextStyles.subtitle.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 172,
              child: AppPrimaryButton(
                label: isFrench ? 'Choisir les dates' : 'Choose dates',
                showArrow: false,
                onPressed: () => widget.onChooseDates(detail),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
      child: Row(
        children: [
          const AppBackButton(),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.pageTitle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBody(
    TrekDetail detail,
    ParsedCircuit? circuit,
    String title,
    bool isFrench,
  ) {
    switch (_activeTab) {
      case 0:
        final text = (circuit != null && circuit.overview.isNotEmpty)
            ? circuit.overview
            : detail.descriptionHtml;
        return Text(
          text.isNotEmpty
              ? text
              : (isFrench
                  ? 'Aucun aperçu disponible.'
                  : 'No overview available.'),
          style: AppTextStyles.body,
        );

      case 1:
        final days = circuit?.timeline ?? const [];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isFrench
                  ? 'Chaque jour,\nune nouvelle perspective.'
                  : 'Every day, a new perspective.',
              style: AppTextStyles.displayHero.copyWith(fontSize: 25),
            ),
            const SizedBox(height: 6),
            Text(
              circuit != null && circuit.durationLabel.isNotEmpty
                  ? '$title · ${circuit.durationLabel}'
                  : '$title · ${days.length} ${isFrench ? 'jours' : 'days'}',
              style: AppTextStyles.subtitle,
            ),
            const SizedBox(height: 22),
            if (days.isEmpty)
              Text(
                isFrench
                    ? 'Itinéraire détaillé disponible sur demande.'
                    : 'Detailed day-by-day itinerary available on request.',
                style: AppTextStyles.body,
              )
            else
              ...List.generate(days.length, (index) {
                final day = days[index];
                final dayNumber = day.day > 0 ? day.day : (index + 1);
                final badgeText = dayNumber.toString().padLeft(2, '0');
                final metaParts = [
                  if (day.altitude.isNotEmpty) day.altitude,
                  if (day.duration.isNotEmpty) day.duration,
                ];
                final isFirst = index == 0;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 22),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isFirst
                              ? AppColors.primaryBlue
                              : AppColors.primaryBlueLight,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          badgeText,
                          style: TextStyle(
                            color: isFirst
                                ? AppColors.white
                                : AppColors.primaryBlue,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (day.title.isNotEmpty)
                              Text(day.title, style: AppTextStyles.cardTitle),
                            if (metaParts.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                metaParts.join(' · '),
                                style: const TextStyle(
                                  color: AppColors.primaryBlue,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            if (day.description.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                day.description,
                                style: AppTextStyles.subtitle.copyWith(
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        );

      case 2:
        final waypoints = circuit?.waypoints ?? const [];
        final fallbackStops = (circuit?.timeline ?? const [])
            .where((d) => d.title.isNotEmpty)
            .take(5)
            .map((d) => MapWaypoint(name: d.title, day: d.day))
            .toList();
        final routeStops = waypoints.isNotEmpty ? waypoints : fallbackStops;
        final elevationPoints = circuit?.elevationProfile ?? const [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (routeStops.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  isFrench
                      ? 'Étapes du parcours non disponibles pour ce circuit.'
                      : 'Route waypoints are not listed for this circuit.',
                  style: AppTextStyles.body,
                ),
              )
            else ...[
              Container(
                height: 250,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFECF1EA),
                  borderRadius: BorderRadius.circular(20),
                ),
                clipBehavior: Clip.antiAlias,
                child: CustomPaint(
                  painter: _SchematicRoutePainter(
                    waypoints: routeStops,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isFrench
                    ? 'Aperçu du tracé · Schématique, non destiné à la navigation'
                    : 'Route preview · Schematic, not for navigation',
                style: AppTextStyles.subtitle.copyWith(fontSize: 12),
              ),
            ],
            const SizedBox(height: 22),
            Text(
              isFrench
                  ? 'Le parcours en altitude'
                  : 'The journey in elevation',
              style: AppTextStyles.sectionTitle,
            ),
            if (circuit != null && circuit.maxAltitudeLabel.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                isFrench
                    ? 'Point culminant  ${circuit.maxAltitudeLabel}'
                    : 'Highest point  ${circuit.maxAltitudeLabel}',
                style: const TextStyle(
                  color: AppColors.primaryBlue,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 14),
            if (elevationPoints.isEmpty)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  isFrench
                      ? 'Profil d’altitude non disponible pour ce circuit.'
                      : 'Elevation profile data is not listed for this circuit.',
                  style: AppTextStyles.subtitle,
                ),
              )
            else
              _ElevationChartCard(
                points: elevationPoints,
                isFrench: isFrench,
              ),
            const SizedBox(height: 24),
            AppPrimaryButton(
              label: isFrench
                  ? 'Voir les dates disponibles'
                  : 'See available dates',
              showArrow: false,
              onPressed: () => widget.onChooseDates(detail),
            ),
          ],
        );

      case 3:
      default:
        final gallery = detail.gallery;
        if (gallery.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isFrench ? 'Aucune photo disponible.' : 'No gallery photos yet.',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 20),
              AppPrimaryButton(
                label: isFrench ? 'Planifier ce voyage' : 'Plan this journey',
                showArrow: false,
                onPressed: () => widget.onChooseDates(detail),
              ),
            ],
          );
        }

        final restPhotos = gallery.length > 1 ? gallery.sublist(1) : const <String>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => _openGalleryViewer(gallery, initialIndex: 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  height: 215,
                  width: double.infinity,
                  child: AppNetworkImage(imageUrl: gallery.first),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              isFrench
                  ? '$title, une nouvelle perspective.'
                  : '$title, a new perspective.',
              style: AppTextStyles.sectionTitle.copyWith(fontSize: 20),
            ),
            const SizedBox(height: 6),
            Text(
              isFrench
                  ? 'Un aperçu des paysages tout au long du sentier.'
                  : 'A glimpse of the landscapes along the way.',
              style: AppTextStyles.subtitle,
            ),
            if (restPhotos.isNotEmpty) ...[
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.12,
                ),
                itemCount: restPhotos.length,
                itemBuilder: (_, idx) => GestureDetector(
                  onTap: () =>
                      _openGalleryViewer(gallery, initialIndex: idx + 1),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: AppNetworkImage(imageUrl: restPhotos[idx]),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 22),
            AppPrimaryButton(
              label: isFrench ? 'Planifier ce voyage' : 'Plan this journey',
              showArrow: false,
              onPressed: () => widget.onChooseDates(detail),
            ),
          ],
        );
    }
  }
}

class _SchematicRoutePainter extends CustomPainter {
  final List<MapWaypoint> waypoints;

  _SchematicRoutePainter({required this.waypoints});

  @override
  void paint(Canvas canvas, Size size) {
    final contourPaint = Paint()
      ..color = const Color(0xFFDFE6DC)
      ..strokeWidth = 1;
    for (int i = 1; i <= 4; i++) {
      final y = size.height * (i * 0.2);
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y + 18),
        contourPaint,
      );
    }

    final points = _normalizePoints(size);
    if (points.length < 2) return;

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    final linePaint = Paint()
      ..color = AppColors.primaryBlue
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      const dash = 7.0;
      const gap = 5.0;
      while (distance < metric.length) {
        final end = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), linePaint);
        distance += dash + gap;
      }
    }

    final fillPaint = Paint()..color = AppColors.white;
    final borderPaint = Paint()
      ..color = AppColors.primaryBlue
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke;

    // Limit rendered labels to avoid crowding when many stops exist.
    final step = points.length <= 5 ? 1 : (points.length / 4).ceil();
    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      canvas.drawCircle(p, 5.5, fillPaint);
      canvas.drawCircle(p, 5.5, borderPaint);

      final isBoundary = i == 0 || i == points.length - 1;
      if (isBoundary || i % step == 0) {
        final rawName = waypoints[i].name;
        final label = rawName.length > 16
            ? '${rawName.substring(0, 15)}…'
            : rawName;
        final tp = TextPainter(
          text: TextSpan(
            text: label,
            style: TextStyle(
              color: isBoundary ? AppColors.darkText : AppColors.bodyText,
              fontSize: 11,
              fontWeight: isBoundary ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: 110);
        final dx = (p.dx - tp.width / 2).clamp(8.0, size.width - tp.width - 8);
        final dy = p.dy > size.height * 0.72
            ? p.dy - tp.height - 8
            : p.dy + 9;
        tp.paint(canvas, Offset(dx, dy));
      }
    }
  }

  List<Offset> _normalizePoints(Size size) {
    const padX = 34.0;
    const padY = 34.0;
    final usableW = size.width - padX * 2;
    final usableH = size.height - padY * 2;

    final hasCoords = waypoints.every((w) => w.lat != null && w.lng != null);
    if (!hasCoords) {
      final count = waypoints.length;
      if (count == 1) return [Offset(size.width / 2, size.height / 2)];
      return List.generate(count, (i) {
        final t = i / (count - 1);
        final wave = math.sin(t * math.pi) * 0.55;
        return Offset(
          padX + t * usableW,
          padY + (1 - wave) * usableH * 0.75,
        );
      });
    }

    final lats = waypoints.map((w) => w.lat!).toList();
    final lngs = waypoints.map((w) => w.lng!).toList();
    final minLat = lats.reduce(math.min);
    final maxLat = lats.reduce(math.max);
    final minLng = lngs.reduce(math.min);
    final maxLng = lngs.reduce(math.max);
    final latSpan = (maxLat - minLat).abs() < 1e-6 ? 1.0 : (maxLat - minLat);
    final lngSpan = (maxLng - minLng).abs() < 1e-6 ? 1.0 : (maxLng - minLng);

    return waypoints.map((w) {
      final nx = (w.lng! - minLng) / lngSpan;
      final ny = (w.lat! - minLat) / latSpan;
      return Offset(padX + nx * usableW, padY + (1 - ny) * usableH);
    }).toList();
  }

  @override
  bool shouldRepaint(covariant _SchematicRoutePainter oldDelegate) =>
      oldDelegate.waypoints != waypoints;
}

class _ElevationChartCard extends StatelessWidget {
  final List<ElevationPoint> points;
  final bool isFrench;

  const _ElevationChartCard({
    required this.points,
    required this.isFrench,
  });

  @override
  Widget build(BuildContext context) {
    final peak = points.reduce((a, b) => a.meters >= b.meters ? a : b);
    final firstDay = points.first.day > 0 ? points.first.day : 1;
    final lastDay = points.last.day > 0 ? points.last.day : points.length;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: AppTextStyles.cardShadow,
      ),
      child: Column(
        children: [
          SizedBox(
            height: 118,
            width: double.infinity,
            child: CustomPaint(painter: _ElevationPainter(points: points)),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${isFrench ? 'Jour' : 'Day'} $firstDay',
                style: AppTextStyles.subtitle.copyWith(fontSize: 12),
              ),
              Text(
                '${isFrench ? 'Jour' : 'Day'} ${peak.day} · ${peak.meters} m',
                style: const TextStyle(
                  color: AppColors.primaryBlue,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '$lastDay',
                style: AppTextStyles.subtitle.copyWith(fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ElevationPainter extends CustomPainter {
  final List<ElevationPoint> points;

  _ElevationPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final minM = points.map((p) => p.meters).reduce(math.min).toDouble();
    final maxM = points.map((p) => p.meters).reduce(math.max).toDouble();
    final span = (maxM - minM).abs() < 1 ? 1.0 : (maxM - minM);

    final coords = List.generate(points.length, (i) {
      final x = points.length == 1
          ? size.width / 2
          : (i / (points.length - 1)) * size.width;
      final norm = (points[i].meters - minM) / span;
      final y = (size.height - 10) - norm * (size.height - 20);
      return Offset(x, y);
    });

    final line = Path()..moveTo(coords.first.dx, coords.first.dy);
    for (int i = 1; i < coords.length; i++) {
      line.lineTo(coords[i].dx, coords[i].dy);
    }

    final area = Path.from(line)
      ..lineTo(coords.last.dx, size.height)
      ..lineTo(coords.first.dx, size.height)
      ..close();

    canvas.drawPath(
      area,
      Paint()
        ..color = AppColors.primaryBlueLight.withValues(alpha: 0.75)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = AppColors.primaryBlue
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ElevationPainter oldDelegate) =>
      oldDelegate.points != points;
}

class _MetricCol extends StatelessWidget {
  final String value;
  final String label;

  const _MetricCol({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.cardTitle.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 3),
          Text(label, style: AppTextStyles.subtitle.copyWith(fontSize: 12)),
        ],
      ),
    );
  }
}
