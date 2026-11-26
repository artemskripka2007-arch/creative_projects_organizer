import 'package:flutter/material.dart';

import '../models/project.dart';
import '../providers/projects_provider.dart';
import '../core/theme/app_theme.dart';

class ProjectFormScreen extends StatefulWidget {
  final ProjectsProvider projectsProvider;
  final Project? project;

  const ProjectFormScreen({
    super.key,
    required this.projectsProvider,
    this.project,
  });

  @override
  State<ProjectFormScreen> createState() => _ProjectFormScreenState();
}

class _ProjectFormScreenState extends State<ProjectFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _category;
  late DateTime _deadline;

  bool get isEditing => widget.project != null;

  @override
  void initState() {
    super.initState();

    final project = widget.project;

    _title = TextEditingController(text: project?.title ?? '');

    _description = TextEditingController(text: project?.description ?? '');

    _category = TextEditingController(text: project?.category ?? '');

    _deadline =
        project?.deadline ?? DateTime.now().add(const Duration(days: 7));
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year - 10);
    final lastDate = DateTime(now.year + 10);

    final selected = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (selected != null && mounted) {
      setState(() => _deadline = selected);
    }
  }

  String get formattedDate =>
      '${_deadline.day.toString().padLeft(2, '0')}.'
      '${_deadline.month.toString().padLeft(2, '0')}.'
      '${_deadline.year}';

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final provider = widget.projectsProvider;

    if (isEditing) {
      final current = provider.findById(widget.project!.id);

      if (current == null) {
        Navigator.pop(context);
        return;
      }

      provider.updateProject(
        current.copyWith(
          title: _title.text.trim(),
          description: _description.text.trim(),
          category: _category.text.trim(),
          deadline: _deadline,
        ),
      );
    } else {
      provider.addProject(
        Project(
          id: provider.newId(),
          title: _title.text.trim(),
          description: _description.text.trim(),
          category: _category.text.trim(),
          deadline: _deadline,
        ),
      );
    }

    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _category.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Редагувати проєкт' : 'Новий проєкт'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const Icon(
                    Icons.palette_outlined,
                    size: 65,
                    color: AppTheme.forest,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    isEditing
                        ? 'Онови свою творчу ідею'
                        : 'Створи щось особливе',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.ink,
                    ),
                  ),
                  const SizedBox(height: 26),
                  TextFormField(
                    controller: _title,
                    maxLength: 120,
                    decoration: const InputDecoration(
                      labelText: 'Назва проєкту',
                      prefixIcon: Icon(Icons.edit_outlined),
                      hintText: 'Наприклад, акварельний постер',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Введіть назву проєкту';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _description,
                    maxLines: 4,
                    maxLength: 2000,
                    decoration: const InputDecoration(
                      labelText: 'Опис проєкту',
                      hintText: 'Розкажіть про свою ідею',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _category,
                    maxLength: 60,
                    decoration: const InputDecoration(
                      labelText: 'Категорія',
                      prefixIcon: Icon(Icons.category_outlined),
                      hintText: 'Ілюстрація, дизайн, фотографія...',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Введіть категорію';
                      }
                      if (value.trim() == 'Усі') {
                        return 'Виберіть іншу назву категорії';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.calendar_month_outlined,
                        color: AppTheme.forest,
                      ),
                      title: const Text('Кінцевий термін'),
                      subtitle: Text(formattedDate),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _selectDate,
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _save,
                      icon: Icon(isEditing ? Icons.save : Icons.add),
                      label: Text(
                        isEditing ? 'Зберегти зміни' : 'Створити проєкт',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Скасувати'),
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
