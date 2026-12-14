import 'package:micro_tasker/core/app/dependency_injection.dart';
import 'package:micro_tasker/core/shared_files/cubits/premium_cubit.dart';
import 'package:micro_tasker/core/shared_files/cubits/user_preferences_cubit.dart';
import 'package:micro_tasker/features/daily_rollups/bloc/daily_rollup_bloc.dart';
import 'package:micro_tasker/features/project_rollups/bloc/project_rollup_bloc.dart';
import 'package:micro_tasker/features/projects/bloc/project_bloc.dart';
import 'package:micro_tasker/features/sessions/bloc/session_bloc.dart';

/// These blocs are singletons, so they still hold the last user's data after
/// a new user signs in or the history is erased. This asks each one to read
/// the local database again. Every query reads the current user id when it
/// runs, so the new user gets their own rows.
class UserDataReloader {
  const new();

  Future<void> reload() async {
    // Silent refresh: the same events sync uses when it changes local data.
    getIt<ProjectBloc>().add(ProjectsSynced());
    getIt<SessionBloc>().add(SessionsSynced());

    getIt<DailyRollupBloc>().add(FetchDailyRollupRequested());
    getIt<ProjectRollupBloc>().add(FetchProjectRollupRequested());

    // Preferences read the premium state, so premium loads first.
    await getIt<PremiumCubit>().load();
    await getIt<UserPreferencesCubit>().load();
  }
}
