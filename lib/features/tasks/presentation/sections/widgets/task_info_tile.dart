import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:micro_tasker/core/constants/asset_paths.dart';
import 'package:micro_tasker/core/constants/project_colors.dart';
import 'package:micro_tasker/core/shared_files/buttons/action_button.dart';
import 'package:micro_tasker/core/utils/container_design_utils.dart';
import 'package:micro_tasker/core/utils/text_utils.dart';
import 'package:micro_tasker/features/projects/data/models/project_model.dart';
import 'package:micro_tasker/features/tasks/bloc/task_bloc.dart';
import 'package:micro_tasker/features/tasks/data/models/task_model.dart';
import 'package:micro_tasker/features/tasks/presentation/sections/add_or_update_task_dialog.dart';
import 'package:micro_tasker/features/tasks/presentation/sections/widgets/task_delete_button.dart';

class TaskInfoTile extends StatelessWidget {
  const new({
    super.key,
    required this.task,
    required this.tileColor,
    this.project,
  });

  final TaskModel task;
  final ProjectModel? project;
  final Color tileColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = MaterialLocalizations.of(context);

    final projectColor = project != null
        ? ProjectColors.colors[project!.colorId]
        : scheme.onTertiary;
    final deadline = task.deadline;
    final isOverdue =
        !task.isCompleted &&
        deadline != null &&
        deadline.isBefore(DateTime.now());
    final deadlineText = deadline == null
        ? null
        : '${l10n.formatMediumDate(deadline)}, '
              '${l10n.formatTimeOfDay(TimeOfDay.fromDateTime(deadline))}';

    return Container(
      padding: .symmetric(
        horizontal: ContainerDesignUtils.padding,
        vertical: ContainerDesignUtils.halfPadding,
      ),
      decoration: BoxDecoration(
        color: tileColor,
        borderRadius: ContainerDesignUtils.allRadius,
      ),
      child: Row(
        children: [
          // The checkbox carries the project's color.
          Checkbox(
            value: task.isCompleted,
            activeColor: projectColor,
            side: BorderSide(color: projectColor, width: 2),
            onChanged: (_) =>
                context.read<TaskBloc>().add(ToggleTaskRequested(task)),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  task.name,
                  style: TextUtils.paragraphBold(context).copyWith(
                    decoration: task.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  [project?.name, deadlineText].whereType<String>().join(' · '),
                  style: TextUtils.paragraph(
                    context,
                    color: isOverdue
                        ? scheme.error
                        : scheme.onTertiary.withValues(alpha: .7),
                  ),
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ActionButton(
            iconPath: AssetPaths.editPen,
            iconColor: scheme.primary,
            backgroundColor: scheme.primary.withValues(alpha: .1),
            onTap: () => showDialog(
              context: context,
              builder: (_) => AddOrUpdateTaskDialog(task: task),
            ),
          ),
          const SizedBox(width: 6),
          TaskDeleteButton(task: task),
        ],
      ),
    );
  }
}
