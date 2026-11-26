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
import 'forgot_password_screen.dart';
import 'register_screen.dart';

/// F02: реальний вхід через Firebase Authentication.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    AnalyticsService.instance.logScreen('login').catchError((Object _) {});
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await context.read<AuthProvider>().signIn(
        email: _email.text,
        password: _password.text,
      );
      try {
        await AnalyticsService.instance.logLogin();
      } catch (_) {}
      // AuthGate автоматично відкриє HomeScreen після зміни стану Firebase.
    } catch (error) {
      if (mounted) setState(() => _error = readableAuthError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Вітаємо у Creative Space',
      subtitle: 'Плануйте свої ідеї з натхненням',
      children: [
        Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Електронна пошта',
                hint: 'art@example.com',
                controller: _email,
                validator: FormValidators.email,
                icon: Icons.alternate_email_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 18),
              AppTextField(
                label: 'Пароль',
                hint: 'Введіть пароль',
                controller: _password,
                validator: FormValidators.requiredPassword,
                icon: Icons.lock_outline_rounded,
                obscureText: true,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _busy
                      ? null
                      : () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ForgotPasswordScreen(),
                          ),
                        ),
                  child: const Text('Забули пароль?'),
                ),
              ),
              if (_error != null) ...[
                Text(_error!, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 15),
              PrimaryButton(
                label: _busy ? 'Виконується вхід...' : 'Увійти',
                onPressed: _busy ? null : _submit,
              ),
              if (_busy)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Center(child: CircularProgressIndicator()),
                ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Flexible(
                    child: Text(
                      'Немає акаунта?',
                      style: TextStyle(color: AppTheme.muted),
                    ),
                  ),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const RegisterScreen(),
                            ),
                          ),
                    child: const Text('Зареєструватися'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
