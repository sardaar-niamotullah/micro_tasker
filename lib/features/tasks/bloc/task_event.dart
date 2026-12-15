part of 'task_bloc.dart';

sealed class TaskEvent {
  const new();
}

final class CreateTasksRequested extends TaskEvent {
  const new({required this.projectId, required this.name, this.deadline});

  final String projectId;
  final String name;
  final DateTime? deadline;
}

final class FetchTasksRequested extends TaskEvent {}

final class UpdateTasksRequested extends TaskEvent {
  const new(this.task);

  final TaskModel task;
}

/// Completes an open task, or reopens a completed one.
final class ToggleTaskRequested extends TaskEvent {
  const new(this.task);

  final TaskModel task;
}

final class DeleteTasksRequested extends TaskEvent {
  const new(this.task);

  final TaskModel task;
}

/// Moves a task inside the list of its project. The indexes are positions in
/// that project's list, as given by ReorderableList.onReorder.
final class ReorderTasksRequested extends TaskEvent {
  const new({
    required this.projectId,
    required this.oldIndex,
    required this.newIndex,
  });

  final String projectId;
  final int oldIndex;
  final int newIndex;
}

/// Tasks changed outside the task screens (a project was deleted).
final class TasksRefreshed extends TaskEvent {}
