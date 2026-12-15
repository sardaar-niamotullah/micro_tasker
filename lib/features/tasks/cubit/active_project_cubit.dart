import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:micro_tasker/features/projects/data/models/project_model.dart';

/// The id of the project picked in the projects bar of the tasks tab.
class ActiveProjectCubit extends Cubit<String?> {
  new() : super(null);

  void select(String projectId) => emit(projectId);

  /// The picked project. Falls back to the first project when none is picked
  /// yet or the picked one was deleted.
  ProjectModel? resolve(List<ProjectModel> projects) =>
      projects.where((p) => p.id == state).firstOrNull ?? projects.firstOrNull;
}
