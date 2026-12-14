import 'package:material_ui/material_ui.dart';
import 'package:micro_tasker/core/theme/theme.dart';
import 'package:micro_tasker/core/utils/container_design_utils.dart';
import 'package:micro_tasker/core/utils/text_utils.dart';
import 'package:micro_tasker/features/projects/presentation/sections/add_or_update_project_dialog.dart';

class CreateNewProjectButton extends StatelessWidget {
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
            builder: (_) => const AddOrUpdateProjectDialog(),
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
          child: Center(
            child: Text(
              'Add project',
              style: TextUtils.paragraphBold(context, color: AppTheme.white),
            ),
          ),
        ),
      ),
    );
  }
}
