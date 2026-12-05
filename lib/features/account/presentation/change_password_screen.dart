import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../data/profile_repository.dart';

/// Change password screen wired to PUT /api/v1/trekker/password.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _repo = ProfileRepository();
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _saving = false;
  String? _feedback;
  bool _success = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _feedback = null;
    });

    final res = await _repo.changePassword(
      currentPassword: _currentController.text,
      newPassword: _newController.text,
      confirmPassword: _confirmController.text,
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _success = res.success;
      _feedback = res.message;
      if (res.success) {
        _currentController.clear();
        _newController.clear();
        _confirmController.clear();
      }
    });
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
            Row(
              children: [
                const AppBackButton(),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    isFrench ? 'Sécurité' : 'Security',
                    style: AppTextStyles.pageTitle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              isFrench ? 'Changer le mot de passe' : 'Update your password',
              style: AppTextStyles.displayHero.copyWith(fontSize: 26),
            ),
            const SizedBox(height: 20),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _currentController,
                    obscureText: true,
                    validator: (v) => (v == null || v.isEmpty)
                        ? 'Current password required'
                        : null,
                    decoration: _dec(
                      isFrench ? 'Mot de passe actuel' : 'Current password',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _newController,
                    obscureText: true,
                    validator: (v) => (v == null || v.length < 8)
                        ? 'Minimum 8 characters'
                        : null,
                    decoration: _dec(
                      isFrench ? 'Nouveau mot de passe' : 'New password',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _confirmController,
                    obscureText: true,
                    validator: (v) => (v != _newController.text)
                        ? 'Passwords do not match'
                        : null,
                    decoration: _dec(
                      isFrench
                          ? 'Confirmer le nouveau mot de passe'
                          : 'Confirm new password',
                    ),
                  ),
                ],
              ),
            ),
            if (_feedback != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (_success ? AppColors.success : AppColors.error)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _feedback!,
                  style: TextStyle(
                    color: _success ? AppColors.success : AppColors.error,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            AppPrimaryButton(
              label: isFrench ? 'Mettre à jour' : 'Update password',
              loading: _saving,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _dec(String label) => InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.primaryBlue, width: 1.5),
        ),
      );
}
