import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:micro_tasker/core/app/dependency_injection.dart';
import 'package:micro_tasker/core/shared_files/cubits/navigation_cubit.dart';
import 'package:micro_tasker/core/shared_files/cubits/user_preferences_cubit.dart';
import 'package:micro_tasker/features/projects/bloc/project_bloc.dart';
import 'package:micro_tasker/features/tasks/bloc/task_bloc.dart';
import 'package:micro_tasker/features/tasks/cubit/active_project_cubit.dart';

class AppProviders extends StatelessWidget {
  const new({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => NavigationCubit()),
        BlocProvider(create: (_) => getIt<UserPreferencesCubit>()),
        BlocProvider(create: (_) => getIt<ProjectBloc>()),
        BlocProvider(create: (_) => getIt<TaskBloc>()),
        BlocProvider(create: (_) => ActiveProjectCubit()),
      ],
      // Deleting a project deletes its tasks in the database,
      // so the task list has to be reloaded.
      child: BlocListener<ProjectBloc, ProjectState>(
        listenWhen: (_, state) => state is ProjectLoaded && state.isDeleted,
        listener: (context, _) =>
            context.read<TaskBloc>().add(TasksRefreshed()),
        child: child,
      ),
    );
  }
}
