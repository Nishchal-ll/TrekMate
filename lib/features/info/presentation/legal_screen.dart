import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../data/info_repository.dart';

/// Terms & Legal Notice screen populated from GET /api/v1/legal.
class LegalScreen extends StatefulWidget {
  const LegalScreen({super.key});

  @override
  State<LegalScreen> createState() => _LegalScreenState();
}

class _LegalScreenState extends State<LegalScreen> {
  final _repo = InfoRepository();
  LegalInfo? _legal;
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
      final info = await _repo.fetchLegal();
      if (!mounted) return;
      setState(() {
        _legal = info;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Unable to load terms & legal notice.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFrench = AppSession().isFrench;
    final legal = _legal;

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
                    isFrench ? 'Mentions & Conditions' : 'Terms & legal',
                    style: AppTextStyles.pageTitle,
                  ),
                ),
              ],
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
            else if (_error != null || legal == null)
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
              ...legal.terms.entries.map(
                (entry) => Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.key.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.primaryBlue,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(entry.value, style: AppTextStyles.body),
                    ],
                  ),
                ),
              ),
              ...legal.blocks.map(
                (block) => Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (block.title.isNotEmpty) ...[
                        Text(block.title, style: AppTextStyles.cardTitle),
                        const SizedBox(height: 8),
                      ],
                      ...block.paragraphs.map(
                        (p) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(p, style: AppTextStyles.body),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
