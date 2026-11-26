import '../providers/settings_provider.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/project_card.dart';
import '../providers/projects_provider.dart';
import 'project_details_screen.dart';
import 'project_form_screen.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = context.read<ProjectsProvider>().search;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _filter({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String> onChanged,
  }) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          isDense: true,
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(item, overflow: TextOverflow.ellipsis),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProjectsProvider>(
      builder: (context, provider, child) {
        final settings = context.watch<SettingsProvider>();
        final projects = provider.filteredProjects
            .where((p) => settings.showCompletedProjects || !p.isCompleted)
            .toList();

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(22, 28, 22, 36),
              itemCount: projects.isEmpty ? 2 : projects.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Мої проєкти',
                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Усі творчі ідеї в одному місці',
                        style: TextStyle(color: AppTheme.muted),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.add),
                          label: const Text('Новий проєкт'),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProjectFormScreen(
                                  projectsProvider: provider,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _searchController,
                        onChanged: provider.setSearch,
                        decoration: InputDecoration(
                          hintText: 'Пошук проєктів...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              provider.setSearch('');
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _filter(
                        label: 'Статус',
                        value: provider.status,
                        items: const [
                          'Усі',
                          'Заплановано',
                          'У процесі',
                          'Завершено',
                        ],
                        onChanged: provider.setStatus,
                      ),
                      const SizedBox(height: 12),
                      _filter(
                        label: 'Категорія',
                        value: provider.category,
                        items: provider.categories,
                        onChanged: provider.setCategory,
                      ),
                      const SizedBox(height: 12),
                      _filter(
                        label: 'Сортування',
                        value: provider.sort,
                        items: const [
                          'За строком',
                          'За назвою',
                          'За прогресом',
                        ],
                        onChanged: provider.setSort,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text('Знайдено: ${projects.length}'),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              _searchController.clear();
                              provider.resetFilters();
                            },
                            child: const Text('Скинути'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                  );
                }

                if (projects.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(30),
                    child: Column(
                      children: [
                        Icon(
                          Icons.folder_off_outlined,
                          size: 60,
                          color: AppTheme.muted,
                        ),
                        SizedBox(height: 14),
                        Text('Проєктів не знайдено'),
                      ],
                    ),
                  );
                }

                final project = projects[index - 1];

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: settings.compactMode
                      ? Card(
                          child: ListTile(
                            dense: true,
                            leading: const Icon(Icons.palette_outlined),
                            title: Text(project.title),
                            subtitle: Text(project.status),
                            trailing: Text(
                              '${(project.progress * 100).round()}%',
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ProjectDetailsScreen(
                                    projectId: project.id,
                                    projectsProvider: provider,
                                  ),
                                ),
                              );
                            },
                          ),
                        )
                      : ProjectCard(
                          title: project.title,
                          subtitle:
                              '${project.category} · ${project.status}'
                              '\n${project.completedStages} із '
                              '${project.stages.length} етапів',
                          progress: project.progress,
                          icon: Icons.palette_outlined,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProjectDetailsScreen(
                                  projectId: project.id,
                                  projectsProvider: provider,
                                ),
                              ),
                            );
                          },
                        ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
