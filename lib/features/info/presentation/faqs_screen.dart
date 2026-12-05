import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../home/data/home_repository.dart';
import '../../home/data/models/trek_item.dart';
import '../data/info_repository.dart';

/// Help & FAQs screen (Image 11) with General + Trek filter pills and expandable cards.
class FaqsScreen extends StatefulWidget {
  const FaqsScreen({super.key});

  @override
  State<FaqsScreen> createState() => _FaqsScreenState();
}

class _FaqsScreenState extends State<FaqsScreen> {
  final _repo = InfoRepository();
  List<TrekItem> _treks = [];
  List<FaqEntry> _faqs = [];
  int? _selectedTrekId;
  int? _expandedId;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    try {
      final treks = await HomeRepository().fetchTreks(perPage: 10);
      if (mounted) setState(() => _treks = treks);
    } catch (_) {}
    await _loadFaqs();
  }

  Future<void> _loadFaqs() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await _repo.fetchFaqs(trekId: _selectedTrekId);
      if (!mounted) return;
      setState(() {
        _faqs = list;
        _expandedId = list.isNotEmpty ? list.first.id : null;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AppSession().isFrench
            ? 'Impossible de charger la FAQ.'
            : 'Unable to load FAQs.';
      });
    }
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
                    isFrench ? 'Aide & FAQ' : 'Help & FAQs',
                    style: AppTextStyles.pageTitle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              isFrench
                  ? 'Quelques réponses\npour votre départ.'
                  : 'A little clarity\nfor the journey ahead.',
              style: AppTextStyles.displayHero.copyWith(fontSize: 28),
            ),
            const SizedBox(height: 18),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  AppFilterPill(
                    label: isFrench ? 'Général' : 'General',
                    selected: _selectedTrekId == null,
                    onTap: () {
                      setState(() => _selectedTrekId = null);
                      _loadFaqs();
                    },
                  ),
                  const SizedBox(width: 8),
                  ..._treks.map(
                    (trek) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: AppFilterPill(
                        label: trek.name,
                        selected: _selectedTrekId == trek.id,
                        onTap: () {
                          setState(() => _selectedTrekId = trek.id);
                          _loadFaqs();
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 36),
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primaryBlue,
                  ),
                ),
              )
            else if (_error != null)
              Column(
                children: [
                  Text(_error!, style: AppTextStyles.subtitle),
                  const SizedBox(height: 10),
                  AppSecondaryButton(
                    label: isFrench ? 'Réessayer' : 'Retry',
                    onPressed: _loadFaqs,
                  ),
                ],
              )
            else if (_faqs.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  isFrench
                      ? 'Aucune question disponible pour cette catégorie.'
                      : 'No FAQs listed for this category yet.',
                  style: AppTextStyles.subtitle,
                ),
              )
            else
              ..._faqs.map((faq) {
                final expanded = faq.id == _expandedId;
                return GestureDetector(
                  onTap: () => setState(
                    () => _expandedId = expanded ? null : faq.id,
                  ),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                      boxShadow: AppTextStyles.cardShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                faq.question,
                                style: AppTextStyles.cardTitle
                                    .copyWith(fontSize: 15.5),
                              ),
                            ),
                            if (!expanded) ...[
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.add_rounded,
                                color: AppColors.primaryBlue,
                                size: 20,
                              ),
                            ],
                          ],
                        ),
                        if (expanded) ...[
                          const SizedBox(height: 10),
                          Text(
                            faq.answer,
                            style: AppTextStyles.subtitle.copyWith(
                              fontSize: 14,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
