import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, child) {
        return Scaffold(
          appBar: AppBar(title: const Text('Налаштування')),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(22),
              children: [
                const Icon(
                  Icons.settings_outlined,
                  size: 60,
                  color: AppTheme.forest,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Налаштуй Creative Space під себе',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.ink,
                  ),
                ),
                const SizedBox(height: 24),
                Card(
                  child: SwitchListTile(
                    secondary: const Icon(Icons.folder_outlined),
                    title: const Text('Завершені проєкти'),
                    subtitle: const Text(
                      'Показувати завершені проєкти у списку',
                    ),
                    value: settings.showCompletedProjects,
                    onChanged: settings.setShowCompletedProjects,
                  ),
                ),
                Card(
                  child: SwitchListTile(
                    secondary: const Icon(Icons.checklist),
                    title: const Text('Завершені етапи'),
                    subtitle: const Text('Показувати виконані етапи проєкту'),
                    value: settings.showCompletedStages,
                    onChanged: settings.setShowCompletedStages,
                  ),
                ),
                Card(
                  child: SwitchListTile(
                    secondary: const Icon(Icons.view_agenda_outlined),
                    title: const Text('Компактний режим'),
                    subtitle: const Text('Зменшити розмір карток проєктів'),
                    value: settings.compactMode,
                    onChanged: settings.setCompactMode,
                  ),
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: () async {
                    await settings.resetSettings();

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Налаштування скинуто')),
                      );
                    }
                  },
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Скинути налаштування'),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Налаштування зберігаються локально '
                  'на пристрої за допомогою SharedPreferences.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.muted, fontSize: 13),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
