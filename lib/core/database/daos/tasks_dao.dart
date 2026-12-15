import 'package:drift/drift.dart';
import 'package:micro_tasker/core/database/local_database.dart';
import 'package:micro_tasker/core/database/tables/tasks.dart';

part 'tasks_dao.g.dart';

@DriftAccessor(tables: [Tasks])
class TasksDao extends DatabaseAccessor<LocalDatabase> with _$TasksDaoMixin {
  TasksDao(super.db);

  // ── Create ───────────────────────────────────────────────────────────

  /// A new task goes to the end of its project's list.
  Future<LocalTask> insertTask({
    required String projectId,
    required String name,
    DateTime? deadline,
  }) {
    return transaction(() async {
      final highest = tasks.position.max();
      final last =
          await (selectOnly(tasks)
                ..addColumns([highest])
                ..where(tasks.projectId.equals(projectId)))
              .map((row) => row.read(highest))
              .getSingle();

      return into(tasks).insertReturning(
        TasksCompanion.insert(
          projectId: projectId,
          name: name,
          position: (last ?? -1) + 1,
          deadline: Value(deadline),
        ),
      );
    });
  }

  // ── Read: the order is only ever changed by dragging ─────────────────

  Future<List<LocalTask>> getAllTasks() =>
      (select(tasks)..orderBy([(t) => OrderingTerm.asc(t.position)])).get();

  // ── Update ───────────────────────────────────────────────────────────

  Future<bool> updateTask({
    required String id,
    required String projectId,
    required String name,
    required DateTime? deadline,
  }) async {
    final rows = await (update(tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        projectId: Value(projectId),
        name: Value(name),
        deadline: Value(deadline),
      ),
    );
    return rows > 0;
  }

  Future<bool> setCompleted(String id, bool completed) async {
    final rows = await (update(tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        completedAt: Value(completed ? DateTime.now().toUtc() : null),
      ),
    );
    return rows > 0;
  }

  /// Saves the order of one project's tasks: the first id gets position 0,
  /// the next 1, and so on.
  Future<void> savePositions(List<String> orderedIds) => batch((b) {
    for (var i = 0; i < orderedIds.length; i++) {
      b.update(
        tasks,
        TasksCompanion(position: Value(i)),
        where: (t) => t.id.equals(orderedIds[i]),
      );
    }
  });

  // ── Delete ───────────────────────────────────────────────────────────

  Future<int> deleteTask(String id) =>
      (delete(tasks)..where((t) => t.id.equals(id))).go();
}
