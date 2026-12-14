part of 'task_bloc.dart';

sealed class TaskEvent {
  const TaskEvent();
}

final class CreateTasksRequested extends TaskEvent {
  const CreateTasksRequested({
    required this.projectId,
    required this.name,
    this.deadline,
  });

  final String projectId;
  final String name;
  final DateTime? deadline;
}

final class FetchTasksRequested extends TaskEvent {
  const FetchTasksRequested();
}

final class UpdateTasksRequested extends TaskEvent {
  const UpdateTasksRequested(this.task);

  final TaskModel task;
}

/// Completes an open task, or reopens a completed one.
final class ToggleTaskRequested extends TaskEvent {
  const ToggleTaskRequested(this.task);

  final TaskModel task;
}

final class DeleteTasksRequested extends TaskEvent {
  const DeleteTasksRequested(this.task);

  final TaskModel task;
}

/// Tasks changed outside the task screens (a project was deleted).
final class TasksRefreshed extends TaskEvent {
  const TasksRefreshed();
}
