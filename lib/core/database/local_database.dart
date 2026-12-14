import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:micro_tasker/core/database/daos/projects_dao.dart';
import 'package:micro_tasker/core/database/daos/user_preferences_dao.dart';
import 'package:micro_tasker/core/database/migrations/app_migrations.dart';
import 'package:micro_tasker/core/database/tables/projects.dart';
import 'package:micro_tasker/core/database/tables/user_preferences.dart';
import 'package:micro_tasker/core/shared_files/enums/sync_entity.dart';
import 'package:micro_tasker/core/shared_files/enums/user_preference_enums.dart';
import 'package:uuid/uuid.dart';

part 'local_database.g.dart';

// dart run build_runner build --delete-conflicting-outputs

@DriftDatabase(
  tables: [Projects, UserPreferences],
  daos: [ProjectsDao, UserPreferencesDao],
)
class LocalDatabase extends _$LocalDatabase {
  new() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => buildMigrationStrategy(this);

  @override
  StreamQueryUpdateRules get streamUpdateRules =>
      StreamQueryUpdateRules([...super.streamUpdateRules.rules]);

  static QueryExecutor _openConnection() =>
      driftDatabase(name: 'micro_tasker_db');

  Future<void> connect() => customStatement('SELECT 1');
}
