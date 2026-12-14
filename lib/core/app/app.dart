import 'package:micro_tasker/core/app/app_providers.dart';
import 'package:micro_tasker/core/routes/app_router.dart';
import 'package:micro_tasker/core/shared_files/cubits/user_preferences_cubit.dart';
import 'package:micro_tasker/core/theme/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class App extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return AppProviders(
      child: BlocBuilder<UserPreferencesCubit, UserPreferencesState>(
        buildWhen: (a, b) =>
            a.themeMode != b.themeMode || a.themeColor != b.themeColor,
        builder: (context, preferences) {
          return MaterialApp.router(
            title: 'µTasker',
            routerConfig: router,
            themeMode: preferences.themeMode,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme(preferences.themeColor),
            darkTheme: AppTheme.darkTheme(preferences.themeColor),
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              minScaleFactor: 0.8,
              maxScaleFactor: 1,
              child: child!,
            ),
          );
        },
      ),
    );
  }
}
