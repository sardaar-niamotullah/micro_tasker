import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:micro_tasker/core/constants/asset_paths.dart';
import 'package:micro_tasker/core/theme/theme.dart';
import 'package:micro_tasker/core/utils/container_design_utils.dart';
import 'package:micro_tasker/core/utils/text_utils.dart';
import 'package:micro_tasker/features/projects/bloc/project_bloc.dart';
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
          final projectState = context.read<ProjectBloc>().state;
          final count = switch (projectState) {
            ProjectLoaded s => s.projects.length,
            ProjectLoading s => s.projects?.length ?? 0,
            _ => 0,
          };

          showDialog(
            context: context,
            builder: (_) => const AddOrUpdateProjectDialog(),
          );
        },
        mouseCursor: SystemMouseCursors.click,
        borderRadius: ContainerDesignUtils.allRadius,
        child: Ink(
          height: 40,
          width: 140.5,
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
                'Add project',
                style: TextUtils.paragraphBold(context, color: AppTheme.white),
              ),
              const SizedBox(width: 6),
              SvgPicture.asset(
                AssetPaths.projects,
                colorFilter: .mode(AppTheme.white, .srcIn),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
