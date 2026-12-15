import 'package:bloc/bloc.dart';
import 'package:micro_tasker/features/tasks/data/models/task_model.dart';
import 'package:micro_tasker/features/tasks/data/repositories/task_repository.dart';

part 'task_event.dart';
part 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  new(this._repository) : super(TaskInitial()) {
    on<CreateTasksRequested>(_onCreateTasksRequested);
    on<FetchTasksRequested>(_onFetchTasksRequested);
    on<UpdateTasksRequested>(_onUpdateTasksRequested);
    on<ToggleTaskRequested>(_onToggleTaskRequested);
    on<DeleteTasksRequested>(_onDeleteTasksRequested);
    on<ReorderTasksRequested>(_onReorderTasksRequested);
    on<TasksRefreshed>(_onTasksRefreshed);
  }

  final TaskRepository _repository;

  // ── Private helpers ─────────────────────────────────────────────────────

  Future<void> _refreshTasks(
    Emitter<TaskState> emit, {
    bool created = false,
    bool updated = false,
    bool deleted = false,
    bool isInitialLoad = false,
  }) async {
    final previousTasks = state is TaskLoaded
        ? (state as TaskLoaded).tasks
        : null;

    emit(TaskLoading(tasks: previousTasks, isInitialLoad: isInitialLoad));

    final result = await _repository.fetchTasks();

    result.fold(
      onSuccess: (tasks) => emit(
        TaskLoaded(
          tasks,
          isCreated: created,
          isUpdated: updated,
          isDeleted: deleted,
        ),
      ),
      onFailure: (error) => emit(TaskFailure(error.message)),
    );
  }

  /// Silent reload: no loading state, so the list does not flicker.
  Future<void> _reloadSilently(Emitter<TaskState> emit) async {
    final result = await _repository.fetchTasks();
    result.fold(
      onSuccess: (tasks) => emit(TaskLoaded.plain(tasks)),
      onFailure: (error) => emit(TaskFailure(error.message)),
    );
  }

  // ── Event handlers ──────────────────────────────────────────────────────

  Future<void> _onCreateTasksRequested(
    CreateTasksRequested event,
    Emitter<TaskState> emit,
  ) async {
    final result = await _repository.createTask(
      projectId: event.projectId,
      name: event.name,
      deadline: event.deadline,
    );

    await result.fold(
      onSuccess: (_) => _refreshTasks(emit, created: true),
      onFailure: (error) async => emit(TaskFailure(error.message)),
    );
  }

  Future<void> _onFetchTasksRequested(
    FetchTasksRequested event,
    Emitter<TaskState> emit,
  ) async => await _refreshTasks(emit, isInitialLoad: true);

  Future<void> _onUpdateTasksRequested(
    UpdateTasksRequested event,
    Emitter<TaskState> emit,
  ) async {
    final result = await _repository.updateTask(event.task);

    await result.fold(
      onSuccess: (_) => _refreshTasks(emit, updated: true),
      onFailure: (error) async => emit(TaskFailure(error.message)),
    );
  }

  Future<void> _onToggleTaskRequested(
    ToggleTaskRequested event,
    Emitter<TaskState> emit,
  ) async {
    final result = await _repository.toggleTask(event.task);

    await result.fold(
      onSuccess: (_) => _reloadSilently(emit),
      onFailure: (error) async => emit(TaskFailure(error.message)),
    );
  }

  Future<void> _onDeleteTasksRequested(
    DeleteTasksRequested event,
    Emitter<TaskState> emit,
  ) async {
    final result = await _repository.deleteTask(event.task);

    await result.fold(
      onSuccess: (_) => _refreshTasks(emit, deleted: true),
      onFailure: (error) async => emit(TaskFailure(error.message)),
    );
  }

  Future<void> _onReorderTasksRequested(
    ReorderTasksRequested event,
    Emitter<TaskState> emit,
  ) async {
    final current = state;
    if (current is! TaskLoaded) return;

    // Only this project's tasks move. The other projects' tasks keep their slots.
    final inProject = [
      for (final t in current.tasks)
        if (t.projectId == event.projectId) t,
    ];
    final newIndex = event.newIndex > event.oldIndex
        ? event.newIndex - 1
        : event.newIndex;
    inProject.insert(newIndex, inProject.removeAt(event.oldIndex));

    // The list moves at once, saving happens afterwards.
    var next = 0;
    emit(
      TaskLoaded.plain([
        for (final t in current.tasks)
          t.projectId == event.projectId ? inProject[next++] : t,
      ]),
    );

    final result = await _repository.reorderTasks([
      for (final t in inProject) t.id,
    ]);
    result.fold(
      onSuccess: (_) {},
      onFailure: (error) => emit(TaskFailure(error.message)),
    );
  }

  Future<void> _onTasksRefreshed(
    TasksRefreshed event,
    Emitter<TaskState> emit,
  ) => _reloadSilently(emit);
}
