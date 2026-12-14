import 'package:equatable/equatable.dart';
import 'package:micro_tasker/core/database/local_database.dart';

class TaskModel extends Equatable {
  const new({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.projectId,
    this.completedAt,
    this.deadline,
  });

  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime? completedAt;
  final DateTime? deadline;
  final String projectId;

  bool get isCompleted => completedAt != null;

  @override
  List<Object?> get props => [
    id,
    name,
    createdAt,
    completedAt,
    deadline,
    projectId,
  ];

  /// Only the fields the edit form changes. Completion is toggled separately.
  /// [deadline] is a function so that it can be set back to null:
  /// `copyWith(deadline: () => null)`.
  TaskModel copyWith({
    String? name,
    String? projectId,
    DateTime? Function()? deadline,
  }) {
    return TaskModel(
      id: id,
      name: name ?? this.name,
      createdAt: createdAt,
      completedAt: completedAt,
      deadline: deadline != null ? deadline() : this.deadline,
      projectId: projectId ?? this.projectId,
    );
  }

  factory TaskModel.fromLocal(LocalTask row) => TaskModel(
    id: row.id,
    name: row.name,
    createdAt: row.createdAt,
    completedAt: row.completedAt,
    deadline: row.deadline,
    projectId: row.projectId,
  );
}
