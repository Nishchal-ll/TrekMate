import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../data/auth_repository.dart';

/// Sign-in screen ("Welcome back") matching the designed Celtic Trekking UI.
class LoginScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onOpenRegister;
  final VoidCallback onAuthenticated;
  final VoidCallback onContinueAsGuest;

  const LoginScreen({
    super.key,
    required this.onBack,
    required this.onOpenRegister,
    required this.onAuthenticated,
    required this.onContinueAsGuest,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _authRepository = AuthRepository();
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    final result = await _authRepository.login(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;

    if (result.success) {
      widget.onAuthenticated();
    } else {
      setState(() {
        _loading = false;
        _error = result.message;
      });
    }
  }

  void _fillDemoCredentials() {
    _emailController.text = 'customer@celtictrekking.com';
    _passwordController.text = 'password';
    setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    final isFrench = AppSession().isFrench;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
          children: [
            // Header row
            Row(
              children: [
                AppBackButton(onTap: widget.onBack),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    isFrench ? 'Bon retour' : 'Welcome back',
                    style: AppTextStyles.pageTitle,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            Text(
              isFrench
                  ? 'Les montagnes\nvous appellent.'
                  : 'The mountains\nare calling.',
              style: AppTextStyles.displayHero,
            ),
            const SizedBox(height: 10),
            Text(
              isFrench
                  ? 'Connectez-vous pour préparer votre prochaine aventure.'
                  : 'Sign in to plan your next chapter.',
              style: AppTextStyles.body,
            ),

            const SizedBox(height: 26),

            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FieldLabel(
                    text: isFrench ? 'Adresse e-mail' : 'Email address',
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.darkText,
                    ),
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
                    decoration: _inputDecoration(
                      hint: 'customer@celtictrekking.com',
                    ),
                  ),
                  const SizedBox(height: 18),
                  _FieldLabel(
                    text: isFrench ? 'Mot de passe' : 'Password',
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.darkText,
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return isFrench
                            ? 'Veuillez saisir votre mot de passe'
                            : 'Password is required';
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
                ],
              ),
            ),

            if (_error != null) ...[
              const SizedBox(height: 14),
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

            const SizedBox(height: 24),
            AppPrimaryButton(
              label: isFrench ? 'Se connecter' : 'Sign in',
              loading: _loading,
              onPressed: _submit,
            ),

            const SizedBox(height: 12),

            Center(
              child: GestureDetector(
                onTap: _fillDemoCredentials,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    isFrench
                        ? 'Compte démo · Appuyer pour remplir'
                        : 'Demo account · Tap here to fill credentials',
                    style: AppTextStyles.subtitle.copyWith(fontSize: 12.5),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 28),

            GestureDetector(
              onTap: widget.onOpenRegister,
              child: Wrap(
                children: [
                  Text(
                    isFrench
                        ? 'Nouveau sur Celtic ?  '
                        : 'New to Celtic?  ',
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  Text(
                    isFrench ? 'Créer un compte' : 'Create an account',
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),
            AppSecondaryButton(
              label: isFrench
                  ? 'Continuer en tant qu\'invité'
                  : 'Continue exploring as a guest',
              onPressed: widget.onContinueAsGuest,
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
