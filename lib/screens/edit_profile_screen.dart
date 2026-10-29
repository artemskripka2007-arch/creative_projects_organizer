import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/custom_text_field.dart';
import '../core/widgets/primary_button.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController(text: 'Олена Коваль');

  final _emailController = TextEditingController(text: 'olena@example.com');

  final _aboutController = TextEditingController(
    text: 'Люблю малювати та створювати нові ідеї.',
  );

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _aboutController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (_nameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Ім'я та email не можуть бути порожніми."),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Демонстраційний режим: дані перевірено, '
          'але зміни не збережено.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text(
          'Редагування профілю',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 450),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: AppTheme.paleGreen,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        size: 55,
                        color: AppTheme.forest,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Center(
                    child: TextButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Завантаження фотографій буде '
                              'підключено в наступній лабораторній.',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('Змінити фотографію'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppTheme.forest,
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  const Text(
                    'Особисті дані',
                    style: TextStyle(
                      color: AppTheme.ink,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Оновіть інформацію про свій профіль.',
                    style: TextStyle(color: AppTheme.muted, fontSize: 14),
                  ),

                  const SizedBox(height: 28),

                  CustomTextField(
                    label: "Ім'я та прізвище",
                    hint: "Введіть ім'я",
                    controller: _nameController,
                    prefixIcon: Icons.person_outline,
                    keyboardType: TextInputType.name,
                  ),

                  const SizedBox(height: 20),

                  CustomTextField(
                    label: 'Електронна пошта',
                    hint: 'example@gmail.com',
                    controller: _emailController,
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),

                  const SizedBox(height: 20),

                  CustomTextField(
                    label: 'Про себе',
                    hint: 'Розкажіть про свої творчі інтереси',
                    controller: _aboutController,
                    prefixIcon: Icons.edit_note_outlined,
                  ),

                  const SizedBox(height: 30),

                  PrimaryButton(
                    text: 'Зберегти зміни',
                    icon: Icons.check_rounded,
                    onPressed: _saveProfile,
                  ),

                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Скасувати',
                        style: TextStyle(
                          color: AppTheme.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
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
