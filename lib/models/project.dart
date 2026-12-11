import 'project_stage.dart';
import 'project_material.dart';

class Project {
  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final String category;
  final DateTime deadline;
  final List<ProjectStage> stages;
  final List<ProjectMaterial> materials;

  Project({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.category,
    required this.deadline,
    List<ProjectStage> stages = const [],
    List<ProjectMaterial> materials = const [],
  }) : stages = List.unmodifiable(stages),
       materials = List.unmodifiable(materials);

  int get completedStages => stages.where((stage) => stage.isCompleted).length;

  double get progress => stages.isEmpty ? 0.0 : completedStages / stages.length;

  bool get isCompleted => stages.isNotEmpty && completedStages == stages.length;

  String get status {
    if (isCompleted) return 'Завершено';
    if (completedStages == 0) return 'Заплановано';
    return 'У процесі';
  }

  Project copyWith({
    String? title,
    String? description,
    String? imageUrl,
    String? category,
    DateTime? deadline,
    List<ProjectStage>? stages,
    List<ProjectMaterial>? materials,
  }) {
    return Project(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      deadline: deadline ?? this.deadline,
      stages: stages ?? this.stages,
      materials: materials ?? this.materials,
    );
  }
}
