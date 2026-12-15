// lib/core/database/daos/projects_dao.dart
import 'package:drift/drift.dart';
import 'package:micro_tasker/core/constants/app_limits.dart';
import 'package:micro_tasker/core/database/local_database.dart';
import 'package:micro_tasker/core/database/tables/projects.dart';

part 'projects_dao.g.dart';

@DriftAccessor(tables: [Projects])
class ProjectsDao extends DatabaseAccessor<LocalDatabase>
    with _$ProjectsDaoMixin {
  ProjectsDao(super.db);

  // ── Create ───────────────────────────────────────────────────────────

  /// Returns null and saves nothing when today (UTC) already has
  /// [maxProjectsPerDay] projects. A new project goes to the end of the list.
  Future<LocalProject?> insertProject({
    required String name,
    required int colorId,
  }) {
    return transaction(() async {
      final now = DateTime.now().toUtc();
      if (await _countOnUtcDay(now) >= maxProjectsPerDay) return null;

      final highest = projects.position.max();
      final last = await (selectOnly(
        projects,
      )..addColumns([highest])).map((row) => row.read(highest)).getSingle();

      return into(projects).insertReturning(
        ProjectsCompanion.insert(
          name: name,
          colorId: colorId,
          position: (last ?? -1) + 1,
          createdAt: Value(now),
        ),
      );
    });
  }

  /// Projects created on the same UTC day as [instant].
  Future<int> _countOnUtcDay(DateTime instant) {
    final utc = instant.toUtc();
    final dayStart = DateTime.utc(utc.year, utc.month, utc.day);
    final total = projects.id.count();
    final query = selectOnly(projects)
      ..addColumns([total])
      ..where(
        projects.createdAt.isBiggerOrEqualValue(dayStart) &
            projects.createdAt.isSmallerThanValue(
              dayStart.add(const Duration(days: 1)),
            ),
      );
    return query.map((row) => row.read(total)!).getSingle();
  }

  // ── Read ─────────────────────────────────────────────────────────────

  Future<List<LocalProject>> getAllProjects() =>
      (select(projects)..orderBy([(t) => OrderingTerm.asc(t.position)])).get();

  // ── Update ───────────────────────────────────────────────────────────

  Future<bool> updateProject({
    required String id,
    required String name,
    required int colorId,
  }) async {
    final rows = await (update(projects)..where((t) => t.id.equals(id))).write(
      ProjectsCompanion(name: Value(name), colorId: Value(colorId)),
    );
    return rows > 0;
  }

  /// Saves the list order: the first id gets position 0, the next 1, and so on.
  Future<void> savePositions(List<String> orderedIds) => batch((b) {
    for (var i = 0; i < orderedIds.length; i++) {
      b.update(
        projects,
        ProjectsCompanion(position: Value(i)),
        where: (t) => t.id.equals(orderedIds[i]),
      );
    }
  });

  // ── Delete (true delete, its tasks are deleted by the foreign key) ───

  Future<int> deleteProject(String id) =>
      (delete(projects)..where((t) => t.id.equals(id))).go();
}
