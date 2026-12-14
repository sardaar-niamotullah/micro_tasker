part of 'task_bloc.dart';

sealed class TaskState {
  const new();
}

final class TaskInitial extends TaskState {}

final class TaskLoading extends TaskState {
  const new({this.tasks, this.isInitialLoad = true});
  final List<TaskModel>? tasks;
  final bool isInitialLoad;
}

final class TaskFailure extends TaskState {
  const new(this.errorMessage);
  final String errorMessage;
}

final class TaskLoaded extends TaskState {
  final List<TaskModel> tasks;
  final bool isCreated, isUpdated, isDeleted;

  const new(
    this.tasks, {
    this.isCreated = false,
    this.isUpdated = false,
    this.isDeleted = false,
  });
  const TaskLoaded.plain(List<TaskModel> tasks) : this(tasks);
}
