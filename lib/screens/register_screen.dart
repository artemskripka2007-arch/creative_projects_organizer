import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

import 'package:flutter/material.dart';

import '../core/services/analytics_service.dart';
import '../core/services/auth_repository.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/form_validators.dart';
import '../core/widgets/app_text_field.dart';
import '../core/widgets/auth_layout.dart';
import '../core/widgets/primary_button.dart';

/// F01: реєстрація з валідацією Form і Firebase Auth.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    AnalyticsService.instance.logScreen('register').catchError((Object _) {});
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await context.read<AuthProvider>().signUp(
        name: _name.text,
        email: _email.text,
        password: _password.text,
      );
      try {
        await AnalyticsService.instance.logSignUp();
      } catch (_) {}
      // Повертаємося з вкладеного маршруту реєстрації до AuthGate.
      // Firebase авторизує нового користувача, AuthGate відкриє головний екран.
      if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (error) {
      if (mounted) setState(() => _error = readableAuthError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      showBack: true,
      title: 'Створити акаунт',
      subtitle: 'Зберігайте свої творчі ідеї в одному місці',
      children: [
        Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Ваше ім’я',
                hint: 'Олена',
                controller: _name,
                validator: FormValidators.name,
                icon: Icons.person_outline_rounded,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 17),
              AppTextField(
                label: 'Електронна пошта',
                hint: 'olena@example.com',
                controller: _email,
                validator: FormValidators.email,
                icon: Icons.alternate_email_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 17),
              AppTextField(
                label: 'Пароль',
                hint: 'Мінімум 8 символів',
                controller: _password,
                validator: FormValidators.password,
                icon: Icons.lock_outline_rounded,
                obscureText: true,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 17),
              AppTextField(
                label: 'Підтвердіть пароль',
                hint: 'Повторіть пароль',
                controller: _confirm,
                validator: (value) =>
                    FormValidators.confirmPassword(value, _password.text),
                icon: Icons.verified_user_outlined,
                obscureText: true,
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 26),
              PrimaryButton(
                label: _busy ? 'Створення акаунта...' : 'Зареєструватися',
                onPressed: _busy ? null : _submit,
              ),
              if (_busy)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Center(child: CircularProgressIndicator()),
                ),
              const SizedBox(height: 18),
              Center(
                child: TextButton(
                  onPressed: _busy ? null : () => Navigator.of(context).pop(),
                  child: const Text(
                    'Вже маєте акаунт? Увійти',
                    style: TextStyle(color: AppTheme.forest),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
