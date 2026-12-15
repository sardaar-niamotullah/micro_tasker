// lib/features/projects/data/repositories/project_repository.dart
import 'package:micro_tasker/core/database/local_database.dart';
import 'package:micro_tasker/core/error/result.dart';
import 'package:micro_tasker/core/error/result_guard.dart';
import 'package:micro_tasker/features/projects/data/models/project_model.dart';

abstract interface class ProjectRepository {
  /// Success with null: today already has the maximum number of projects
  /// and nothing was saved.
  Future<Result<ProjectModel?>> createProject({
    required String name,
    required int colorId,
  });
  Future<Result<List<ProjectModel>>> fetchProjects();
  Future<Result<ProjectModel>> updateProject(ProjectModel project);
  Future<Result<void>> deleteProject(ProjectModel project);

  /// Saves the list order given as project ids, top first.
  Future<Result<void>> reorderProjects(List<String> orderedIds);
}

class ProjectRepositoryImpl implements ProjectRepository {
  const new(this._localDatabase);
  final LocalDatabase _localDatabase;

  @override
  Future<Result<ProjectModel?>> createProject({
    required String name,
    required int colorId,
  }) async {
    return resultGuard(() async {
      final row = await _localDatabase.projectsDao.insertProject(
        name: name,
        colorId: colorId,
      );
      return row == null ? null : ProjectModel.fromLocal(row);
    });
  }

  @override
  Future<Result<List<ProjectModel>>> fetchProjects() async {
    return resultGuard(() async {
      final rows = await _localDatabase.projectsDao.getAllProjects();
      return rows.map(ProjectModel.fromLocal).toList();
    });
  }

  @override
  Future<Result<ProjectModel>> updateProject(ProjectModel project) async {
    return resultGuard(() async {
      final success = await _localDatabase.projectsDao.updateProject(
        id: project.id,
        name: project.name,
        colorId: project.colorId,
      );
      if (!success) {
        throw StateError('Failed to update project');
      }
      return project;
    });
  }

  @override
  Future<Result<void>> deleteProject(ProjectModel project) async {
    return resultGuard(() async {
      await _localDatabase.projectsDao.deleteProject(project.id);
    });
  }

  @override
  Future<Result<void>> reorderProjects(List<String> orderedIds) async {
    return resultGuard(() async {
      await _localDatabase.projectsDao.savePositions(orderedIds);
    });
  }
}
