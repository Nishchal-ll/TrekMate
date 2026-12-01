import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../data/home_repository.dart';
import '../data/models/destination_item.dart';

/// Destinations screen (Image 5) listing live countries from GET /api/v1/destinations.
class DestinationsScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final ValueChanged<String> onSelectDestinationSlug;

  const DestinationsScreen({
    super.key,
    this.onBack,
    required this.onSelectDestinationSlug,
  });

  @override
  State<DestinationsScreen> createState() => _DestinationsScreenState();
}

class _DestinationsScreenState extends State<DestinationsScreen> {
  List<DestinationItem> _places = [];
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
      final items = await HomeRepository().fetchDestinations();
      if (!mounted) return;
      setState(() {
        _places = items;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AppSession().isFrench
            ? 'Impossible de charger les destinations.'
            : 'Unable to load destinations.';
      });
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
          onRefresh: _load,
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
                      isFrench ? 'Destinations' : 'Destinations',
                      style: AppTextStyles.pageTitle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                isFrench
                    ? 'Quatre pays.\nD\'innombrables découvertes.'
                    : 'Four countries.\nCountless discoveries.',
                style: AppTextStyles.displayHero.copyWith(fontSize: 28),
              ),
              const SizedBox(height: 8),
              Text(
                isFrench
                    ? 'Choisissez le paysage qui vous appelle.'
                    : 'Choose the landscape that calls to you.',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 20),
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
                      onPressed: _load,
                    ),
                  ],
                )
              else
                ..._places.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: GestureDetector(
                      onTap: () => widget.onSelectDestinationSlug(item.slug),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                          boxShadow: AppTextStyles.cardShadow,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 156,
                              width: double.infinity,
                              child: item.imageUrl.isNotEmpty
                                  ? AppNetworkImage(imageUrl: item.imageUrl)
                                  : Container(color: AppColors.navy),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.name,
                                          style: AppTextStyles.cardTitle
                                              .copyWith(fontSize: 19),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${item.treksCount} ${isFrench ? 'trek(s)' : 'trek(s)'}${item.circuitsCount > 0 ? ' · ${item.circuitsCount} circuit(s)' : ''}',
                                          style: AppTextStyles.subtitle,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    color: AppColors.muted,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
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
