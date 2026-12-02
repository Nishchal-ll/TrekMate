import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../home/data/models/destination_item.dart';

class TrekFilterSelection {
  final String search;
  final String? destinationSlug;
  final bool fixedDeparturesOnly;

  const TrekFilterSelection({
    this.search = '',
    this.destinationSlug,
    this.fixedDeparturesOnly = false,
  });
}

/// Search & Filters screen (Image 2) returning a [TrekFilterSelection].
class SearchFiltersScreen extends StatefulWidget {
  final TrekFilterSelection initialFilters;
  final List<DestinationItem> destinations;

  const SearchFiltersScreen({
    super.key,
    required this.initialFilters,
    required this.destinations,
  });

  @override
  State<SearchFiltersScreen> createState() => _SearchFiltersScreenState();
}

class _SearchFiltersScreenState extends State<SearchFiltersScreen> {
  late final TextEditingController _searchController;
  String? _selectedDestinationSlug;
  bool _fixedDeparturesOnly = false;

  @override
  void initState() {
    super.initState();
    _searchController =
        TextEditingController(text: widget.initialFilters.search);
    _selectedDestinationSlug = widget.initialFilters.destinationSlug;
    _fixedDeparturesOnly = widget.initialFilters.fixedDeparturesOnly;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _apply() {
    Navigator.of(context).pop(
      TrekFilterSelection(
        search: _searchController.text.trim(),
        destinationSlug: _selectedDestinationSlug,
        fixedDeparturesOnly: _fixedDeparturesOnly,
      ),
    );
  }

  void _clear() {
    _searchController.clear();
    setState(() {
      _selectedDestinationSlug = null;
      _fixedDeparturesOnly = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isFrench = AppSession().isFrench;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Row(
              children: [
                const AppBackButton(),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    isFrench ? 'Recherche & filtres' : 'Search & filters',
                    style: AppTextStyles.pageTitle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              isFrench
                  ? 'Votre voyage, à votre façon.'
                  : 'Your journey, your way.',
              style: AppTextStyles.displayHero.copyWith(fontSize: 28),
            ),
            const SizedBox(height: 20),
            Text(
              isFrench ? 'Rechercher un trek' : 'Search trips',
              style: AppTextStyles.subtitle,
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: isFrench ? 'Ex: Annapurna, Tibet...' : 'Annapurna',
                  hintStyle: const TextStyle(color: AppColors.subtle),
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
            const SizedBox(height: 24),
            Text(
              'Destination',
              style: AppTextStyles.cardTitle.copyWith(fontSize: 17),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                AppFilterPill(
                  label: isFrench ? 'Toutes' : 'All destinations',
                  selected: _selectedDestinationSlug == null,
                  onTap: () => setState(() => _selectedDestinationSlug = null),
                ),
                ...widget.destinations.map(
                  (dest) => AppFilterPill(
                    label: dest.name,
                    selected: _selectedDestinationSlug == dest.slug,
                    onTap: () =>
                        setState(() => _selectedDestinationSlug = dest.slug),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              isFrench
                  ? 'Disponibilité des départs'
                  : 'Departure availability',
              style: AppTextStyles.cardTitle.copyWith(fontSize: 17),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                AppFilterPill(
                  label: isFrench ? 'Tous les voyages' : 'All journeys',
                  selected: !_fixedDeparturesOnly,
                  onTap: () => setState(() => _fixedDeparturesOnly = false),
                ),
                AppFilterPill(
                  label: isFrench ? 'Départs confirmés' : 'Fixed departures',
                  selected: _fixedDeparturesOnly,
                  onTap: () => setState(() => _fixedDeparturesOnly = true),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.primaryBlueLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isFrench
                        ? 'Trouvez le trek idéal'
                        : 'Find your perfect match',
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 15.5),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isFrench
                        ? 'Recherchez par nom ou pays, ou filtrez selon les prochains départs.'
                        : 'Search by name or country, or browse journeys with upcoming departure dates.',
                    style: AppTextStyles.subtitle.copyWith(height: 1.45),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            AppPrimaryButton(
              label: isFrench
                  ? 'Afficher les treks'
                  : 'Show matching treks',
              onPressed: _apply,
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: _clear,
                child: Text(
                  isFrench ? 'Effacer les filtres' : 'Clear filters',
                  style: const TextStyle(
                    color: AppColors.primaryBlue,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
