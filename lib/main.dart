import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:micro_tasker/core/app/app.dart';
import 'package:micro_tasker/core/app/app_bloc_observer.dart';
import 'package:micro_tasker/core/app/app_startup_tasks.dart';
import 'package:micro_tasker/core/app/dependency_injection.dart';
import 'package:micro_tasker/core/shared_files/cubits/user_preferences_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await dotenv.load();

  await injectDependencies();

  if (kDebugMode) Bloc.observer = AppBlocObserver();

  if (Supabase.instance.client.auth.currentSession != null) {
    await getIt<UserPreferencesCubit>().load();
  }

  await const AppStartupTasks().run();

  runApp(const App());
}
