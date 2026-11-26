class ProjectStage {
  final String id;
  final String title;
  final String notes;
  final DateTime dueDate;
  final bool isCompleted;

  const ProjectStage({
    required this.id,
    required this.title,
    this.notes = '',
    required this.dueDate,
    this.isCompleted = false,
  });

  ProjectStage copyWith({
    String? title,
    String? notes,
    DateTime? dueDate,
    bool? isCompleted,
  }) {
    return ProjectStage(
      id: id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
