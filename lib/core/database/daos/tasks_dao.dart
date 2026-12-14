import 'package:drift/drift.dart';
import 'package:micro_tasker/core/database/local_database.dart';
import 'package:micro_tasker/core/database/tables/tasks.dart';

part 'tasks_dao.g.dart';

@DriftAccessor(tables: [Tasks])
class TasksDao extends DatabaseAccessor<LocalDatabase> with _$TasksDaoMixin {
  TasksDao(super.db);

  // ── Create ───────────────────────────────────────────────────────────
  Future<LocalTask> insertTask({
    required String projectId,
    required String name,
    DateTime? deadline,
  }) => into(tasks).insertReturning(
    TasksCompanion.insert(
      projectId: projectId,
      name: name,
      deadline: Value(deadline),
    ),
  );

  // ── Read: open tasks first, earliest deadline first, no deadline after
  // the dated ones, completed tasks last ───────────────────────────────
  Future<List<LocalTask>> getAllTasks() =>
      (select(tasks)..orderBy([
            (t) => OrderingTerm.asc(t.completedAt.isNotNull()),
            (t) => OrderingTerm.asc(t.deadline.isNull()),
            (t) => OrderingTerm.asc(t.deadline),
          ]))
          .get();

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

  // ── Delete ───────────────────────────────────────────────────────────
  Future<int> deleteTask(String id) =>
      (delete(tasks)..where((t) => t.id.equals(id))).go();
}
