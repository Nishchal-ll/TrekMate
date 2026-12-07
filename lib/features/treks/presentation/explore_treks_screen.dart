import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/trek_card.dart';
import '../../home/data/home_repository.dart';
import '../../home/data/models/destination_item.dart';
import '../../home/data/models/trek_item.dart';
import '../data/treks_repository.dart';
import 'search_filters_screen.dart';

/// Explore Treks tab (Image 1) with live search, destination chips, and Filters.
class ExploreTreksScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final String? initialDestinationSlug;
  final ValueChanged<TrekItem> onSelectTrek;

  const ExploreTreksScreen({
    super.key,
    this.onBack,
    this.initialDestinationSlug,
    required this.onSelectTrek,
  });

  @override
  State<ExploreTreksScreen> createState() => _ExploreTreksScreenState();
}

class _ExploreTreksScreenState extends State<ExploreTreksScreen> {
  final _treksRepo = TreksRepository();
  final _searchController = TextEditingController();

  List<DestinationItem> _destinations = [];
  List<TrekItem> _treks = [];
  String? _selectedDestinationSlug;
  bool _fixedDeparturesOnly = false;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selectedDestinationSlug = widget.initialDestinationSlug;
    _loadInitial();
  }

  @override
  void didUpdateWidget(covariant ExploreTreksScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialDestinationSlug != oldWidget.initialDestinationSlug &&
        widget.initialDestinationSlug != _selectedDestinationSlug) {
      _selectedDestinationSlug = widget.initialDestinationSlug;
      _loadTreks();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    try {
      final dests = await HomeRepository().fetchDestinations();
      if (mounted) {
        setState(() => _destinations = dests);
      }
    } catch (_) {}
    await _loadTreks();
  }

  Future<void> _loadTreks() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final treks = await _treksRepo.fetchTreks(
        search: _searchController.text,
        destinationSlug: _selectedDestinationSlug,
        hasDeparturesOnly: _fixedDeparturesOnly,
      );
      if (!mounted) return;
      setState(() {
        _treks = treks;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AppSession().isFrench
            ? 'Impossible de charger les treks.'
            : 'Unable to load treks.';
      });
    }
  }

  Future<void> _openFilters() async {
    final result = await Navigator.of(context).push<TrekFilterSelection>(
      MaterialPageRoute(
        builder: (_) => SearchFiltersScreen(
          initialFilters: TrekFilterSelection(
            search: _searchController.text.trim(),
            destinationSlug: _selectedDestinationSlug,
            fixedDeparturesOnly: _fixedDeparturesOnly,
          ),
          destinations: _destinations,
        ),
      ),
    );
    if (result != null && mounted) {
      _searchController.text = result.search;
      setState(() {
        _selectedDestinationSlug = result.destinationSlug;
        _fixedDeparturesOnly = result.fixedDeparturesOnly;
      });
      await _loadTreks();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFrench = AppSession().isFrench;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primaryBlue,
          onRefresh: _loadTreks,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              Row(
                children: [
                  if (widget.onBack != null) ...[
                    AppBackButton(onTap: widget.onBack),
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    child: Text(
                      isFrench ? 'Explorer les treks' : 'Explore treks',
                      style: AppTextStyles.pageTitle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                isFrench
                    ? 'Trouvez un sentier.\nÉcrivez votre histoire.'
                    : 'Find a trail.\nMake it your story.',
                style: AppTextStyles.displayHero.copyWith(fontSize: 28),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _loadTreks(),
                  onChanged: (_) => _loadTreks(),
                  decoration: InputDecoration(
                    hintText: isFrench
                        ? 'Rechercher un trek ou une destination'
                        : 'Search treks or destinations',
                    hintStyle: const TextStyle(
                      color: AppColors.subtle,
                      fontSize: 14.5,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.primaryBlue,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 15,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    AppFilterPill(
                      label: isFrench ? 'Tous les treks' : 'All treks',
                      selected: _selectedDestinationSlug == null,
                      onTap: () {
                        setState(() => _selectedDestinationSlug = null);
                        _loadTreks();
                      },
                    ),
                    const SizedBox(width: 8),
                    ..._destinations.map(
                      (dest) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: AppFilterPill(
                          label: dest.name,
                          selected: _selectedDestinationSlug == dest.slug,
                          onTap: () {
                            setState(() => _selectedDestinationSlug = dest.slug);
                            _loadTreks();
                          },
                        ),
                      ),
                    ),
                    AppFilterPill(
                      label: isFrench ? 'Filtres' : 'Filters',
                      icon: Icons.tune_rounded,
                      selected: _fixedDeparturesOnly,
                      onTap: _openFilters,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text(
                isFrench ? 'Aventures sélectionnées' : 'Handpicked adventures',
                style: AppTextStyles.sectionTitle,
              ),
              const SizedBox(height: 14),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                )
              else if (_error != null)
                Column(
                  children: [
                    Text(_error!, style: AppTextStyles.subtitle),
                    const SizedBox(height: 12),
                    AppSecondaryButton(
                      label: isFrench ? 'Réessayer' : 'Retry',
                      onPressed: _loadTreks,
                    ),
                  ],
                )
              else if (_treks.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Center(
                    child: Text(
                      isFrench
                          ? 'Aucun trek ne correspond à vos critères.'
                          : 'No treks match your filters.',
                      style: AppTextStyles.subtitle,
                    ),
                  ),
                )
              else
                ..._treks.map(
                  (trek) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: TrekCard(
                      trek: trek,
                      onTap: () => widget.onSelectTrek(trek),
                      bottomLabel: isFrench
                          ? 'Tarif sur demande'
                          : 'Price on request',
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
