import 'settings_screen.dart';

import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/services/crash_reporting_service.dart';
import '../core/theme/app_theme.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';

/// F04, F06: дані профілю беруться з Firebase Auth, а не з макета.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({required this.onLogout, super.key});
  final VoidCallback onLogout;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? get _user => context.read<AuthProvider>().user;

  Future<void> _editProfile() async {
    final user = _user;
    if (user == null) return;
    final emailVerificationRequested = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => EditProfileScreen(
          name: user.displayName ?? '',
          email: user.email ?? '',
          photoUrl: user.photoURL,
        ),
      ),
    );
    if (!mounted || emailVerificationRequested == null) return;
    setState(() {});
    final text = emailVerificationRequested
        ? 'Профіль збережено. Для зміни email підтвердьте нову адресу в листі.'
        : 'Профіль оновлено у Firebase.';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _sendCrashlyticsTest() async {
    try {
      await CrashReportingService.instance.sendTestNonFatal();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Тестову нефатальну помилку передано в Crashlytics. Перевірте консоль через кілька хвилин.',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Не вдалося передати помилку: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AuthProvider>();
    final user = _user;
    final name = (user?.displayName?.trim().isNotEmpty ?? false)
        ? user!.displayName!
        : 'Користувач Creative Space';
    final email = user?.email ?? 'Email не вказано';
    final photo = user?.photoURL;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 36),
          children: [
            const Text(
              'Мій профіль',
              style: TextStyle(
                color: AppTheme.ink,
                fontSize: 27,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 25),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 39,
                    backgroundColor: AppTheme.paleGreen,
                    backgroundImage: photo == null ? null : NetworkImage(photo),
                    child: photo == null
                        ? const Icon(
                            Icons.person_rounded,
                            size: 43,
                            color: AppTheme.forest,
                          )
                        : null,
                  ),
                  const SizedBox(height: 15),
                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppTheme.ink,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    email,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppTheme.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _ProfileAction(
              icon: Icons.edit_outlined,
              title: 'Редагувати профіль',
              subtitle: 'Ім’я, email і фото',
              onTap: _editProfile,
            ),
            _ProfileAction(
              icon: Icons.lock_outline_rounded,
              title: 'Змінити пароль',
              subtitle: 'Безпека акаунта',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ChangePasswordScreen(),
                ),
              ),
            ),
            _ProfileAction(
              icon: Icons.settings_outlined,
              title: 'Налаштування',
              subtitle: 'Відображення проєктів та етапів',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              ),
            ),
            if (kDebugMode && CrashReportingService.instance.isSupported)
              _ProfileAction(
                icon: Icons.bug_report_outlined,
                title: 'Тест Crashlytics (ЛР4)',
                subtitle: 'Надіслати контрольовану нефатальну помилку',
                onTap: _sendCrashlyticsTest,
              ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: widget.onLogout,
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Вийти з акаунта'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFB23B35),
                minimumSize: const Size.fromHeight(52),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Дані профілю зберігаються у Firebase Authentication, а налаштування застосунку — локально через SharedPreferences.',
              style: TextStyle(color: AppTheme.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileAction extends StatelessWidget {
  const _ProfileAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: AppTheme.forest),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppTheme.ink,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: AppTheme.muted, fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
