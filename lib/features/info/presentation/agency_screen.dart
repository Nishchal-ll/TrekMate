import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../data/info_repository.dart';

/// Celtic Agency screen populated from GET /api/v1/agency.
class AgencyScreen extends StatefulWidget {
  final VoidCallback onContactUs;

  const AgencyScreen({
    super.key,
    required this.onContactUs,
  });

  @override
  State<AgencyScreen> createState() => _AgencyScreenState();
}

class _AgencyScreenState extends State<AgencyScreen> {
  final _repo = InfoRepository();
  AgencyInfo? _info;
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
      final data = await _repo.fetchAgency();
      if (!mounted) return;
      setState(() {
        _info = data;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Unable to load agency details.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFrench = AppSession().isFrench;
    final info = _info;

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
                    isFrench ? 'Agence Celtic' : 'Celtic agency',
                    style: AppTextStyles.pageTitle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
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
            else if (_error != null || info == null)
              Column(
                children: [
                  Text(_error ?? 'Error', style: AppTextStyles.subtitle),
                  const SizedBox(height: 12),
                  AppSecondaryButton(
                    label: isFrench ? 'Réessayer' : 'Retry',
                    onPressed: _load,
                  ),
                ],
              )
            else ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      info.title,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (info.pullQuote.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        '“${info.pullQuote}”',
                        style: TextStyle(
                          color: AppColors.white.withValues(alpha: 0.85),
                          fontSize: 14.5,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (info.introContent.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(info.introContent, style: AppTextStyles.body),
              ],
              if (info.ethicsContent.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(
                  isFrench ? 'Notre éthique' : 'Our ethics',
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: 8),
                Text(info.ethicsContent, style: AppTextStyles.body),
              ],
              if (info.teamMembers.isNotEmpty) ...[
                const SizedBox(height: 22),
                Text(
                  isFrench ? 'Notre équipe' : 'Our team',
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: 12),
                ...info.teamMembers.map(
                  (m) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                      boxShadow: AppTextStyles.cardShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.name, style: AppTextStyles.cardTitle),
                        if (m.role.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(m.role, style: AppTextStyles.subtitle),
                        ],
                        if (m.languages.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            m.languages,
                            style: const TextStyle(
                              color: AppColors.primaryBlue,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              AppPrimaryButton(
                label: isFrench ? 'Nous contacter' : 'Contact our team',
                onPressed: widget.onContactUs,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
