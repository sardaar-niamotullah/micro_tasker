import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:micro_tasker/core/constants/asset_paths.dart';
import 'package:micro_tasker/core/theme/theme.dart';
import 'package:micro_tasker/core/utils/container_design_utils.dart';
import 'package:micro_tasker/core/utils/text_utils.dart';
import 'package:micro_tasker/features/tasks/presentation/sections/add_or_update_task_dialog.dart';

class CreateNewTaskButton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          showDialog(
            context: context,
            builder: (_) => const AddOrUpdateTaskDialog(),
          );
        },
        mouseCursor: SystemMouseCursors.click,
        borderRadius: ContainerDesignUtils.allRadius,
        child: Ink(
          height: 40,
          width: 120,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: .topLeft,
              end: .bottomRight,
              colors: [scheme.primaryContainer, scheme.primary],
            ),
            borderRadius: ContainerDesignUtils.allRadius,
          ),
          child: Row(
            mainAxisSize: .min,
            crossAxisAlignment: .center,
            mainAxisAlignment: .center,
            children: [
              Text(
                'Add task',
                style: TextUtils.paragraphBold(context, color: AppTheme.white),
              ),
              const SizedBox(width: 6),
              SvgPicture.asset(
                AssetPaths.penLine,
                colorFilter: .mode(AppTheme.white, .srcIn),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
