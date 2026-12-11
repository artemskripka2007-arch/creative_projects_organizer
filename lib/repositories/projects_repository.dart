import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/project.dart';
import '../models/project_stage.dart';
import '../models/project_material.dart';

class ProjectsRepository {
  final String userId;

  ProjectsRepository(this.userId);

  CollectionReference<Map<String, dynamic>> get _collection => FirebaseFirestore
      .instance
      .collection('users')
      .doc(userId)
      .collection('projects');

  Stream<List<Project>> watchProjects() {
    return _collection.snapshots().map(
      (snapshot) =>
          snapshot.docs.map((doc) => fromMap(doc.id, doc.data())).toList(),
    );
  }

  Future<void> saveProject(Project project) {
    return _collection.doc(project.id).set(toMap(project));
  }

  Future<void> deleteProject(String id) {
    return _collection.doc(id).delete();
  }

  static Map<String, dynamic> toMap(Project project) {
    return {
      'title': project.title,
      'imageUrl': project.imageUrl,
      'description': project.description,
      'category': project.category,
      'deadline': Timestamp.fromDate(project.deadline),
      'stages': project.stages
          .map(
            (stage) => {
              'id': stage.id,
              'title': stage.title,
              'notes': stage.notes,
              'dueDate': Timestamp.fromDate(stage.dueDate),
              'isCompleted': stage.isCompleted,
            },
          )
          .toList(),
      'materials': project.materials
          .map(
            (material) => {
              'id': material.id,
              'name': material.name,
              'quantity': material.quantity,
              'unit': material.unit,
              'isPrepared': material.isPrepared,
            },
          )
          .toList(),
    };
  }

  static Project fromMap(String id, Map<String, dynamic> data) {
    return Project(
      id: id,
      imageUrl: data['imageUrl'] as String?,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      category: data['category'] as String? ?? '',
      deadline: (data['deadline'] as Timestamp).toDate(),
      stages: (data['stages'] as List? ?? []).map((item) {
        final stage = Map<String, dynamic>.from(item as Map);

        return ProjectStage(
          id: stage['id'] as String,
          title: stage['title'] as String,
          notes: stage['notes'] as String? ?? '',
          dueDate: (stage['dueDate'] as Timestamp).toDate(),
          isCompleted: stage['isCompleted'] as bool? ?? false,
        );
      }).toList(),
      materials: (data['materials'] as List? ?? []).map((item) {
        final material = Map<String, dynamic>.from(item as Map);

        return ProjectMaterial(
          id: material['id'] as String,
          name: material['name'] as String,
          quantity: (material['quantity'] as num).toDouble(),
          unit: material['unit'] as String,
          isPrepared: material['isPrepared'] as bool? ?? false,
        );
      }).toList(),
    );
  }
}
