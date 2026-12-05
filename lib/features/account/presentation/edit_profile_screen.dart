import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/state/app_session.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../data/profile_repository.dart';

/// Edit Profile screen (Image 8) supporting avatar upload & profile update.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _repo = ProfileRepository();
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  bool _saving = false;
  bool _uploadingAvatar = false;
  String? _feedback;
  bool _success = false;

  @override
  void initState() {
    super.initState();
    final session = AppSession();
    _nameController = TextEditingController(text: session.userName);
    _emailController = TextEditingController(text: session.email);
    _phoneController = TextEditingController(text: session.phone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadPhoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;

      setState(() {
        _uploadingAvatar = true;
        _feedback = null;
      });
      final res = await _repo.uploadAvatar(picked.path);
      if (!mounted) return;
      setState(() {
        _uploadingAvatar = false;
        _success = res.success;
        _feedback = res.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _uploadingAvatar = false;
        _success = false;
        _feedback = 'Unable to pick image on this device.';
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _feedback = null;
    });
    final res = await _repo.updateProfile(
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _success = res.success;
      _feedback = res.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = AppSession();
    final isFrench = session.isFrench;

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
                    isFrench ? 'Modifier le profil' : 'Edit profile',
                    style: AppTextStyles.pageTitle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Center(
              child: Column(
                children: [
                  ClipOval(
                    child: SizedBox(
                      width: 84,
                      height: 84,
                      child: (session.avatarUrl != null &&
                              session.avatarUrl!.isNotEmpty)
                          ? AppNetworkImage(
                              imageUrl: session.avatarUrl!,
                              memCacheWidth: 300,
                              errorWidget: _initialAvatar(session.userName),
                            )
                          : _initialAvatar(session.userName),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _uploadingAvatar ? null : _pickAndUploadPhoto,
                    child: Text(
                      _uploadingAvatar
                          ? (isFrench ? 'Envoi...' : 'Uploading...')
                          : (isFrench
                              ? 'Changer la photo de profil'
                              : 'Change profile photo'),
                      style: const TextStyle(
                        color: AppColors.primaryBlue,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label(isFrench ? 'Nom complet' : 'Full name'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameController,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Name is required'
                        : null,
                    decoration: _decoration(),
                  ),
                  const SizedBox(height: 16),
                  _label(isFrench ? 'Adresse e-mail' : 'Email address'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) => (v == null || !v.contains('@'))
                        ? 'Valid email required'
                        : null,
                    decoration: _decoration(),
                  ),
                  const SizedBox(height: 16),
                  _label(isFrench ? 'Téléphone' : 'Phone number'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: _decoration(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              isFrench
                  ? 'Vos coordonnées aident notre équipe à préparer votre voyage.'
                  : 'Your details help our team plan your journey.',
              style: AppTextStyles.subtitle.copyWith(fontSize: 12.5),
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
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            AppPrimaryButton(
              label: isFrench ? 'Enregistrer' : 'Save changes',
              loading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }

  Widget _initialAvatar(String name) {
    final letter = name.isNotEmpty ? name[0].toUpperCase() : 'T';
    return Container(
      color: AppColors.navy,
      alignment: Alignment.center,
      child: Text(
        letter,
        style: const TextStyle(
          color: AppColors.white,
          fontSize: 30,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _label(String text) => Text(
        text,
        style: const TextStyle(
          color: AppColors.muted,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      );

  InputDecoration _decoration() => InputDecoration(
        filled: true,
        fillColor: AppColors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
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
