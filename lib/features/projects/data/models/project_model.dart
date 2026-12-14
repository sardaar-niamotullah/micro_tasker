import 'package:equatable/equatable.dart';
import 'package:micro_tasker/core/database/local_database.dart';

class ProjectModel extends Equatable {
  const new({
    required this.id,
    required this.name,
    required this.colorId,
    required this.createdAt,
  });

  final String id;
  final String name;
  final int colorId;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, name, colorId, createdAt];

  ProjectModel copyWith({String? name, int? colorId}) {
    return ProjectModel(
      id: id,
      name: name ?? this.name,
      colorId: colorId ?? this.colorId,
      createdAt: createdAt,
    );
  }

  factory ProjectModel.fromLocal(LocalProject row) => ProjectModel(
    id: row.id,
    name: row.name,
    colorId: row.colorId,
    createdAt: row.createdAt,
  );
}
