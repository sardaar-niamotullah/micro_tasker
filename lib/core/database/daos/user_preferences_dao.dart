import 'package:drift/drift.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:micro_tasker/core/database/local_database.dart';
import 'package:micro_tasker/core/database/tables/user_preferences.dart';
import 'package:micro_tasker/core/shared_files/enums/user_preference_enums.dart';

part 'user_preferences_dao.g.dart';

@DriftAccessor(tables: [UserPreferences])
class UserPreferencesDao extends DatabaseAccessor<LocalDatabase>
    with _$UserPreferencesDaoMixin {
  UserPreferencesDao(super.db);

  /// The table always holds exactly one row (created in onCreate).
  Future<UserPreference> getPreferences() =>
      select(userPreferences).getSingle();

  // Each setter changes one column.
  Future<void> setThemeMode(ThemeMode value) =>
      update(userPreferences)
          .write(UserPreferencesCompanion(themeMode: Value(value)));

  Future<void> setThemeColor(AppThemeColor value) =>
      update(userPreferences)
          .write(UserPreferencesCompanion(themeColor: Value(value)));
}
