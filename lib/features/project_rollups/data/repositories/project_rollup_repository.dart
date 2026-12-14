import 'package:micro_tasker/core/error/result.dart';
import 'package:micro_tasker/core/error/result_guard.dart';
import 'package:micro_tasker/core/database/local_database.dart';
import 'package:micro_tasker/core/utils/rollup_date_utils.dart';
import 'package:micro_tasker/features/project_rollups/data/models/project_rollup_model.dart';

abstract interface class ProjectRollupRepository {
  Future<Result<List<ProjectRollupModel>>> fetchAllRollups();
  Future<Result<List<ProjectRollupModel>>> fetchRollupsInRange(
    DateTime start,
    DateTime end,
  );
}

class ProjectRollupRepositoryImpl implements ProjectRollupRepository {
  const new(this._localDatabase);
  final LocalDatabase _localDatabase;

  @override
  Future<Result<List<ProjectRollupModel>>> fetchAllRollups() {
    return resultGuard(() async {
      final rows = await _localDatabase.projectRollupsDao.getAllRollups();
      return rows.map(ProjectRollupModel.fromRow).toList();
    });
  }

  @override
  Future<Result<List<ProjectRollupModel>>> fetchRollupsInRange(
    DateTime start,
    DateTime end,
  ) {
    return resultGuard(() async {
      final rows = await _localDatabase.projectRollupsDao.getRollupsInRange(
        RollupDateUtils.format(start),
        RollupDateUtils.format(end),
      );
      return rows.map(ProjectRollupModel.fromRow).toList();
    });
  }
}
