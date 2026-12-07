import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_buttons.dart';

/// Language selection screen opened from the Home globe icon and Account menu.
class LanguageScreen extends StatefulWidget {
  final VoidCallback? onLocaleChanged;

  const LanguageScreen({super.key, this.onLocaleChanged});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  final _session = AppSession();
  late String _selectedLocale;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedLocale = _session.locale;
  }

  Future<void> _applyAndClose() async {
    setState(() => _saving = true);
    final changed = _selectedLocale != _session.locale;
    if (changed) {
      await _session.setLocale(_selectedLocale);
      widget.onLocaleChanged?.call();
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isFrenchSelected = _selectedLocale == 'fr';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppBackButton(),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      isFrenchSelected ? 'Langue' : 'Language',
                      style: AppTextStyles.pageTitle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primaryBlueLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.language_rounded,
                  color: AppColors.primaryBlue,
                  size: 24,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                isFrenchSelected
                    ? 'L’aventure parle\nvotre langue.'
                    : 'Adventure speaks\nyour language.',
                style: AppTextStyles.displayHero,
              ),
              const SizedBox(height: 10),
              Text(
                isFrenchSelected
                    ? 'Langues disponibles dans l’application'
                    : 'Available app languages',
                style: AppTextStyles.subtitle,
              ),
              const SizedBox(height: 18),
              _LanguageOptionCard(
                title: 'English',
                subtitle: isFrenchSelected
                    ? 'Contenu du service en anglais'
                    : 'English interface & trek content',
                selected: !isFrenchSelected,
                onTap: () => setState(() => _selectedLocale = 'en'),
              ),
              const SizedBox(height: 12),
              _LanguageOptionCard(
                title: 'Français',
                subtitle: isFrenchSelected
                    ? 'Interface et contenu en français'
                    : 'French content supported by the service',
                selected: isFrenchSelected,
                onTap: () => setState(() => _selectedLocale = 'fr'),
              ),
              const SizedBox(height: 20),
              Text(
                isFrenchSelected
                    ? 'Les treks, destinations et textes s’afficheront en français.'
                    : 'Treks, destinations, and pages will load in English.',
                style: AppTextStyles.subtitle.copyWith(fontSize: 13),
              ),
              const Spacer(),
              AppPrimaryButton(
                label: isFrenchSelected ? 'Terminé' : 'Done',
                loading: _saving,
                showArrow: false,
                onPressed: _applyAndClose,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageOptionCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.primaryBlue : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
          boxShadow: AppTextStyles.cardShadow,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.cardTitle),
                  const SizedBox(height: 4),
                  Text(subtitle, style: AppTextStyles.subtitle),
                ],
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_rounded,
                color: AppColors.primaryBlue,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}
