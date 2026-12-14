import 'package:micro_tasker/core/app/dependency_injection.dart';
import 'package:micro_tasker/features/projects/bloc/project_bloc.dart';
import 'package:micro_tasker/features/tasks/bloc/task_bloc.dart';

class AppStartupTasks {
  const new();

  Future<void> run() async {
    await Future.wait([_preloadProjects(), _preloadTasks()]);
  }

  Future<void> _preloadProjects() async {
    final bloc = getIt<ProjectBloc>();
    if (bloc.state is ProjectLoaded) return;
    bloc.add(FetchProjectsRequested());
    await bloc.stream.firstWhere((s) => s is! ProjectLoading);
  }

  Future<void> _preloadTasks() async {
    final bloc = getIt<TaskBloc>();
    if (bloc.state is TaskLoaded) return;
    bloc.add(FetchTasksRequested());
    await bloc.stream.firstWhere((s) => s is! TaskLoading);
  }
}
