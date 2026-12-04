import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../data/models/review_item.dart';
import '../data/reviews_repository.dart';

/// My Reviews & Traveller Stories screen (Image 10).
class ReviewsScreen extends StatefulWidget {
  final bool initialBrowsePublic;

  const ReviewsScreen({
    super.key,
    this.initialBrowsePublic = false,
  });

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  final _repo = ReviewsRepository();
  late bool _browsePublic;
  List<ReviewItem> _reviews = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _browsePublic = widget.initialBrowsePublic || !AppSession().isLoggedIn;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = _browsePublic
          ? await _repo.fetchPublicReviews()
          : await _repo.fetchMyReviews();
      if (!mounted) return;
      setState(() {
        _reviews = list;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AppSession().isFrench
            ? 'Impossible de charger les avis.'
            : 'Unable to load reviews.';
      });
    }
  }

  void _openWriteReviewSheet() {
    final contentController = TextEditingController();
    final locationController = TextEditingController();
    int rating = 5;
    bool submitting = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final bottom = MediaQuery.of(ctx).viewInsets.bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(22, 20, 22, 24 + bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Share your story', style: AppTextStyles.pageTitle),
                const SizedBox(height: 12),
                Row(
                  children: List.generate(
                    5,
                    (i) => IconButton(
                      onPressed: () => setSheetState(() => rating = i + 1),
                      icon: Icon(
                        i < rating
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                ),
                TextField(
                  controller: locationController,
                  decoration: const InputDecoration(
                    labelText: 'Destination / Trek (optional)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: contentController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Your experience',
                  ),
                ),
                const SizedBox(height: 18),
                AppPrimaryButton(
                  label: 'Submit review',
                  loading: submitting,
                  onPressed: () async {
                    if (contentController.text.trim().isEmpty) return;
                    final messenger = ScaffoldMessenger.of(context);
                    setSheetState(() => submitting = true);
                    final session = AppSession();
                    final res = await _repo.submitReview(
                      content: contentController.text,
                      rating: rating,
                      name: session.isLoggedIn ? session.userName : null,
                      email: session.isLoggedIn ? session.email : null,
                      location: locationController.text,
                    );
                    if (!ctx.mounted) return;
                    Navigator.of(ctx).pop();
                    messenger.showSnackBar(
                      SnackBar(content: Text(res.message)),
                    );
                    if (res.success && mounted) _load();
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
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
                    _browsePublic
                        ? (isFrench
                            ? 'Récits de voyageurs'
                            : 'Traveller stories')
                        : (isFrench ? 'Mes avis' : 'My reviews'),
                    style: AppTextStyles.pageTitle,
                  ),
                ),
                TextButton(
                  onPressed: _openWriteReviewSheet,
                  child: Text(
                    isFrench ? 'Écrire' : '+ Write',
                    style: const TextStyle(
                      color: AppColors.primaryBlue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              isFrench
                  ? 'Histoires de vos sentiers.'
                  : 'Stories from your trails.',
              style: AppTextStyles.displayHero.copyWith(fontSize: 28),
            ),
            const SizedBox(height: 16),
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
                        ? 'Merci d\'avoir partagé votre expérience.'
                        : 'Thank you for sharing your experience.',
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 15.5),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isFrench
                        ? 'Les nouveaux avis apparaissent ici pendant leur vérification.'
                        : 'New reviews appear here while our team checks them for publication.',
                    style: AppTextStyles.subtitle.copyWith(height: 1.45),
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
                    onPressed: _load,
                  ),
                ],
              )
            else if (_reviews.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  isFrench
                      ? 'Aucun avis trouvé pour le moment.'
                      : 'No reviews found yet.',
                  style: AppTextStyles.subtitle,
                ),
              )
            else
              ..._reviews.map(
                (r) => Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppTextStyles.cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!_browsePublic) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlueLight,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            r.displayStatus,
                            style: const TextStyle(
                              color: AppColors.primaryBlue,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      Text(
                        _browsePublic ? r.authorName : r.trekName,
                        style: AppTextStyles.cardTitle.copyWith(fontSize: 18),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: List.generate(
                          r.rating,
                          (_) => const Icon(
                            Icons.star_rounded,
                            color: AppColors.primaryBlue,
                            size: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        r.content,
                        style: AppTextStyles.subtitle.copyWith(height: 1.45),
                      ),
                      if (r.submittedDate.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          'Submitted ${r.submittedDate}',
                          style: AppTextStyles.subtitle.copyWith(fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 14),
            AppSecondaryButton(
              label: _browsePublic && AppSession().isLoggedIn
                  ? (isFrench ? 'Voir mes avis' : 'View my reviews')
                  : (isFrench
                      ? 'Voir les récits de voyageurs'
                      : 'Browse traveller stories'),
              onPressed: () {
                setState(() => _browsePublic = !_browsePublic);
                _load();
              },
            ),
          ],
        ),
      ),
    );
  }
}
