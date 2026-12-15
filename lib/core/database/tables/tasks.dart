import 'package:drift/drift.dart';
import 'package:micro_tasker/core/database/tables/projects.dart';
import 'package:uuid/uuid.dart';

@DataClassName('LocalTask')
class Tasks extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v7())();
  TextColumn get name => text().withLength(min: 3, max: 50)();
  DateTimeColumn get createdAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get deadline => dateTime().nullable()();

  /// Place in the list of its project, 0 is the top. New tasks go last,
  /// dragging changes it.
  IntColumn get position => integer()();

  /// Deleting the project deletes its tasks.
  TextColumn get projectId => text().references(
    Projects,
    #id,
    onUpdate: KeyAction.cascade,
    onDelete: KeyAction.cascade,
  )();

  @override
  Set<Column> get primaryKey => {id};
}
