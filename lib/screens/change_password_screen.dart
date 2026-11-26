import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

import 'package:flutter/material.dart';

import '../core/services/auth_repository.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/form_validators.dart';
import '../core/widgets/app_text_field.dart';
import '../core/widgets/primary_button.dart';

/// F05: повторна автентифікація та зміна пароля у Firebase Auth.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    if (_current.text == _next.text) {
      setState(() => _error = 'Новий пароль повинен відрізнятися від старого.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await context.read<AuthProvider>().changePassword(
        currentPassword: _current.text,
        newPassword: _next.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Пароль успішно змінено у Firebase.')),
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) setState(() => _error = readableAuthError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Змінити пароль')),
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
                  const SizedBox(height: 12),
                  AppTextField(
                    label: 'Поточний пароль',
                    hint: 'Введіть поточний пароль',
                    controller: _current,
                    validator: FormValidators.requiredPassword,
                    obscureText: true,
                    icon: Icons.lock_outline_rounded,
                  ),
                  const SizedBox(height: 18),
                  AppTextField(
                    label: 'Новий пароль',
                    hint: 'Мінімум 8 символів',
                    controller: _next,
                    validator: FormValidators.password,
                    obscureText: true,
                    icon: Icons.lock_reset_rounded,
                  ),
                  const SizedBox(height: 18),
                  AppTextField(
                    label: 'Підтвердіть пароль',
                    hint: 'Повторіть новий пароль',
                    controller: _confirm,
                    validator: (value) =>
                        FormValidators.confirmPassword(value, _next.text),
                    obscureText: true,
                    icon: Icons.verified_user_outlined,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Мінімум 8 символів. Поточний пароль потрібен для підтвердження особи.',
                    style: TextStyle(color: AppTheme.muted, fontSize: 12),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  ],
                  const SizedBox(height: 25),
                  PrimaryButton(
                    label: _busy ? 'Оновлення...' : 'Оновити пароль',
                    onPressed: _busy ? null : _submit,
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
