import 'package:get_it/get_it.dart';
import 'package:micro_tasker/core/database/local_database.dart';
import 'package:micro_tasker/core/shared_files/cubits/user_preferences_cubit.dart';
import 'package:micro_tasker/features/projects/bloc/project_bloc.dart';
import 'package:micro_tasker/features/projects/data/repositories/project_repository.dart';
import 'package:micro_tasker/features/tasks/bloc/task_bloc.dart';
import 'package:micro_tasker/features/tasks/data/repositories/task_repository.dart';

final getIt = GetIt.instance;

Future<void> injectDependencies() async {
  // ── Core ─────────────────────────────────────────────────────────────
  final database = LocalDatabase();
  await database.connect();
  getIt.registerSingleton<LocalDatabase>(database);

  // ── Preferences ──────────────────────────────────────────────────────
  getIt.registerLazySingleton<UserPreferencesCubit>(
    () => UserPreferencesCubit(),
  );

  // ── Projects ─────────────────────────────────────────────────────────
  getIt.registerLazySingleton<ProjectRepository>(
    () => ProjectRepositoryImpl(getIt<LocalDatabase>()),
  );

  getIt.registerLazySingleton<ProjectBloc>(
    () => ProjectBloc(getIt<ProjectRepository>()),
  );

  // ── Tasks ────────────────────────────────────────────────────────────
  getIt.registerLazySingleton<TaskRepository>(
    () => TaskRepositoryImpl(getIt<LocalDatabase>()),
  );

  getIt.registerLazySingleton<TaskBloc>(
    () => TaskBloc(getIt<TaskRepository>()),
  );
}
