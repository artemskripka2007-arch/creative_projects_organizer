import 'package:flutter/material.dart';

import '../models/project_stage.dart';
import '../providers/projects_provider.dart';

class StageFormScreen extends StatefulWidget {
  final ProjectsProvider projectsProvider;
  final String projectId;
  final ProjectStage? stage;

  const StageFormScreen({
    super.key,
    required this.projectsProvider,
    required this.projectId,
    this.stage,
  });

  @override
  State<StageFormScreen> createState() => _StageFormScreenState();
}

class _StageFormScreenState extends State<StageFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _title;
  late final TextEditingController _notes;
  late DateTime _dueDate;
  late bool _completed;

  @override
  void initState() {
    super.initState();

    _title = TextEditingController(text: widget.stage?.title ?? '');
    _notes = TextEditingController(text: widget.stage?.notes ?? '');
    _dueDate =
        widget.stage?.dueDate ??
        widget.projectsProvider.findById(widget.projectId)!.deadline;

    _completed = widget.stage?.isCompleted ?? false;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 10),
    );

    if (date != null && mounted) {
      setState(() => _dueDate = date);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final provider = widget.projectsProvider;

    final stage = ProjectStage(
      id: widget.stage?.id ?? provider.newId(),
      title: _title.text.trim(),
      notes: _notes.text.trim(),
      dueDate: _dueDate,
      isCompleted: _completed,
    );

    if (widget.stage == null) {
      provider.addStage(widget.projectId, stage);
    } else {
      provider.updateStage(widget.projectId, stage);
    }

    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.stage == null ? 'Новий етап' : 'Редагувати етап'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Icon(Icons.checklist, size: 60),
              const SizedBox(height: 24),
              TextFormField(
                controller: _title,
                maxLength: 120,
                decoration: const InputDecoration(labelText: 'Назва етапу'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Введіть назву етапу'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notes,
                maxLines: 4,
                maxLength: 1000,
                decoration: const InputDecoration(labelText: 'Нотатки'),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.calendar_month),
                  title: const Text('Строк виконання'),
                  subtitle: Text(
                    '${_dueDate.day}.${_dueDate.month}.${_dueDate.year}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _pickDate,
                ),
              ),
              SwitchListTile(
                title: const Text('Етап виконано'),
                value: _completed,
                onChanged: (value) => setState(() => _completed = value),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Зберегти етап'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
