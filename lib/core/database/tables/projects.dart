import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

@DataClassName('LocalProject')
class Projects extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v7())();
  TextColumn get name => text().withLength(min: 3, max: 20)();
  IntColumn get colorId => integer()();

  /// Place in the list, 0 is the top. New projects go last, dragging changes it.
  IntColumn get position => integer()();
  DateTimeColumn get createdAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();

  @override
  List<String> get customConstraints => ['CHECK (color_id BETWEEN 0 AND 20)'];

  @override
  Set<Column> get primaryKey => {id};
}
