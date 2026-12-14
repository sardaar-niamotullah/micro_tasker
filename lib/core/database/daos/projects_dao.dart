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
  /// [maxProjectsPerDay] projects.
  Future<LocalProject?> insertProject({
    required String name,
    required int colorId,
  }) {
    return transaction(() async {
      final now = DateTime.now().toUtc();
      if (await _countOnUtcDay(now) >= maxProjectsPerDay) return null;

      return into(projects).insertReturning(
        ProjectsCompanion.insert(
          name: name,
          colorId: colorId,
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
  Future<List<LocalProject>> getAllProjects() => (select(
    projects,
  )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).get();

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

  // ── Delete (true delete, its tasks are deleted by the foreign key) ───
  Future<int> deleteProject(String id) =>
      (delete(projects)..where((t) => t.id.equals(id))).go();
}
