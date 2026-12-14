import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:micro_tasker/core/database/local_database.dart';
import 'package:micro_tasker/core/app/dependency_injection.dart';
import 'package:micro_tasker/core/shared_files/enums/user_preference_enums.dart';

/// All settings of the active account. The defaults are what a new account
/// starts with (keep them in step with `UserPreferencesDao`).
class UserPreferencesState extends Equatable {
  const new({
    this.themeMode = ThemeMode.system,
    this.themeColor = AppThemeColor.green,
  });

  final ThemeMode themeMode;
  final AppThemeColor themeColor;

  bool get isDark => themeMode == ThemeMode.dark;

  factory UserPreferencesState.fromRow(UserPreference row) =>
      UserPreferencesState(
        themeMode: row.themeMode,
        themeColor: row.themeColor,
      );

  UserPreferencesState copyWith({
    ThemeMode? themeMode,
    AppThemeColor? themeColor,
  }) => UserPreferencesState(
    themeMode: themeMode ?? this.themeMode,
    themeColor: themeColor ?? this.themeColor,
  );

  @override
  List<Object?> get props => [themeMode, themeColor];
}

class UserPreferencesCubit extends Cubit<UserPreferencesState> {
  new() : super(const UserPreferencesState());

  final _dao = getIt<LocalDatabase>().userPreferencesDao;

  /// Loads the active account's settings: at startup, after sign-in and after
  /// an account switch. If it fails, the current values stay.
  Future<void> load() async {
    try {
      final row = await _dao.getPreferences();
      if (isClosed) return;
      emit(UserPreferencesState.fromRow(row));
    } catch (e) {
      debugPrint('Could not load the saved settings: $e');
    }
  }

  // THEME
  Future<void> toggleTheme() =>
      setThemeMode(state.isDark ? ThemeMode.light : ThemeMode.dark);

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(state.copyWith(themeMode: mode));
    await _dao.setThemeMode(mode);
  }

  Future<void> setThemeColor(AppThemeColor color) async {
    emit(state.copyWith(themeColor: color));
    await _dao.setThemeColor(color);
  }
}
