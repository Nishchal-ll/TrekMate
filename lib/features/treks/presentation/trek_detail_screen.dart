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

  void _openGalleryViewer(List<String> images) {
    if (images.isEmpty) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            PageView.builder(
              itemCount: images.length,
              itemBuilder: (_, index) => InteractiveViewer(
                child: Center(
                  child: AppNetworkImage(
                    imageUrl: images[index],
                    fit: BoxFit.contain,
                    memCacheWidth: 1400,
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
    );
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
                      _buildHeader(title),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                          children: [
                            // Hero image + View gallery pill
                            Container(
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
                                        onTap: () =>
                                            _openGalleryViewer(detail.gallery),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryBlueLight,
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            isFrench
                                                ? 'Voir la galerie'
                                                : 'View gallery',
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
                            ),

                            const SizedBox(height: 14),

                            if (detail.destinationName.isNotEmpty)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryBlueLight,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    detail.destinationName.toUpperCase(),
                                    style: const TextStyle(
                                      color: AppColors.primaryBlue,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ),
                              ),

                            const SizedBox(height: 10),
                            Text(
                              title,
                              style: AppTextStyles.displayHero
                                  .copyWith(fontSize: 27),
                            ),
                            const SizedBox(height: 8),

                            GestureDetector(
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
                                    isFrench
                                        ? 'Récits de voyageurs'
                                        : 'Traveller stories',
                                    style: const TextStyle(
                                      color: AppColors.primaryBlue,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Circuit selector if trek has multiple parsed_circuits
                            if (detail.circuits.length > 1) ...[
                              const SizedBox(height: 16),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: List.generate(
                                    detail.circuits.length,
                                    (idx) => Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: AppFilterPill(
                                        label: detail.circuits[idx].name,
                                        selected: idx == _selectedCircuitIndex,
                                        onTap: () => setState(
                                          () => _selectedCircuitIndex = idx,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],

                            // Metrics card
                            if (circuit != null &&
                                (circuit.durationLabel.isNotEmpty ||
                                    circuit.maxAltitudeLabel.isNotEmpty ||
                                    circuit.difficultyLabel.isNotEmpty)) ...[
                              const SizedBox(height: 16),
                              Container(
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
                                        label: isFrench
                                            ? 'Altitude max'
                                            : 'Max altitude',
                                      ),
                                    if (circuit.difficultyLabel.isNotEmpty)
                                      _MetricCol(
                                        value: circuit.difficultyLabel,
                                        label: isFrench
                                            ? 'Niveau'
                                            : 'Difficulty',
                                      ),
                                  ],
                                ),
                              ),
                            ],

                            const SizedBox(height: 18),

                            // Segmented Tabs
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  AppFilterPill(
                                    label: isFrench ? 'Aperçu' : 'Overview',
                                    selected: _activeTab == 0,
                                    onTap: () => setState(() => _activeTab = 0),
                                  ),
                                  const SizedBox(width: 8),
                                  AppFilterPill(
                                    label: isFrench ? 'Itinéraire' : 'Itinerary',
                                    selected: _activeTab == 1,
                                    onTap: () => setState(() => _activeTab = 1),
                                  ),
                                  const SizedBox(width: 8),
                                  AppFilterPill(
                                    label: isFrench ? 'Parcours' : 'Route',
                                    selected: _activeTab == 2,
                                    onTap: () => setState(() => _activeTab = 2),
                                  ),
                                  const SizedBox(width: 8),
                                  AppFilterPill(
                                    label: 'Photos',
                                    selected: _activeTab == 3,
                                    onTap: () => setState(() => _activeTab = 3),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 18),
                            _buildTabBody(detail, circuit, isFrench),
                          ],
                        ),
                      ),
                      // Sticky bottom CTA bar
                      Container(
                        padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                        decoration: const BoxDecoration(
                          color: AppColors.white,
                          border: Border(
                            top: BorderSide(color: AppColors.border),
                          ),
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
                                      isFrench
                                          ? 'Tarif sur demande'
                                          : 'Price on request',
                                      style: AppTextStyles.cardTitle
                                          .copyWith(fontSize: 15),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isFrench
                                          ? 'Adapté à votre groupe'
                                          : 'Tailored to your group',
                                      style: AppTextStyles.subtitle
                                          .copyWith(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              SizedBox(
                                width: 178,
                                child: AppPrimaryButton(
                                  label: isFrench
                                      ? 'Choisir les dates'
                                      : 'Choose dates',
                                  onPressed: () => widget.onChooseDates(detail),
                                ),
                              ),
                            ],
                          ),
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
        if (days.isEmpty) {
          return Text(
            isFrench
                ? 'Itinéraire détaillé disponible sur demande.'
                : 'Detailed day-by-day itinerary available on request.',
            style: AppTextStyles.body,
          );
        }
        return Column(
          children: days
              .map(
                (day) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (day.label.isNotEmpty)
                        Text(
                          day.label.toUpperCase(),
                          style: const TextStyle(
                            color: AppColors.primaryBlue,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      if (day.title.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(day.title, style: AppTextStyles.cardTitle),
                      ],
                      if (day.description.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(day.description, style: AppTextStyles.subtitle),
                      ],
                    ],
                  ),
                ),
              )
              .toList(),
        );
      case 2:
        final waypoints = circuit?.waypoints ?? const [];
        if (waypoints.isEmpty) {
          return Text(
            isFrench
                ? 'Étapes du parcours non disponibles.'
                : 'Route waypoints are not listed for this circuit.',
            style: AppTextStyles.body,
          );
        }
        return Column(
          children: waypoints
              .map(
                (wp) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.place_outlined,
                        color: AppColors.primaryBlue,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          wp.day > 0 ? 'Day ${wp.day} · ${wp.name}' : wp.name,
                          style: AppTextStyles.cardTitle.copyWith(fontSize: 14.5),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        );
      case 3:
      default:
        if (detail.gallery.isEmpty) {
          return Text(
            isFrench ? 'Aucune photo disponible.' : 'No gallery photos yet.',
            style: AppTextStyles.body,
          );
        }
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
          ),
          itemCount: detail.gallery.length,
          itemBuilder: (_, idx) => GestureDetector(
            onTap: () => _openGalleryViewer(detail.gallery),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: AppNetworkImage(
                imageUrl: detail.gallery[idx],
                memCacheWidth: 600,
              ),
            ),
          ),
        );
    }
  }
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
