import 'package:micro_tasker/core/database/local_database.dart';
import 'package:micro_tasker/core/error/result.dart';
import 'package:micro_tasker/core/error/result_guard.dart';
import 'package:micro_tasker/features/tasks/data/models/task_model.dart';

abstract interface class TaskRepository {
  Future<Result<TaskModel>> createTask({
    required String projectId,
    required String name,
    DateTime? deadline,
  });
  Future<Result<List<TaskModel>>> fetchTasks();
  Future<Result<TaskModel>> updateTask(TaskModel task);

  /// Completes an open task, or reopens a completed one.
  Future<Result<void>> toggleTask(TaskModel task);
  Future<Result<void>> deleteTask(TaskModel task);

  /// Saves the order of one project's tasks, given as task ids, top first.
  Future<Result<void>> reorderTasks(List<String> orderedIds);
}

class TaskRepositoryImpl implements TaskRepository {
  const new(this._localDatabase);
  final LocalDatabase _localDatabase;

  @override
  Future<Result<TaskModel>> createTask({
    required String projectId,
    required String name,
    DateTime? deadline,
  }) async {
    return resultGuard(() async {
      final row = await _localDatabase.tasksDao.insertTask(
        projectId: projectId,
        name: name,
        deadline: deadline,
      );
      return TaskModel.fromLocal(row);
    });
  }

  @override
  Future<Result<List<TaskModel>>> fetchTasks() async {
    return resultGuard(() async {
      final rows = await _localDatabase.tasksDao.getAllTasks();
      return rows.map(TaskModel.fromLocal).toList();
    });
  }

  @override
  Future<Result<TaskModel>> updateTask(TaskModel task) async {
    return resultGuard(() async {
      final success = await _localDatabase.tasksDao.updateTask(
        id: task.id,
        projectId: task.projectId,
        name: task.name,
        deadline: task.deadline,
      );
      if (!success) {
        throw StateError('Failed to update task');
      }
      return task;
    });
  }

  @override
  Future<Result<void>> toggleTask(TaskModel task) async {
    return resultGuard(() async {
      final success = await _localDatabase.tasksDao.setCompleted(
        task.id,
        !task.isCompleted,
      );
      if (!success) {
        throw StateError('Failed to update task');
      }
    });
  }

  @override
  Future<Result<void>> deleteTask(TaskModel task) async {
    return resultGuard(() async {
      await _localDatabase.tasksDao.deleteTask(task.id);
    });
  }

  @override
  Future<Result<void>> reorderTasks(List<String> orderedIds) async {
    return resultGuard(() async {
      await _localDatabase.tasksDao.savePositions(orderedIds);
    });
  }
}
