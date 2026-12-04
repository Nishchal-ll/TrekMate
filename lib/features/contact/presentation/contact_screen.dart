import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../data/contact_repository.dart';
import '../data/models/contact_info.dart';

/// Contact & Enquiries screen populated strictly from /api/v1/contact/info and /contact/send.
class ContactScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const ContactScreen({
    super.key,
    this.onBack,
  });

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _repository = ContactRepository();
  final _session = AppSession();
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  final _messageController = TextEditingController();

  ContactInfo? _info;
  bool _loadingInfo = true;
  String? _infoError;

  bool _submitting = false;
  String? _feedbackMessage;
  bool _feedbackSuccess = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: _session.isLoggedIn ? _session.userName : '',
    );
    _emailController = TextEditingController(
      text: _session.isLoggedIn ? _session.email : '',
    );
    _phoneController = TextEditingController(
      text: _session.isLoggedIn ? _session.phone : '',
    );
    _loadContactInfo();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadContactInfo() async {
    setState(() {
      _loadingInfo = true;
      _infoError = null;
    });

    try {
      final info = await _repository.fetchContactInfo();
      if (!mounted) return;
      setState(() {
        _info = info;
        _loadingInfo = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingInfo = false;
        _infoError = _session.isFrench
            ? 'Impossible de charger les coordonnées.'
            : 'Unable to load office contact details.';
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _submitting = true;
      _feedbackMessage = null;
    });

    final result = await _repository.submitContact(
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      message: _messageController.text,
    );

    if (!mounted) return;
    setState(() {
      _submitting = false;
      _feedbackSuccess = result.success;
      _feedbackMessage = result.message;
      if (result.success) {
        _messageController.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isFrench = _session.isFrench;
    final info = _info;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            Row(
              children: [
                AppBackButton(onTap: widget.onBack),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    isFrench ? 'Contact & Demandes' : 'Contact & Enquiries',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.pageTitle,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            if (_loadingInfo)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: AppColors.primaryBlue,
                  ),
                ),
              )
            else if (_infoError != null)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(_infoError!, style: AppTextStyles.subtitle),
                    ),
                    TextButton(
                      onPressed: _loadContactInfo,
                      child: Text(
                        isFrench ? 'Réessayer' : 'Retry',
                        style: const TextStyle(
                          color: AppColors.primaryBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else if (info != null) ...[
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
                      info.siteName,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isFrench
                          ? 'Une question sur un trek ou un départ sur mesure ? Écrivez à notre équipe.'
                          : 'Have a question about a trek or custom departure? Reach our team.',
                      style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.78),
                        fontSize: 13.5,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (info.address.isNotEmpty) ...[
                _InfoTile(
                  icon: Icons.location_on_outlined,
                  title: isFrench ? 'Adresse' : 'Office address',
                  subtitle: info.addressLine2.isNotEmpty
                      ? '${info.address}, ${info.addressLine2}'
                      : info.address,
                ),
                const SizedBox(height: 10),
              ],
              if (info.phone.isNotEmpty) ...[
                _InfoTile(
                  icon: Icons.phone_outlined,
                  title: isFrench ? 'Téléphone' : 'Phone',
                  subtitle: info.phone,
                ),
                const SizedBox(height: 10),
              ],
              if (info.email.isNotEmpty) ...[
                _InfoTile(
                  icon: Icons.mail_outline_rounded,
                  title: 'Email',
                  subtitle: info.email,
                ),
                const SizedBox(height: 10),
              ],
              if (info.workingDays.isNotEmpty)
                _InfoTile(
                  icon: Icons.schedule_rounded,
                  title: isFrench ? 'Horaires' : 'Office hours',
                  subtitle:
                      '${info.workingDays} · ${info.openingTime} – ${info.closingTime}',
                ),
              if (info.contacts.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  isFrench ? 'Votre équipe locale' : 'Local team contacts',
                  style: AppTextStyles.sectionTitle.copyWith(fontSize: 17),
                ),
                const SizedBox(height: 10),
                ...info.contacts.map(
                  (member) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _InfoTile(
                      icon: Icons.person_outline_rounded,
                      title: member.name,
                      subtitle: member.role.isNotEmpty
                          ? '${member.role} · ${member.phone}'
                          : member.phone,
                    ),
                  ),
                ),
              ],
            ],

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
                boxShadow: AppTextStyles.cardShadow,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isFrench ? 'Envoyer un message' : 'Send an enquiry',
                      style: AppTextStyles.sectionTitle.copyWith(fontSize: 18),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isFrench
                          ? 'Nous vous répondrons dans les plus brefs délais.'
                          : 'We usually reply within one business day.',
                      style: AppTextStyles.subtitle,
                    ),
                    const SizedBox(height: 16),
                    _buildField(
                      controller: _nameController,
                      label: isFrench ? 'Nom complet' : 'Full name',
                      hint: 'Marie Curie',
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? (isFrench ? 'Nom requis' : 'Name is required')
                          : null,
                    ),
                    const SizedBox(height: 12),
                    _buildField(
                      controller: _emailController,
                      label: 'Email',
                      hint: 'marie@example.com',
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return isFrench
                              ? 'Email requis'
                              : 'Email is required';
                        }
                        if (!v.contains('@')) {
                          return isFrench
                              ? 'Email invalide'
                              : 'Enter a valid email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildField(
                      controller: _phoneController,
                      label: isFrench
                          ? 'Téléphone (optionnel)'
                          : 'Phone (optional)',
                      hint: '+33 6 12 34 56 78',
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 12),
                    _buildField(
                      controller: _messageController,
                      label: 'Message',
                      hint: isFrench
                          ? 'Parlez-nous de votre projet de trek...'
                          : 'Tell us about the trek or dates you have in mind...',
                      maxLines: 4,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? (isFrench ? 'Message requis' : 'Message is required')
                          : null,
                    ),
                    if (_feedbackMessage != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: (_feedbackSuccess
                                  ? AppColors.success
                                  : AppColors.error)
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _feedbackMessage!,
                          style: TextStyle(
                            color: _feedbackSuccess
                                ? AppColors.success
                                : AppColors.error,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    AppPrimaryButton(
                      label: isFrench ? 'Envoyer la demande' : 'Send enquiry',
                      loading: _submitting,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(fontSize: 14.5, color: AppColors.darkText),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.subtle, fontSize: 14),
        filled: true,
        fillColor: AppColors.inputBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.primaryBlue, width: 1.4),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: AppTextStyles.cardShadow,
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryBlue, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.darkText,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTextStyles.subtitle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
