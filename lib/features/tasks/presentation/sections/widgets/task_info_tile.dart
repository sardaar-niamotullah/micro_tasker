// lib/features/tasks/presentation/sections/widgets/task_info_tile.dart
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
import 'package:micro_tasker/features/tasks/presentation/sections/widgets/custom_checkbox.dart';

class TaskInfoTile extends StatelessWidget {
  const new({
    super.key,
    required this.index,
    required this.task,
    required this.tileColor,
    this.project,
  });

  /// Position in the reorderable list, used by the drag handle.
  final int index;
  final TaskModel task;
  final ProjectModel? project;
  final Color tileColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final projectColor = project != null
        ? ProjectColors.colors[project!.colorId]
        : scheme.onTertiary;

    return Row(
      children: [
        ReorderableDragStartListener(
          index: index,
          child: Icon(
            Icons.drag_indicator_rounded,
            color: scheme.onTertiary.withValues(alpha: .7),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          // Tapping anywhere on the tile toggles the task. The edit and delete
          // buttons handle their own taps.
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () =>
                  context.read<TaskBloc>().add(ToggleTaskRequested(task)),
              borderRadius: ContainerDesignUtils.allRadius,
              child: Ink(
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
                    CustomCheckbox(task: task, projectColor: projectColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        task.name,
                        style: TextUtils.paragraphBold(context),
                        maxLines: 1,
                        overflow: .ellipsis,
                      ),
                    ),
                    const SizedBox(width: 16),
                    ActionButton(
                      iconPath: AssetPaths.penLine,
                      iconColor: scheme.primary,
                      onTap: () => showDialog(
                        context: context,
                        builder: (_) => AddOrUpdateTaskDialog(task: task),
                      ),
                    ),
                    const SizedBox(width: 2),
                    ActionButton(
                      iconSize: 20,
                      iconColor: scheme.error,
                      iconPath: AssetPaths.delete,
                      onTap: () => context.read<TaskBloc>().add(
                        DeleteTasksRequested(task),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
