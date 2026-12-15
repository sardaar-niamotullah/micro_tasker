import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:micro_tasker/core/constants/project_colors.dart';
import 'package:micro_tasker/core/constants/asset_paths.dart';
import 'package:micro_tasker/core/shared_files/buttons/action_button.dart';
import 'package:micro_tasker/core/utils/container_design_utils.dart';
import 'package:micro_tasker/core/utils/duration_text_utils.dart';
import 'package:micro_tasker/core/utils/text_utils.dart';
import 'package:micro_tasker/features/projects/bloc/project_bloc.dart';
import 'package:micro_tasker/features/projects/data/models/project_model.dart';
import 'package:micro_tasker/features/projects/presentation/sections/add_or_update_project_dialog.dart';

class ProjectInfoTile extends StatelessWidget {
  const new({
    super.key,
    this.project,
    this.durationInSeconds,
    this.index,
    required this.tileColor,
  });

  final ProjectModel? project;
  final int? durationInSeconds;

  /// Position in a reorderable list. The drag handle shows only when it is set.
  final int? index;
  final Color tileColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final projectColors = ProjectColors.colors;

    final resolvedColor = project != null
        ? projectColors[project!.colorId]
        : scheme.onTertiary;

    return Row(
      children: [
        if (index != null) ...[
          ReorderableDragStartListener(
            index: index!,
            child: Icon(
              Icons.drag_indicator_rounded,
              color: scheme.onTertiary.withValues(alpha: .7),
            ),
          ),
          const SizedBox(width: 6),
        ],
        Expanded(
          child: Container(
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
                Container(
                  padding: .all(2),
                  decoration: BoxDecoration(
                    shape: .circle,
                    color: resolvedColor.withValues(alpha: .5),
                  ),
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: .circle,
                      color: resolvedColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    project?.name ?? 'No project',
                    style: TextUtils.paragraphBold(context),
                    maxLines: 1,
                    overflow: .ellipsis,
                  ),
                ),
                if (durationInSeconds == null && project != null) ...[
                  const SizedBox(width: 16),
                  Row(
                    children: [
                      ActionButton(
                        iconPath: AssetPaths.penLine,
                        iconColor: scheme.primary,
                        onTap: () => showDialog(
                          context: context,
                          builder: (_) =>
                              AddOrUpdateProjectDialog(project: project),
                        ),
                      ),
                      const SizedBox(width: 6),
                      ActionButton(
                        iconColor: scheme.error,
                        iconPath: AssetPaths.delete,
                        onTap: () => context.read<ProjectBloc>().add(
                          DeleteProjectsRequested(project!),
                        ),
                      ),
                    ],
                  ),
                ],
                if (durationInSeconds != null) ...[
                  const SizedBox(width: 16),
                  DurationTextUtils(durationInSeconds: durationInSeconds!),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
