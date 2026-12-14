import 'package:drift/drift.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:micro_tasker/core/shared_files/enums/user_preference_enums.dart';

class UserPreferences extends Table {
  TextColumn get themeMode => textEnum<ThemeMode>()();
  TextColumn get themeColor => textEnum<AppThemeColor>()();
}
