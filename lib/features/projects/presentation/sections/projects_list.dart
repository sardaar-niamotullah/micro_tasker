import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:micro_tasker/core/utils/container_design_utils.dart';
import 'package:micro_tasker/core/utils/text_utils.dart';
import 'package:micro_tasker/features/projects/bloc/project_bloc.dart';
import 'package:micro_tasker/features/projects/data/models/project_model.dart';
import 'package:micro_tasker/features/projects/presentation/sections/widgets/project_info_tile.dart';

class ProjectsList extends StatelessWidget {
  const new({
    super.key,
    required this.projects,
    required this.isInitialLoading,
    this.errorMessage,
  });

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

    if (projects.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const .only(top: 128),
          child: Text(
            'You don\'t have any projects to show,\nadd project to see projects in here.',
            style: TextUtils.paragraph(
              context,
              color: scheme.onTertiary.withValues(alpha: .7),
            ),
            textAlign: .center,
          ),
        ),
      );
    }

    return SliverReorderableList(
      itemCount: projects.length,
      onReorderItem: (oldIndex, newIndex) => context.read<ProjectBloc>().add(
        ReorderProjectsRequested(oldIndex, newIndex),
      ),
      itemBuilder: (context, i) => Container(
        key: ValueKey(projects[i].id),
        margin: const EdgeInsets.only(bottom: 8),
        child: ProjectInfoTile(
          index: i,
          project: projects[i],
          tileColor: scheme.onSurface,
        ),
      ),
    );
  }
}
