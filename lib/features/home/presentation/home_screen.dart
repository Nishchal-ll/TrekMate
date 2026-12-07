import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/brand_logo.dart';
import '../../../../core/widgets/trek_card.dart';
import '../data/home_repository.dart';
import '../data/models/destination_item.dart';
import '../data/models/home_slide.dart';
import '../data/models/trek_item.dart';
import 'widgets/destination_card.dart';
import 'widgets/featured_hero_card.dart';

/// Homepage driven strictly by live /api/v1/home and /api/v1/treks responses.
class HomeScreen extends StatefulWidget {
  final VoidCallback onViewAllPlaces;
  final VoidCallback onSeeAllTreks;
  final ValueChanged<String> onSelectDestinationSlug;
  final ValueChanged<TrekItem> onSelectTrek;
  final VoidCallback onOpenReviews;
  final VoidCallback onOpenAgency;
  final VoidCallback onOpenLanguage;

  const HomeScreen({
    super.key,
    required this.onViewAllPlaces,
    required this.onSeeAllTreks,
    required this.onSelectDestinationSlug,
    required this.onSelectTrek,
    required this.onOpenReviews,
    required this.onOpenAgency,
    required this.onOpenLanguage,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repository = HomeRepository();
  final _session = AppSession();
  final _searchController = TextEditingController();
  final _slideController = PageController();

  List<HomeSlide> _slides = [];
  List<DestinationItem> _destinations = [];
  List<TrekItem> _treks = [];
  List<HomeTestimonial> _testimonials = [];
  String _searchQuery = '';
  int _activeSlideIndex = 0;
  bool _loading = true;
  String? _error;
  Timer? _autoSlideTimer;
  late String _loadedLocale;

  @override
  void initState() {
    super.initState();
    _loadedLocale = _session.locale;
    _session.addListener(_onSessionChanged);
    _loadData();
  }

  @override
  void dispose() {
    _session.removeListener(_onSessionChanged);
    _autoSlideTimer?.cancel();
    _searchController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _onSessionChanged() {
    if (!mounted) return;
    if (_session.locale != _loadedLocale) {
      _loadedLocale = _session.locale;
      _loadData();
    }
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    if (_slides.length <= 1) return;
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_slideController.hasClients || _slides.length <= 1) {
        return;
      }
      final next = (_activeSlideIndex + 1) % _slides.length;
      _slideController.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  void _precacheHomeImages(
    List<HomeSlide> slides,
    List<DestinationItem> destinations,
    List<TrekItem> treks,
  ) {
    if (!mounted) return;
    final urls = <String>{
      ...slides.map((s) => s.imageUrl),
      ...destinations.map((d) => d.imageUrl),
      ...treks.map((t) => t.imageUrl),
    };
    for (final url in urls) {
      if (url.isNotEmpty) {
        precacheImage(
          CachedNetworkImageProvider(
            url,
            headers: const {'Accept': 'image/*,*/*;q=0.8'},
          ),
          context,
        ).catchError((_) {});
      }
    }
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final results = await Future.wait([
        _repository.fetchHome(),
        _repository.fetchTreks(perPage: 10),
      ]);
      if (!mounted) return;

      final home = results[0] as HomePayload;
      final treks = results[1] as List<TrekItem>;

      setState(() {
        _slides = home.slides;
        _destinations = home.destinations;
        _testimonials = home.featuredTestimonials;
        _treks = treks;
        _activeSlideIndex = 0;
        _loading = false;
      });
      _startAutoSlide();
      _precacheHomeImages(home.slides, home.destinations, treks);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AppSession().isFrench
            ? 'Impossible de charger les données. Vérifiez votre connexion.'
            : 'Unable to load live data. Please check your connection.';
      });
    }
  }

  List<DestinationItem> get _filteredDestinations {
    if (_searchQuery.isEmpty) return _destinations;
    final q = _searchQuery.toLowerCase();
    return _destinations
        .where((d) =>
            d.name.toLowerCase().contains(q) ||
            d.slug.toLowerCase().contains(q))
        .toList();
  }

  List<TrekItem> get _filteredTreks {
    if (_searchQuery.isEmpty) return _treks;
    final q = _searchQuery.toLowerCase();
    return _treks
        .where((t) =>
            t.name.toLowerCase().contains(q) ||
            t.destinationName.toLowerCase().contains(q) ||
            t.descriptionExcerpt.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final isFrench = _session.isFrench;
    final destinations = _filteredDestinations;
    final treks = _filteredTreks;
    final featuredQuote =
        _testimonials.isNotEmpty ? _testimonials.first : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primaryBlue,
          onRefresh: _loadData,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Flexible(child: BrandLogo.onLight(height: 50)),
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: widget.onOpenLanguage,
                    borderRadius: BorderRadius.circular(24),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.language,
                            color: AppColors.primaryBlue,
                            size: 24,
                          ),
                          if (isFrench) ...[
                            const SizedBox(width: 4),
                            const Text(
                              'FR',
                              style: TextStyle(
                                color: AppColors.primaryBlue,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (_loading && _slides.isEmpty && _destinations.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 80),
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                )
              else if (_error != null && _slides.isEmpty)
                _ErrorRetryCard(
                  message: _error!,
                  retryLabel: isFrench ? 'Réessayer' : 'Retry',
                  onRetry: _loadData,
                )
              else ...[
                if (_slides.isNotEmpty) ...[
                  SizedBox(
                    height: 295,
                    child: PageView.builder(
                      controller: _slideController,
                      itemCount: _slides.length,
                      onPageChanged: (index) {
                        setState(() => _activeSlideIndex = index);
                        _startAutoSlide();
                      },
                      itemBuilder: (context, index) => FeaturedHeroCard(
                        slide: _slides[index],
                        onTap: widget.onViewAllPlaces,
                      ),
                    ),
                  ),
                  if (_slides.length > 1) ...[
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_slides.length, (index) {
                        final active = index == _activeSlideIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: active ? 18 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.primaryBlue
                                : AppColors.border,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        );
                      }),
                    ),
                  ],
                  const SizedBox(height: 16),
                ],
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) =>
                        setState(() => _searchQuery = value.trim()),
                    style: const TextStyle(
                      fontSize: 14.5,
                      color: AppColors.darkText,
                    ),
                    decoration: InputDecoration(
                      hintText: isFrench
                          ? 'Où votre sentier vous mènera-t-il ?'
                          : 'Where will your trail take you?',
                      hintStyle: const TextStyle(
                        fontSize: 14.5,
                        color: AppColors.subtle,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.primaryBlue,
                        size: 22,
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: AppColors.muted,
                              ),
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 15,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _SectionHeader(
                  title: isFrench
                      ? 'Trouvez votre prochain horizon'
                      : 'Find your next horizon',
                  actionLabel: isFrench ? 'Tout voir' : 'View all',
                  onAction: widget.onViewAllPlaces,
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 132,
                  child: destinations.isEmpty
                      ? Center(
                          child: Text(
                            isFrench
                                ? 'Aucune destination trouvée'
                                : 'No matching destinations',
                            style: AppTextStyles.subtitle,
                          ),
                        )
                      : ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: destinations.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, index) => DestinationCard(
                            item: destinations[index],
                            onTap: () => widget.onSelectDestinationSlug(
                              destinations[index].slug,
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 26),
                _SectionHeader(
                  title: isFrench
                      ? 'Des voyages qui valent le détour'
                      : 'Journeys worth taking',
                  actionLabel: isFrench ? 'Tout voir' : 'See all',
                  onAction: widget.onSeeAllTreks,
                ),
                const SizedBox(height: 14),
                if (treks.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      isFrench
                          ? 'Aucun trek trouvé'
                          : 'No matching treks found',
                      style: AppTextStyles.subtitle,
                    ),
                  )
                else
                  ...treks.map(
                    (trek) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: TrekCard(
                        trek: trek,
                        onTap: () => widget.onSelectTrek(trek),
                        actionLabel:
                            isFrench ? 'Voir →' : 'View journey →',
                      ),
                    ),
                  ),
                if (featuredQuote != null &&
                    featuredQuote.content.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: widget.onOpenReviews,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlueLight,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: List.generate(
                              featuredQuote.rating,
                              (_) => const Icon(
                                Icons.star_rounded,
                                color: AppColors.primaryBlue,
                                size: 17,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '“${featuredQuote.content}”',
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.darkText,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w500,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Text(
                                isFrench
                                    ? 'Lire les récits de voyageurs'
                                    : 'Read traveller stories',
                                style: const TextStyle(
                                  color: AppColors.primaryBlue,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                color: AppColors.primaryBlue,
                                size: 15,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                AppSecondaryButton(
                  label: isFrench
                      ? 'Découvrir Celtic Trekking'
                      : 'Meet Celtic Trekking',
                  leadingIcon: Icons.terrain_outlined,
                  onPressed: widget.onOpenAgency,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.sectionTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onAction,
          child: Text(
            actionLabel,
            style: const TextStyle(
              color: AppColors.primaryBlue,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _ErrorRetryCard extends StatelessWidget {
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  const _ErrorRetryCard({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: AppTextStyles.cardShadow,
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            color: AppColors.muted,
            size: 36,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 16),
          AppPrimaryButton(
            label: retryLabel,
            onPressed: onRetry,
            showArrow: false,
          ),
        ],
      ),
    );
  }
}
