import 'package:equatable/equatable.dart';
import 'package:micro_tasker/core/database/local_database.dart';

class TaskModel extends Equatable {
  const TaskModel({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.deadline,
    required this.projectId,
    this.completedAt,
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

  static const _unset = Object();

  TaskModel copyWith({
    String? name,
    DateTime? deadline,
    Object? deadlineOverride = _unset,
    String? projectId,
  }) {
    return TaskModel(
      id: id,
      name: name ?? this.name,
      createdAt: createdAt,
      completedAt: completedAt,
      deadline: identical(deadlineOverride, _unset)
          ? deadline ?? this.deadline
          : deadlineOverride as DateTime?,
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
