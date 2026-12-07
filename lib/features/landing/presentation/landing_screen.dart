import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/asset_paths.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/brand_logo.dart';

/// Welcome / Landing page displaying the Celtic Trekking logo, EN/FR switch, and CTAs.
class LandingScreen extends StatefulWidget {
  final VoidCallback onExploreJourneys;
  final VoidCallback onSignIn;

  const LandingScreen({
    super.key,
    required this.onExploreJourneys,
    required this.onSignIn,
  });

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  final _session = AppSession();

  @override
  void initState() {
    super.initState();
    _session.addListener(_onSessionChanged);
  }

  @override
  void dispose() {
    _session.removeListener(_onSessionChanged);
    super.dispose();
  }

  void _onSessionChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isFrench = _session.isFrench;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              AssetPaths.heroNepal,
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.42),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.35),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlueLight,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      isFrench
                          ? 'PETITS GROUPES · GRANDES AVENTURES'
                          : 'SMALL GROUPS · BIG ADVENTURES',
                      style: const TextStyle(
                        color: AppColors.primaryBlue,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isFrench
                                ? 'Voyager. Marcher.\nDécouvrir.'
                                : 'Travel. Walk.\nDiscover.',
                            style: AppTextStyles.displayHero,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            isFrench
                                ? 'Des sentiers de l\'Himalaya aux villages berbères, tracez votre chemin avec Celtic Trekking.'
                                : 'From Himalayan trails to Berber villages, find your own path with Celtic Trekking.',
                            style: AppTextStyles.body,
                          ),
                          const SizedBox(height: 24),
                          AppPrimaryButton(
                            label: isFrench
                                ? 'Explorer les voyages'
                                : 'Explore journeys',
                            onPressed: widget.onExploreJourneys,
                          ),
                          const SizedBox(height: 12),
                          AppSecondaryButton(
                            label: isFrench
                                ? 'Me connecter à mon compte'
                                : 'Sign in to my account',
                            onPressed: widget.onSignIn,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Flexible(child: BrandLogo.onDark(height: 52)),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _LocaleChip(
                          label: 'EN',
                          selected: !isFrench,
                          onTap: () => _session.setLocale('en'),
                        ),
                        _LocaleChip(
                          label: 'FR',
                          selected: isFrench,
                          onTap: () => _session.setLocale('fr'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LocaleChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LocaleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.white : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? AppColors.navy : AppColors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
