import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../repositories/storage_repository.dart';
import '../providers/settings_provider.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../providers/projects_provider.dart';
import 'project_form_screen.dart';
import 'stage_form_screen.dart';
import 'material_form_screen.dart';

class ProjectDetailsScreen extends StatelessWidget {
  final String projectId;
  final ProjectsProvider projectsProvider;

  const ProjectDetailsScreen({
    super.key,
    required this.projectId,
    required this.projectsProvider,
  });

  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}.'
      '${date.month.toString().padLeft(2, '0')}.'
      '${date.year}';

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  Future<bool> _confirm(BuildContext context, String message) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Підтвердження видалення'),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Скасувати'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  'Видалити',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _uploadImage(
    BuildContext context,
    ProjectsProvider provider,
  ) async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1600,
      );

      if (image == null || !context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Завантаження зображення...')),
      );

      final url = await StorageRepository().uploadImage(image);

      if (!context.mounted) return;

      final project = provider.findById(projectId);
      if (project == null) return;

      provider.updateProject(project.copyWith(imageUrl: url));

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Зображення завантажено')));
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Помилка: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: projectsProvider,
      child: Consumer<ProjectsProvider>(
        builder: (context, provider, child) {
          final settings = context.watch<SettingsProvider>();
          final project = provider.findById(projectId);

          if (project == null) {
            return Scaffold(
              appBar: AppBar(),
              body: const Center(child: Text('Проєкт не знайдено')),
            );
          }

          return Scaffold(
            appBar: AppBar(
              title: const Text('Деталі проєкту'),
              actions: [
                IconButton(
                  tooltip: 'Редагувати',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _open(
                    context,
                    ProjectFormScreen(
                      projectsProvider: provider,
                      project: project,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Видалити',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final confirmed = await _confirm(
                      context,
                      'Видалити проєкт разом з усіма '
                      'етапами та матеріалами?',
                    );

                    if (confirmed && context.mounted) {
                      provider.deleteProject(projectId);
                      Navigator.pop(context);
                    }
                  },
                ),
              ],
            ),
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(22),
                children: [
                  if (project.imageUrl != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: CachedNetworkImage(
                        imageUrl: project.imageUrl!,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (_, _) =>
                            const Center(child: CircularProgressIndicator()),
                        errorWidget: (_, _, _) =>
                            const Icon(Icons.broken_image),
                      ),
                    ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _uploadImage(context, provider),
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(
                      project.imageUrl == null
                          ? 'Додати зображення'
                          : 'Змінити зображення',
                    ),
                  ),
                  const SizedBox(height: 16),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.palette_outlined,
                            color: AppTheme.forest,
                            size: 42,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            project.title,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(project.category),
                          const SizedBox(height: 12),
                          Text(project.description),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              const Icon(
                                Icons.calendar_month_outlined,
                                color: AppTheme.forest,
                              ),
                              const SizedBox(width: 8),
                              Text('До ${_date(project.deadline)}'),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Chip(label: Text(project.status)),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Прогрес виконання'),
                              Text(
                                '${(project.progress * 100).round()}%',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.forest,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: project.progress,
                            minHeight: 9,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '${project.completedStages} '
                            'із ${project.stages.length} '
                            'етапів виконано',
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Етапи роботи',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Додати етап',
                        icon: const Icon(
                          Icons.add_circle_outline,
                          color: AppTheme.forest,
                        ),
                        onPressed: () => _open(
                          context,
                          StageFormScreen(
                            projectsProvider: provider,
                            projectId: projectId,
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (project.stages.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Поки що немає етапів'),
                    ),

                  ...project.stages
                      .where(
                        (stage) =>
                            settings.showCompletedStages || !stage.isCompleted,
                      )
                      .map(
                        (stage) => Card(
                          child: ListTile(
                            leading: Checkbox(
                              value: stage.isCompleted,
                              onChanged: (_) =>
                                  provider.toggleStage(projectId, stage.id),
                            ),
                            title: Text(
                              stage.title,
                              style: TextStyle(
                                decoration: stage.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            subtitle: Text(
                              '${_date(stage.dueDate)}'
                              '${stage.notes.isEmpty ? '' : '\n${stage.notes}'}',
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) async {
                                if (value == 'edit') {
                                  _open(
                                    context,
                                    StageFormScreen(
                                      projectsProvider: provider,
                                      projectId: projectId,
                                      stage: stage,
                                    ),
                                  );
                                } else {
                                  final confirmed = await _confirm(
                                    context,
                                    'Видалити цей етап?',
                                  );
                                  if (confirmed && context.mounted) {
                                    provider.deleteStage(projectId, stage.id);
                                  }
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Редагувати'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Видалити'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Матеріали',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Додати матеріал',
                        icon: const Icon(
                          Icons.add_circle_outline,
                          color: AppTheme.forest,
                        ),
                        onPressed: () => _open(
                          context,
                          MaterialFormScreen(
                            projectsProvider: provider,
                            projectId: projectId,
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (project.materials.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Поки що немає матеріалів'),
                    ),

                  ...project.materials.map(
                    (material) => Card(
                      child: ListTile(
                        leading: Checkbox(
                          value: material.isPrepared,
                          onChanged: (_) =>
                              provider.toggleMaterial(projectId, material.id),
                        ),
                        title: Text(material.name),
                        subtitle: Text('${material.quantity} ${material.unit}'),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) async {
                            if (value == 'edit') {
                              _open(
                                context,
                                MaterialFormScreen(
                                  projectsProvider: provider,
                                  projectId: projectId,
                                  material: material,
                                ),
                              );
                            } else {
                              final confirmed = await _confirm(
                                context,
                                'Видалити цей матеріал?',
                              );
                              if (confirmed && context.mounted) {
                                provider.deleteMaterial(projectId, material.id);
                              }
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text('Редагувати'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Видалити'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
