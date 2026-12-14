import 'package:drift/drift.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:micro_tasker/core/database/local_database.dart';
import 'package:micro_tasker/core/shared_files/enums/user_preference_enums.dart';

MigrationStrategy buildMigrationStrategy(LocalDatabase db) {
  return MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await db
          .into(db.userPreferences)
          .insert(
            UserPreferencesCompanion.insert(
              themeMode: ThemeMode.system,
              themeColor: AppThemeColor.green,
            ),
          );
    },

    // Needed so deleting a project deletes its tasks.
    beforeOpen: (details) async {
      await db.customStatement('PRAGMA foreign_keys = ON');
    },
  );
}