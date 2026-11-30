import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../data/auth_repository.dart';

/// Registration screen ("Join the adventure") matching the designed UI.
class RegisterScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onRegistered;

  const RegisterScreen({
    super.key,
    required this.onBack,
    required this.onRegistered,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _authRepository = AuthRepository();
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    final result = await _authRepository.register(
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      password: _passwordController.text,
      passwordConfirmation: _confirmPasswordController.text,
    );
    if (!mounted) return;

    if (result.success) {
      widget.onRegistered();
    } else {
      setState(() {
        _loading = false;
        _error = result.message;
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
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
          children: [
            // Header row
            Row(
              children: [
                AppBackButton(onTap: widget.onBack),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    isFrench ? 'Rejoindre l\'aventure' : 'Join the adventure',
                    style: AppTextStyles.pageTitle,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Text(
              isFrench
                  ? 'Un monde de sentiers\nvous attend.'
                  : 'A world of trails\nawaits you.',
              style: AppTextStyles.displayHero,
            ),

            const SizedBox(height: 24),

            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FieldLabel(text: isFrench ? 'Nom complet' : 'Full name'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? (isFrench
                            ? 'Veuillez saisir votre nom'
                            : 'Full name is required')
                        : null,
                    decoration: _inputDecoration(hint: 'Marie Curie'),
                  ),
                  const SizedBox(height: 16),

                  _FieldLabel(
                    text: isFrench ? 'Adresse e-mail' : 'Email address',
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return isFrench
                            ? 'Veuillez saisir votre e-mail'
                            : 'Email address is required';
                      }
                      if (!v.contains('@')) {
                        return isFrench
                            ? 'Adresse e-mail invalide'
                            : 'Enter a valid email address';
                      }
                      return null;
                    },
                    decoration: _inputDecoration(hint: 'marie@example.com'),
                  ),
                  const SizedBox(height: 16),

                  _FieldLabel(
                    text: isFrench ? 'Numéro de téléphone' : 'Phone number',
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: _inputDecoration(hint: '+33 6 12 34 56 78'),
                  ),
                  const SizedBox(height: 16),

                  _FieldLabel(text: isFrench ? 'Mot de passe' : 'Password'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return isFrench
                            ? 'Mot de passe requis'
                            : 'Password is required';
                      }
                      if (v.length < 8) {
                        return isFrench
                            ? 'Minimum 8 caractères'
                            : 'Use at least 8 characters';
                      }
                      return null;
                    },
                    decoration: _inputDecoration(
                      hint: '••••••••••••',
                      suffixIcon: IconButton(
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: AppColors.muted,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  _FieldLabel(
                    text: isFrench
                        ? 'Confirmer le mot de passe'
                        : 'Confirm password',
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirm,
                    validator: (v) {
                      if (v != _passwordController.text) {
                        return isFrench
                            ? 'Les mots de passe ne correspondent pas'
                            : 'Passwords do not match';
                      }
                      return null;
                    },
                    decoration: _inputDecoration(
                      hint: '••••••••••••',
                      suffixIcon: IconButton(
                        onPressed: () => setState(
                          () => _obscureConfirm = !_obscureConfirm,
                        ),
                        icon: Icon(
                          _obscureConfirm
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: AppColors.muted,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            Text(
              isFrench
                  ? 'En vous inscrivant, vous acceptez nos Conditions Générales.'
                  : 'By joining, you agree to our Terms & Conditions.',
              style: AppTextStyles.subtitle.copyWith(fontSize: 12),
            ),

            if (_error != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    color: AppColors.error,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 20),
            AppPrimaryButton(
              label: isFrench ? 'Créer mon compte' : 'Create my account',
              loading: _loading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.subtle, fontSize: 14.5),
      filled: true,
      fillColor: AppColors.white,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.muted,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
