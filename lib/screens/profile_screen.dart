import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.onEditProfile,
    required this.onChangePassword,
    required this.onLogout,
  });

  final VoidCallback onEditProfile;
  final VoidCallback onChangePassword;
  final VoidCallback onLogout;

  void _showDemoMessage(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Цю функцію буде підключено '
          'в наступних лабораторних роботах.',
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
          'Мій профіль',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 550),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 30),
              children: [
                Center(
                  child: Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      color: AppTheme.paleGreen,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: AppTheme.forest,
                      size: 58,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'Олена Коваль',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.ink,
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'olena@example.com',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.muted, fontSize: 14),
                ),

                const SizedBox(height: 12),

                Center(
                  child: TextButton.icon(
                    onPressed: () => _showDemoMessage(context),
                    icon: const Icon(Icons.camera_alt_outlined, size: 19),
                    label: const Text('Змінити фото'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.forest,
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                const Text(
                  'Обліковий запис',
                  style: TextStyle(
                    color: AppTheme.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 14),

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Column(
                    children: [
                      _ProfileMenuItem(
                        icon: Icons.edit_outlined,
                        title: 'Редагувати профіль',
                        subtitle: "Ім'я та контактні дані",
                        onTap: onEditProfile,
                      ),

                      const Divider(height: 1, indent: 65),

                      _ProfileMenuItem(
                        icon: Icons.lock_outline,
                        title: 'Змінити пароль',
                        subtitle: 'Безпека акаунта',
                        onTap: onChangePassword,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                const Text(
                  'Налаштування',
                  style: TextStyle(
                    color: AppTheme.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 14),

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Column(
                    children: [
                      _ProfileMenuItem(
                        icon: Icons.language_outlined,
                        title: 'Мова застосунку',
                        subtitle: 'Українська',
                        onTap: () => _showDemoMessage(context),
                      ),

                      const Divider(height: 1, indent: 65),

                      _ProfileMenuItem(
                        icon: Icons.palette_outlined,
                        title: 'Оформлення',
                        subtitle: 'Світла тема',
                        onTap: () => _showDemoMessage(context),
                      ),

                      const Divider(height: 1, indent: 65),

                      _ProfileMenuItem(
                        icon: Icons.info_outline,
                        title: 'Про застосунок',
                        subtitle: 'Creative Space • Версія 1.0',
                        onTap: () => showAboutDialog(
                          context: context,
                          applicationName: 'Creative Space',
                          applicationVersion: '1.0',
                          applicationLegalese:
                              'Навчальний Flutter-проєкт. '
                              'Варіант №26.',
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                OutlinedButton.icon(
                  onPressed: onLogout,
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Вийти з акаунта'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFB44444),
                    side: const BorderSide(color: Color(0xFFE9C9C9)),
                    minimumSize: const Size(double.infinity, 54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'Creative Space\n'
                  'Твори. Плануй. Втілюй.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.muted,
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  const _ProfileMenuItem({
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
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppTheme.paleGreen,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(icon, color: AppTheme.forest, size: 23),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: AppTheme.ink,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: AppTheme.muted, fontSize: 12),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppTheme.muted),
    );
  }
}
