import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/custom_text_field.dart';
import '../core/widgets/primary_button.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({
    super.key,
    required this.onRegister,
    required this.onLogin,
  });

  final VoidCallback onRegister;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text(
          'Реєстрація',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppTheme.paleGreen,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.person_add_alt_1_rounded,
                      size: 34,
                      color: AppTheme.forest,
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'Створити акаунт',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.ink,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Приєднуйтесь до Creative Space\n'
                    'та втілюйте свої творчі ідеї.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.muted,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 32),

                  const CustomTextField(
                    label: "Ваше ім'я",
                    hint: "Введіть ваше ім'я",
                    prefixIcon: Icons.person_outline,
                    keyboardType: TextInputType.name,
                  ),

                  const SizedBox(height: 18),

                  const CustomTextField(
                    label: 'Електронна пошта',
                    hint: 'example@gmail.com',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),

                  const SizedBox(height: 18),

                  const CustomTextField(
                    label: 'Пароль',
                    hint: 'Створіть пароль',
                    prefixIcon: Icons.lock_outline,
                    isPassword: true,
                  ),

                  const SizedBox(height: 18),

                  const CustomTextField(
                    label: 'Підтвердіть пароль',
                    hint: 'Повторіть пароль',
                    prefixIcon: Icons.verified_user_outlined,
                    isPassword: true,
                  ),

                  const SizedBox(height: 14),

                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, color: AppTheme.muted, size: 17),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Для безпеки використовуйте пароль '
                          'довжиною не менше 8 символів.',
                          style: TextStyle(
                            color: AppTheme.muted,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  PrimaryButton(
                    text: 'Зареєструватися',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: onRegister,
                  ),

                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Flexible(
                        child: Text(
                          'Вже маєте акаунт?',
                          style: TextStyle(color: AppTheme.muted, fontSize: 14),
                        ),
                      ),
                      TextButton(
                        onPressed: onLogin,
                        child: const Text(
                          'Увійти',
                          style: TextStyle(
                            color: AppTheme.forest,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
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
