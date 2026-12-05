import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../auth/data/auth_repository.dart';

/// Account screen ("My Celtic", Image 13) with full menu & Sign out action.
class AccountScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onOpenEditProfile;
  final VoidCallback onOpenEnquiries;
  final VoidCallback onOpenReviews;
  final VoidCallback onOpenSecurity;
  final VoidCallback onLocaleToggled;
  final VoidCallback onOpenFaqs;
  final VoidCallback onOpenAgency;
  final VoidCallback onOpenContact;
  final VoidCallback onOpenLegal;
  final VoidCallback onOpenLogin;
  final VoidCallback onLoggedOut;

  const AccountScreen({
    super.key,
    required this.onBack,
    required this.onOpenEditProfile,
    required this.onOpenEnquiries,
    required this.onOpenReviews,
    required this.onOpenSecurity,
    required this.onLocaleToggled,
    required this.onOpenFaqs,
    required this.onOpenAgency,
    required this.onOpenContact,
    required this.onOpenLegal,
    required this.onOpenLogin,
    required this.onLoggedOut,
  });

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _session = AppSession();
  final _authRepository = AuthRepository();
  bool _loggingOut = false;

  Future<void> _handleLogout() async {
    setState(() => _loggingOut = true);
    await _authRepository.logout();
    if (!mounted) return;
    setState(() => _loggingOut = false);
    widget.onLoggedOut();
  }

  @override
  Widget build(BuildContext context) {
    final isFrench = _session.isFrench;
    final isLoggedIn = _session.isLoggedIn;
    final displayName = isLoggedIn
        ? _session.userName
        : (isFrench ? 'Visiteur' : 'Guest Trekker');
    final displaySubtitle = isLoggedIn
        ? _session.email
        : (isFrench
            ? 'Connectez-vous pour gérer vos voyages'
            : 'Sign in to manage your treks & enquiries');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            Row(
              children: [
                AppBackButton(onTap: widget.onBack),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    isFrench ? 'Mon Celtic' : 'My Celtic',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.pageTitle,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Navy Profile Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  ClipOval(
                    child: SizedBox(
                      width: 60,
                      height: 60,
                      child: (_session.avatarUrl != null &&
                              _session.avatarUrl!.isNotEmpty)
                          ? AppNetworkImage(
                              imageUrl: _session.avatarUrl!,
                              memCacheWidth: 240,
                              errorWidget: _AvatarInitial(name: displayName),
                            )
                          : _AvatarInitial(name: displayName),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          displaySubtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.72),
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            if (!isLoggedIn) ...[
              _MenuCardTile(
                icon: Icons.login_rounded,
                title: isFrench
                    ? 'Se connecter / S\'inscrire'
                    : 'Sign in or register',
                subtitle: isFrench
                    ? 'Accédez à votre compte trekker'
                    : 'Access your Celtic Trekking account',
                onTap: widget.onOpenLogin,
              ),
              const SizedBox(height: 12),
            ] else ...[
              _MenuCardTile(
                icon: Icons.person_outline_rounded,
                title: isFrench ? 'Mon profil' : 'My profile',
                subtitle: isFrench
                    ? 'Informations personnelles & photo'
                    : 'Personal details & photo',
                onTap: widget.onOpenEditProfile,
              ),
              const SizedBox(height: 12),
            ],

            _MenuCardTile(
              icon: Icons.mail_outline_rounded,
              title: isFrench ? 'Mes demandes' : 'My enquiries',
              subtitle: isFrench
                  ? 'Vos échanges avec notre équipe'
                  : 'Your conversations with the team',
              onTap: widget.onOpenEnquiries,
            ),
            const SizedBox(height: 12),

            _MenuCardTile(
              icon: Icons.star_border_rounded,
              title: isFrench ? 'Mes avis' : 'My reviews',
              subtitle: isFrench
                  ? 'Récits que vous avez partagés'
                  : 'Stories you’ve shared',
              onTap: widget.onOpenReviews,
            ),
            const SizedBox(height: 12),

            if (isLoggedIn) ...[
              _MenuCardTile(
                icon: Icons.lock_outline_rounded,
                title: isFrench ? 'Sécurité' : 'Security',
                subtitle: isFrench
                    ? 'Modifier votre mot de passe'
                    : 'Change your password',
                onTap: widget.onOpenSecurity,
              ),
              const SizedBox(height: 12),
            ],

            _MenuCardTile(
              icon: Icons.language,
              title: isFrench ? 'Langue' : 'Language',
              subtitle: isFrench
                  ? 'Français · English available'
                  : 'English · Français available',
              onTap: () async {
                await _session.toggleLocale();
                widget.onLocaleToggled();
              },
            ),
            const SizedBox(height: 12),

            _MenuCardTile(
              icon: Icons.terrain_outlined,
              title: isFrench ? 'Aide & FAQ' : 'Help & FAQs',
              subtitle: isFrench
                  ? 'Réponses pour préparer votre route'
                  : 'Answers for the road ahead',
              onTap: widget.onOpenFaqs,
            ),
            const SizedBox(height: 12),

            _MenuCardTile(
              icon: Icons.terrain_outlined,
              title: isFrench ? 'Agence Celtic' : 'Celtic agency',
              subtitle: isFrench
                  ? 'Notre histoire, valeurs & équipe'
                  : 'Our story, values & team',
              onTap: widget.onOpenAgency,
            ),
            const SizedBox(height: 12),

            _MenuCardTile(
              icon: Icons.mail_outline_rounded,
              title: isFrench ? 'Nous contacter' : 'Contact us',
              subtitle: isFrench
                  ? 'Parler à un expert local'
                  : 'Speak to a local expert',
              onTap: widget.onOpenContact,
            ),
            const SizedBox(height: 12),

            _MenuCardTile(
              icon: Icons.lock_outline_rounded,
              title: isFrench ? 'Conditions & mentions' : 'Terms & legal',
              subtitle: isFrench
                  ? 'Réservation, assurance & mentions légales'
                  : 'Booking, insurance & legal notice',
              onTap: widget.onOpenLegal,
            ),

            if (isLoggedIn) ...[
              const SizedBox(height: 22),
              AppSecondaryButton(
                label: isFrench ? 'Se déconnecter' : 'Sign out',
                leadingIcon: Icons.logout_rounded,
                foregroundColor: AppColors.primaryBlue,
                backgroundColor: AppColors.white,
                loading: _loggingOut,
                onPressed: _handleLogout,
              ),
            ],

            const SizedBox(height: 24),
            const Center(
              child: Text(
                'CELTIC TREKKING · ADVENTURE',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvatarInitial extends StatelessWidget {
  final String name;

  const _AvatarInitial({required this.name});

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'G';
    return Container(
      color: AppColors.primaryBlue,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(
          color: AppColors.white,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MenuCardTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuCardTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
            boxShadow: AppTextStyles.cardShadow,
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primaryBlue, size: 22),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.darkText,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: AppTextStyles.subtitle.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.muted,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
