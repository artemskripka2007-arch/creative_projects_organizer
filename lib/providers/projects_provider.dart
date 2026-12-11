import 'dart:async';

import '../repositories/projects_repository.dart';

import 'package:flutter/foundation.dart';

import '../models/project.dart';
import '../models/project_stage.dart';
import '../models/project_material.dart';

class ProjectsProvider extends ChangeNotifier {
  final List<Project> _projects = [];

  String _search = '';
  String _status = 'Усі';
  String _category = 'Усі';
  String _sort = 'За строком';

  int _counter = 0;

  String newId() => '${DateTime.now().microsecondsSinceEpoch}_${_counter++}';

  final ProjectsRepository? repository;
  StreamSubscription<List<Project>>? _subscription;
  bool _disposed = false;
  bool isLoading = false;
  String? syncError;

  ProjectsProvider({this.repository}) {
    if (repository == null) {
      loadDemoData();
    } else {
      isLoading = true;

      _subscription = repository!.watchProjects().listen(
        (items) {
          if (_disposed) return;

          _projects
            ..clear()
            ..addAll(items);

          if (!categories.contains(_category)) {
            _category = 'Усі';
          }

          isLoading = false;
          syncError = null;
          notifyListeners();
        },
        onError: (Object error) {
          if (_disposed) return;
          isLoading = false;
          syncError = error.toString();
          notifyListeners();
        },
      );
    }
  }

  Future<void> _saveToCloud(Project project) async {
    try {
      await repository?.saveProject(project);
    } catch (error) {
      if (_disposed) return;
      syncError = error.toString();
      notifyListeners();
    }
  }

  Future<void> _deleteFromCloud(String id) async {
    try {
      await repository?.deleteProject(id);
    } catch (error) {
      if (_disposed) return;
      syncError = error.toString();
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }

  List<Project> get projects => List.unmodifiable(_projects);

  String get search => _search;
  String get status => _status;
  String get category => _category;
  String get sort => _sort;

  int get totalProjects => _projects.length;

  int get totalStages => _projects.fold(0, (sum, p) => sum + p.stages.length);

  int get completedStages =>
      _projects.fold(0, (sum, p) => sum + p.completedStages);

  int get completedProjects => _projects.where((p) => p.isCompleted).length;

  int get upcomingProjects {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final week = today.add(const Duration(days: 7));

    return _projects
        .where(
          (p) =>
              !p.isCompleted &&
              !p.deadline.isBefore(today) &&
              p.deadline.isBefore(week),
        )
        .length;
  }

  List<String> get categories => [
    'Усі',
    ..._projects.map((p) => p.category).toSet(),
  ];

  Project? findById(String id) {
    for (final project in _projects) {
      if (project.id == id) return project;
    }
    return null;
  }

  List<Project> get filteredProjects {
    final query = _search.toLowerCase().trim();

    final result = _projects.where((p) {
      final matchesSearch =
          p.title.toLowerCase().contains(query) ||
          p.description.toLowerCase().contains(query);

      final matchesStatus = _status == 'Усі' || p.status == _status;

      final matchesCategory = _category == 'Усі' || p.category == _category;

      return matchesSearch && matchesStatus && matchesCategory;
    }).toList();

    switch (_sort) {
      case 'За назвою':
        result.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'За прогресом':
        result.sort((a, b) => b.progress.compareTo(a.progress));
        break;
      default:
        result.sort((a, b) => a.deadline.compareTo(b.deadline));
    }

    return result;
  }

  void setSearch(String value) {
    _search = value;
    notifyListeners();
  }

  void setStatus(String value) {
    _status = value;
    notifyListeners();
  }

  void setCategory(String value) {
    _category = value;
    notifyListeners();
  }

  void setSort(String value) {
    _sort = value;
    notifyListeners();
  }

  void resetFilters() {
    _search = '';
    _status = 'Усі';
    _category = 'Усі';
    _sort = 'За строком';
    notifyListeners();
  }

  void addProject(Project project) {
    _projects.add(project);
    unawaited(_saveToCloud(project));
    notifyListeners();
  }

  void updateProject(Project project) {
    final index = _projects.indexWhere((p) => p.id == project.id);

    if (index == -1) return;

    _projects[index] = project;
    unawaited(_saveToCloud(project));

    if (!categories.contains(_category)) {
      _category = 'Усі';
    }

    notifyListeners();
  }

  void deleteProject(String id) {
    _projects.removeWhere((p) => p.id == id);
    unawaited(_deleteFromCloud(id));

    if (!categories.contains(_category)) {
      _category = 'Усі';
    }

    notifyListeners();
  }

  void addStage(String projectId, ProjectStage stage) {
    final project = findById(projectId);
    if (project == null) return;

    updateProject(project.copyWith(stages: [...project.stages, stage]));
  }

  void updateStage(String projectId, ProjectStage stage) {
    final project = findById(projectId);
    if (project == null) return;

    updateProject(
      project.copyWith(
        stages: project.stages
            .map((s) => s.id == stage.id ? stage : s)
            .toList(),
      ),
    );
  }

  void deleteStage(String projectId, String stageId) {
    final project = findById(projectId);
    if (project == null) return;

    updateProject(
      project.copyWith(
        stages: project.stages.where((s) => s.id != stageId).toList(),
      ),
    );
  }

  void toggleStage(String projectId, String stageId) {
    final project = findById(projectId);
    if (project == null) return;

    for (final stage in project.stages) {
      if (stage.id == stageId) {
        updateStage(projectId, stage.copyWith(isCompleted: !stage.isCompleted));
        return;
      }
    }
  }

  void addMaterial(String projectId, ProjectMaterial material) {
    final project = findById(projectId);
    if (project == null) return;

    updateProject(
      project.copyWith(materials: [...project.materials, material]),
    );
  }

  void updateMaterial(String projectId, ProjectMaterial material) {
    final project = findById(projectId);
    if (project == null) return;

    updateProject(
      project.copyWith(
        materials: project.materials
            .map((m) => m.id == material.id ? material : m)
            .toList(),
      ),
    );
  }

  void deleteMaterial(String projectId, String materialId) {
    final project = findById(projectId);
    if (project == null) return;

    updateProject(
      project.copyWith(
        materials: project.materials.where((m) => m.id != materialId).toList(),
      ),
    );
  }

  void toggleMaterial(String projectId, String materialId) {
    final project = findById(projectId);
    if (project == null) return;

    for (final material in project.materials) {
      if (material.id == materialId) {
        updateMaterial(
          projectId,
          material.copyWith(isPrepared: !material.isPrepared),
        );
        return;
      }
    }
  }

  void loadDemoData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    DateTime date(int days) => today.add(Duration(days: days));

    _projects
      ..clear()
      ..addAll([
        Project(
          id: 'p1',
          title: 'Акварельний постер',
          description: 'Створення авторського постера аквареллю.',
          category: 'Ілюстрація',
          deadline: date(5),
          stages: [
            ProjectStage(
              id: 's1',
              title: 'Створити ескіз',
              dueDate: date(0),
              isCompleted: true,
            ),
            ProjectStage(
              id: 's2',
              title: 'Підготувати матеріали',
              dueDate: date(1),
              isCompleted: true,
            ),
            ProjectStage(
              id: 's3',
              title: 'Нанести основні кольори',
              dueDate: date(3),
            ),
            ProjectStage(id: 's4', title: 'Додати деталі', dueDate: date(5)),
          ],
          materials: const [
            ProjectMaterial(
              id: 'm1',
              name: 'Акварельний папір',
              quantity: 5,
              unit: 'арк.',
              isPrepared: true,
            ),
            ProjectMaterial(
              id: 'm2',
              name: 'Акварельні фарби',
              quantity: 1,
              unit: 'набір',
            ),
            ProjectMaterial(id: 'm3', name: 'Пензлі', quantity: 3, unit: 'шт.'),
          ],
        ),
        Project(
          id: 'p2',
          title: 'Керамічна чашка',
          description: 'Виготовлення та розпис чашки.',
          category: 'Кераміка',
          deadline: date(6),
          stages: [
            ProjectStage(
              id: 's5',
              title: 'Підготувати глину',
              dueDate: date(1),
              isCompleted: true,
            ),
            ProjectStage(id: 's6', title: 'Сформувати чашку', dueDate: date(3)),
            ProjectStage(id: 's7', title: 'Розписати чашку', dueDate: date(6)),
          ],
          materials: const [
            ProjectMaterial(id: 'm4', name: 'Глина', quantity: 500, unit: 'г'),
          ],
        ),
        Project(
          id: 'p3',
          title: 'Фотоальбом',
          description: 'Оформлення добірки фотографій.',
          category: 'Фотографія',
          deadline: date(10),
          stages: [
            ProjectStage(
              id: 's8',
              title: 'Вибрати фотографії',
              dueDate: date(2),
              isCompleted: true,
            ),
            ProjectStage(
              id: 's9',
              title: 'Оформити альбом',
              dueDate: date(4),
              isCompleted: true,
            ),
          ],
        ),
      ]);

    resetFilters();
  }
}
