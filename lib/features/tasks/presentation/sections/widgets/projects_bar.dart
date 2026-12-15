// lib/features/tasks/presentation/sections/widgets/projects_bar.dart
import 'dart:math' show min;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:micro_tasker/core/constants/project_colors.dart';
import 'package:micro_tasker/core/utils/container_design_utils.dart';
import 'package:micro_tasker/core/utils/max_width_box.dart';
import 'package:micro_tasker/core/utils/text_utils.dart';
import 'package:micro_tasker/features/projects/data/models/project_model.dart';
import 'package:micro_tasker/features/tasks/cubit/active_project_cubit.dart';
import 'package:tailwind_breakpoints/tailwind_breakpoints.dart';

class ProjectsBar extends StatelessWidget {
  const new({super.key, required this.projects, required this.activeProjectId});

  /// In the same order as the projects tab, the top project is on the left.
  final List<ProjectModel> projects;
  final String? activeProjectId;

  @override
  Widget build(BuildContext context) {
    if (projects.isEmpty) return const SliverToBoxAdapter();

    final scheme = Theme.of(context).colorScheme;

    return SliverAppBar(
      pinned: false,
      floating: true,
      automaticallyImplyLeading: false,
      automaticallyImplyActions: false,
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      toolbarHeight: 47,
      expandedHeight: 47,
      flexibleSpace: FlexibleSpaceBar(
        background: MaxWidthBox(
          maxWidth: Breakpoints.lg,
          child: Container(
            margin: .symmetric(
              horizontal: context.md ? ContainerDesignUtils.margin : 0,
            ),
            padding: const .symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: scheme.onSurface,
              borderRadius: context.md ? ContainerDesignUtils.allRadius : null,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                const gap = 8.0;
                // Up to three projects share the full width. From the fourth
                // project on, the bar scrolls and shows three at a time.
                final visibleCount = min(projects.length, 3);
                final itemWidth =
                    (constraints.maxWidth - gap * (visibleCount - 1)) /
                    visibleCount;

                return ListView.separated(
                  scrollDirection: .horizontal,
                  itemCount: projects.length,
                  separatorBuilder: (_, _) => const SizedBox(width: gap),
                  itemBuilder: (context, i) {
                    final project = projects[i];
                    final isActive = project.id == activeProjectId;
                    final color = ProjectColors.colors[project.colorId];

                    return SizedBox(
                      width: itemWidth,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => context
                              .read<ActiveProjectCubit>()
                              .select(project.id),
                          borderRadius: ContainerDesignUtils.allRadius,
                          child: Ink(
                            padding: const .symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? color.withValues(alpha: .2)
                                  : null,
                              borderRadius: ContainerDesignUtils.allRadius,
                            ),
                            child: Row(
                              mainAxisAlignment: .center,
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    shape: .circle,
                                    color: color,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    project.name,
                                    maxLines: 1,
                                    overflow: .ellipsis,
                                    style: isActive
                                        ? TextUtils.paragraphBold(context)
                                        : TextUtils.paragraphBold(
                                            context,
                                            color: scheme.onTertiary.withValues(
                                              alpha: .7,
                                            ),
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
