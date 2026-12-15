import 'package:bloc/bloc.dart';
import 'package:micro_tasker/features/projects/data/models/project_model.dart';
import 'package:micro_tasker/features/projects/data/repositories/project_repository.dart';

part 'project_event.dart';
part 'project_state.dart';

class ProjectBloc extends Bloc<ProjectEvent, ProjectState> {
  new(this._repository) : super(ProjectInitial()) {
    on<CreateProjectsRequested>(_onCreateProjectsRequested);
    on<FetchProjectsRequested>(_onFetchProjectsRequested);
    on<UpdateProjectsRequested>(_onUpdateProjectsRequested);
    on<DeleteProjectsRequested>(_onDeleteProjectsRequested);
    on<ReorderProjectsRequested>(_onReorderProjectsRequested);
  }

  final ProjectRepository _repository;

  /// The projects of the current state, empty until they are loaded.
  List<ProjectModel> get projects => switch (state) {
    ProjectLoaded s => s.projects,
    ProjectLoading s => s.projects ?? const [],
    _ => const <ProjectModel>[],
  };

  // ── Private helpers ─────────────────────────────────────────────────────

  Future<void> _refreshProjects(
    Emitter<ProjectState> emit, {
    bool created = false,
    bool updated = false,
    bool deleted = false,
    bool limitReached = false,
    bool isInitialLoad = false,
  }) async {
    final previousProjects = state is ProjectLoaded
        ? (state as ProjectLoaded).projects
        : null;

    emit(
      ProjectLoading(projects: previousProjects, isInitialLoad: isInitialLoad),
    );

    final result = await _repository.fetchProjects();

    result.fold(
      onSuccess: (projects) => emit(
        ProjectLoaded(
          projects,
          isCreated: created,
          isUpdated: updated,
          isDeleted: deleted,
          isLimitReached: limitReached,
        ),
      ),
      onFailure: (error) => emit(ProjectFailure(error.message)),
    );
  }

  // ── Event handlers ──────────────────────────────────────────────────────

  Future<void> _onCreateProjectsRequested(
    CreateProjectsRequested event,
    Emitter<ProjectState> emit,
  ) async {
    final result = await _repository.createProject(
      name: event.name,
      colorId: event.colorId,
    );

    await result.fold(
      // null: today is full and nothing was saved.
      onSuccess: (project) => _refreshProjects(
        emit,
        created: project != null,
        limitReached: project == null,
      ),
      onFailure: (error) async => emit(ProjectFailure(error.message)),
    );
  }

  Future<void> _onFetchProjectsRequested(
    FetchProjectsRequested event,
    Emitter<ProjectState> emit,
  ) async => await _refreshProjects(emit, isInitialLoad: true);

  Future<void> _onUpdateProjectsRequested(
    UpdateProjectsRequested event,
    Emitter<ProjectState> emit,
  ) async {
    final result = await _repository.updateProject(event.project);

    await result.fold(
      onSuccess: (_) => _refreshProjects(emit, updated: true),
      onFailure: (error) async => emit(ProjectFailure(error.message)),
    );
  }

  Future<void> _onDeleteProjectsRequested(
    DeleteProjectsRequested event,
    Emitter<ProjectState> emit,
  ) async {
    final deleteResult = await _repository.deleteProject(event.project);

    await deleteResult.fold(
      onSuccess: (_) => _refreshProjects(emit, deleted: true),
      onFailure: (error) async => emit(ProjectFailure(error.message)),
    );
  }

  Future<void> _onReorderProjectsRequested(
    ReorderProjectsRequested event,
    Emitter<ProjectState> emit,
  ) async {
    final current = state;
    if (current is! ProjectLoaded) return;

    // The list moves at once, saving happens afterwards.
    final reordered = [...current.projects];
    final newIndex = event.newIndex > event.oldIndex
        ? event.newIndex - 1
        : event.newIndex;
    reordered.insert(newIndex, reordered.removeAt(event.oldIndex));
    emit(ProjectLoaded.plain(reordered));

    final result = await _repository.reorderProjects([
      for (final p in reordered) p.id,
    ]);
    result.fold(
      onSuccess: (_) {},
      onFailure: (error) => emit(ProjectFailure(error.message)),
    );
  }
}
