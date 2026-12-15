import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:micro_tasker/core/constants/asset_paths.dart';
import 'package:micro_tasker/features/tasks/bloc/task_bloc.dart';
import 'package:micro_tasker/features/tasks/data/models/task_model.dart';

class CustomCheckbox extends StatelessWidget {
  const new({super.key, required this.task, required this.projectColor});

  final TaskModel task;
  final Color projectColor;

  @override
  Widget build(BuildContext context) {
    // The tasks tab has no Material above the tiles, so the ink needs its own.
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.read<TaskBloc>().add(ToggleTaskRequested(task)),
        customBorder: CircleBorder(),
        child: SizedBox(
          width: 28,
          height: 28,
          child: Center(
            child: task.isCompleted
                ? SvgPicture.asset(
                    AssetPaths.doneBold,
                    width: 28,
                    height: 28,
                    colorFilter: ColorFilter.mode(
                      projectColor,
                      BlendMode.srcIn,
                    ),
                  )
                : Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: .circle,
                      border: .all(color: projectColor, width: 2),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
