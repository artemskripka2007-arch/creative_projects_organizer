import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

import 'package:flutter/material.dart';

import '../core/services/auth_repository.dart';
import '../core/utils/form_validators.dart';
import '../core/widgets/app_text_field.dart';
import '../core/widgets/auth_layout.dart';
import '../core/widgets/primary_button.dart';

/// F03: Firebase надсилає лист із посиланням для відновлення пароля.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false;
  String? _message;
  bool _success = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await context.read<AuthProvider>().resetPassword(email: _email.text);
      if (mounted) {
        setState(() {
          _success = true;
          _message =
              'Якщо акаунт існує, перевірте пошту: інструкції надіслані.';
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _success = false;
          _message = readableAuthError(error);
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      showBack: true,
      title: 'Відновлення доступу',
      subtitle: 'Вкажіть email, щоб отримати посилання для зміни пароля.',
      children: [
        Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Електронна пошта',
                hint: 'olena@example.com',
                controller: _email,
                validator: FormValidators.email,
                icon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 25),
              PrimaryButton(
                label: _busy ? 'Надсилання...' : 'Надіслати інструкції',
                onPressed: _busy ? null : _submit,
              ),
              if (_busy)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (_message != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    _message!,
                    style: TextStyle(
                      color: _success ? Colors.green.shade800 : Colors.red,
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
