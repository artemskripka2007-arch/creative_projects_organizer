import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

import 'package:flutter/material.dart';

import '../core/services/analytics_service.dart';
import '../core/services/auth_repository.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/form_validators.dart';
import '../core/widgets/app_text_field.dart';
import '../core/widgets/primary_button.dart';

/// Дозволені HTTPS-аватари; завантаження власних файлів — тема ЛР6.
const profileAvatarUrls = [
  'https://api.dicebear.com/9.x/initials/png?seed=CreativeSpaceA',
  'https://api.dicebear.com/9.x/initials/png?seed=CreativeSpaceB',
  'https://api.dicebear.com/9.x/initials/png?seed=CreativeSpaceC',
  'https://api.dicebear.com/9.x/initials/png?seed=CreativeSpaceD',
];

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    required this.name,
    required this.email,
    this.photoUrl,
    super.key,
  });
  final String name;
  final String email;
  final String? photoUrl;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  String? _selectedPhoto;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.name);
    _email = TextEditingController(text: widget.email);
    _selectedPhoto = widget.photoUrl;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final verificationRequested = await context
          .read<AuthProvider>()
          .updateProfile(
            name: _name.text,
            email: _email.text,
            photoUrl: _selectedPhoto,
          );
      try {
        await AnalyticsService.instance.logProfileUpdated();
      } catch (_) {}
      if (mounted) Navigator.of(context).pop(verificationRequested);
    } catch (error) {
      if (mounted) setState(() => _error = readableAuthError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Редагувати профіль')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 43,
                      backgroundColor: AppTheme.paleGreen,
                      backgroundImage: _selectedPhoto == null
                          ? null
                          : NetworkImage(_selectedPhoto!),
                      child: _selectedPhoto == null
                          ? const Icon(
                              Icons.person_rounded,
                              color: AppTheme.forest,
                              size: 47,
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Center(child: Text('Оберіть фотографію профілю')),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      for (final url in profileAvatarUrls)
                        ChoiceChip(
                          label: CircleAvatar(
                            radius: 22,
                            backgroundImage: NetworkImage(url),
                          ),
                          selected: _selectedPhoto == url,
                          onSelected: _busy
                              ? null
                              : (_) => setState(() => _selectedPhoto = url),
                        ),
                      ChoiceChip(
                        label: const Text('Без фото'),
                        selected: _selectedPhoto == null,
                        onSelected: _busy
                            ? null
                            : (_) => setState(() => _selectedPhoto = null),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  AppTextField(
                    label: 'Ім’я',
                    hint: 'Ваше ім’я',
                    controller: _name,
                    validator: FormValidators.name,
                    icon: Icons.person_outline_rounded,
                  ),
                  const SizedBox(height: 18),
                  AppTextField(
                    label: 'Електронна пошта',
                    hint: 'email@example.com',
                    controller: _email,
                    validator: FormValidators.email,
                    icon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Якщо змінити email, Firebase надішле лист для підтвердження нової адреси.',
                    style: TextStyle(color: AppTheme.muted, fontSize: 12),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  ],
                  const SizedBox(height: 28),
                  PrimaryButton(
                    label: _busy ? 'Збереження...' : 'Зберегти профіль',
                    onPressed: _busy ? null : _save,
                  ),
                  if (_busy)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
