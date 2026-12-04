import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../data/contact_repository.dart';
import '../data/models/enquiry_message.dart';
import 'contact_screen.dart';

/// My Enquiries screen (Image 9) listing authenticated trekker messages + new enquiry CTA.
class EnquiriesScreen extends StatefulWidget {
  const EnquiriesScreen({super.key});

  @override
  State<EnquiriesScreen> createState() => _EnquiriesScreenState();
}

class _EnquiriesScreenState extends State<EnquiriesScreen> {
  final _repo = ContactRepository();
  List<EnquiryMessage> _messages = [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (AppSession().isLoggedIn) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await _repo.fetchMyMessages();
      if (!mounted) return;
      setState(() {
        _messages = list;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AppSession().isFrench
            ? 'Impossible de charger vos demandes.'
            : 'Unable to load your enquiries.';
      });
    }
  }

  Future<void> _openNewEnquiry() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ContactScreen()),
    );
    if (AppSession().isLoggedIn && mounted) {
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = AppSession();
    final isFrench = session.isFrench;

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
                    isFrench ? 'Mes demandes' : 'My enquiries',
                    style: AppTextStyles.pageTitle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              isFrench ? 'À un message près.' : 'A conversation away.',
              style: AppTextStyles.displayHero.copyWith(fontSize: 28),
            ),
            const SizedBox(height: 6),
            Text(
              isFrench
                  ? 'Suivez les questions que vous nous avez envoyées.'
                  : 'Keep track of the questions you’ve sent us.',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: 20),

            if (session.isLoggedIn) ...[
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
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
              else if (_messages.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    isFrench
                        ? 'Aucune demande envoyée pour le moment.'
                        : 'You haven’t sent any enquiries yet.',
                    style: AppTextStyles.subtitle,
                  ),
                )
              else
                ..._messages.map(
                  (msg) => Container(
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
                            msg.status,
                            style: const TextStyle(
                              color: AppColors.primaryBlue,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(msg.subject, style: AppTextStyles.cardTitle),
                        const SizedBox(height: 6),
                        Text(
                          msg.message,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.subtitle.copyWith(height: 1.45),
                        ),
                        if (msg.createdAt.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            msg.createdAt,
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

            const SizedBox(height: 14),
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
                        ? 'Nous répondrons par e-mail'
                        : 'We’ll reply to your email',
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 15.5),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    session.isLoggedIn && session.email.isNotEmpty
                        ? 'Responses are sent to ${session.email}.'
                        : 'Responses are sent directly to your email address.',
                    style: AppTextStyles.subtitle.copyWith(height: 1.45),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            AppPrimaryButton(
              label: isFrench ? 'Envoyer une demande' : 'Send a new enquiry',
              onPressed: _openNewEnquiry,
            ),
          ],
        ),
      ),
    );
  }
}
