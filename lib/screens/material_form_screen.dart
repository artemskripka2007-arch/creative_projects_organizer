import 'package:flutter/material.dart';

import '../models/project_material.dart';
import '../providers/projects_provider.dart';

class MaterialFormScreen extends StatefulWidget {
  final ProjectsProvider projectsProvider;
  final String projectId;
  final ProjectMaterial? material;

  const MaterialFormScreen({
    super.key,
    required this.projectsProvider,
    required this.projectId,
    this.material,
  });

  @override
  State<MaterialFormScreen> createState() => _MaterialFormScreenState();
}

class _MaterialFormScreenState extends State<MaterialFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _quantity;
  late final TextEditingController _unit;
  late bool _prepared;

  @override
  void initState() {
    super.initState();

    _name = TextEditingController(text: widget.material?.name ?? '');
    _quantity = TextEditingController(
      text: widget.material?.quantity.toString() ?? '1',
    );
    _unit = TextEditingController(text: widget.material?.unit ?? 'шт.');
    _prepared = widget.material?.isPrepared ?? false;
  }

  double? _parseQuantity(String value) =>
      double.tryParse(value.trim().replaceAll(',', '.'));

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final provider = widget.projectsProvider;

    final material = ProjectMaterial(
      id: widget.material?.id ?? provider.newId(),
      name: _name.text.trim(),
      quantity: _parseQuantity(_quantity.text)!,
      unit: _unit.text.trim(),
      isPrepared: _prepared,
    );

    if (widget.material == null) {
      provider.addMaterial(widget.projectId, material);
    } else {
      provider.updateMaterial(widget.projectId, material);
    }

    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    _unit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.material == null ? 'Новий матеріал' : 'Редагувати матеріал',
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Icon(Icons.inventory_2_outlined, size: 60),
              const SizedBox(height: 24),
              TextFormField(
                controller: _name,
                maxLength: 120,
                decoration: const InputDecoration(labelText: 'Назва матеріалу'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Введіть назву матеріалу'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _quantity,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Кількість'),
                validator: (value) {
                  final number = _parseQuantity(value ?? '');
                  if (number == null || !number.isFinite || number <= 0) {
                    return 'Введіть додатне число';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _unit,
                maxLength: 30,
                decoration: const InputDecoration(
                  labelText: 'Одиниця вимірювання',
                  hintText: 'шт., г, мл, набір',
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Вкажіть одиницю вимірювання'
                    : null,
              ),
              SwitchListTile(
                title: const Text('Матеріал підготовлено'),
                value: _prepared,
                onChanged: (value) => setState(() => _prepared = value),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Зберегти матеріал'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
