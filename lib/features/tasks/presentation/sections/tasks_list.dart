import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:micro_tasker/core/utils/container_design_utils.dart';
import 'package:micro_tasker/core/utils/text_utils.dart';
import 'package:micro_tasker/features/projects/data/models/project_model.dart';
import 'package:micro_tasker/features/tasks/bloc/task_bloc.dart';
import 'package:micro_tasker/features/tasks/data/models/task_model.dart';
import 'package:micro_tasker/features/tasks/presentation/sections/widgets/task_info_tile.dart';

class TasksList extends StatelessWidget {
  const new({
    super.key,
    required this.tasks,
    required this.projects,
    required this.isInitialLoading,
    this.errorMessage,
  });

  /// The tasks of one project, in their saved order.
  final List<TaskModel> tasks;
  final List<ProjectModel> projects;
  final bool isInitialLoading;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (isInitialLoading) {
      return SliverToBoxAdapter(
        child: LinearProgressIndicator(
          minHeight: 3,
          backgroundColor: scheme.surface,
          borderRadius: ContainerDesignUtils.allRadius,
        ),
      );
    }
    if (errorMessage != null) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const .only(top: 128),
          child: Text(
            errorMessage!,
            style: TextUtils.paragraph(
              context,
              color: scheme.onTertiary.withValues(alpha: .7),
            ),
            textAlign: .center,
          ),
        ),
      );
    }

    if (tasks.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const .only(top: 128),
          child: Text(
            projects.isEmpty
                ? 'Create a project first,\nthen add tasks to it.'
                : 'You don\'t have any tasks to show for this project,\nadd task to see tasks in here.',
            style: TextUtils.paragraph(
              context,
              color: scheme.onTertiary.withValues(alpha: .7),
            ),
            textAlign: .center,
          ),
        ),
      );
    }

    final projectsById = {for (final p in projects) p.id: p};

    return SliverReorderableList(
      itemCount: tasks.length,
      onReorderItem: (oldIndex, newIndex) => context.read<TaskBloc>().add(
        ReorderTasksRequested(
          projectId: tasks[oldIndex].projectId,
          oldIndex: oldIndex,
          newIndex: newIndex,
        ),
      ),
      itemBuilder: (context, i) => Container(
        key: ValueKey(tasks[i].id),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.only(left: 8, right: 16),
        child: TaskInfoTile(
          index: i,
          task: tasks[i],
          project: projectsById[tasks[i].projectId],
          tileColor: scheme.onSurface,
        ),
      ),
    );
  }
}
