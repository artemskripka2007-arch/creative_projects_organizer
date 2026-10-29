import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';

import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/change_password_screen.dart';
import 'screens/edit_profile_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CreativeSpaceApp());
}

class CreativeSpaceApp extends StatelessWidget {
  const CreativeSpaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Creative Space',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const _LoginPage(),
    );
  }
}

// -----------------------------
// ЕКРАН АВТОРИЗАЦІЇ
// -----------------------------

class _LoginPage extends StatelessWidget {
  const _LoginPage();

  @override
  Widget build(BuildContext context) {
    return LoginScreen(
      onLogin: () {
        _openHome(context);
      },
      onRegister: () {
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const _RegisterPage()));
      },
      onForgotPassword: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()));
      },
    );
  }
}

// -----------------------------
// ЕКРАН РЕЄСТРАЦІЇ
// -----------------------------

class _RegisterPage extends StatelessWidget {
  const _RegisterPage();

  @override
  Widget build(BuildContext context) {
    return RegisterScreen(
      onRegister: () {
        _openHome(context);
      },
      onLogin: () {
        Navigator.of(context).pop();
      },
    );
  }
}

// -----------------------------
// ГОЛОВНИЙ ЕКРАН
// -----------------------------

class _HomePage extends StatelessWidget {
  const _HomePage();

  @override
  Widget build(BuildContext context) {
    return HomeScreen(
      onProfile: () {
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const _ProfilePage()));
      },
    );
  }
}

// -----------------------------
// ПРОФІЛЬ КОРИСТУВАЧА
// -----------------------------

class _ProfilePage extends StatelessWidget {
  const _ProfilePage();

  @override
  Widget build(BuildContext context) {
    return ProfileScreen(
      onEditProfile: () {
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const EditProfileScreen()));
      },
      onChangePassword: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const ChangePasswordScreen()));
      },
      onLogout: () {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const _LoginPage()),
          (route) => false,
        );
      },
    );
  }
}

// -----------------------------
// ДЕМОНСТРАЦІЙНИЙ ВХІД
// -----------------------------

void _openHome(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const _HomePage()),
    (route) => false,
  );
}
