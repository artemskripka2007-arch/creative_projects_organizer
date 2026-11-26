class ProjectMaterial {
  final String id;
  final String name;
  final double quantity;
  final String unit;
  final bool isPrepared;

  const ProjectMaterial({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    this.isPrepared = false,
  });

  ProjectMaterial copyWith({
    String? name,
    double? quantity,
    String? unit,
    bool? isPrepared,
  }) {
    return ProjectMaterial(
      id: id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      isPrepared: isPrepared ?? this.isPrepared,
    );
  }
}
