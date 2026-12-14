import 'package:micro_tasker/core/app/dependency_injection.dart';
import 'package:micro_tasker/features/projects/bloc/project_bloc.dart';

class AppStartupTasks {
  const new();

  Future<void> run() async {
    await _preloadProjects();
  }

  Future<void> _preloadProjects() async {
    final bloc = getIt<ProjectBloc>();
    if (bloc.state is ProjectLoaded) return;
    bloc.add(FetchProjectsRequested());
    await bloc.stream.firstWhere((s) => s is! ProjectLoading);
  }
}
