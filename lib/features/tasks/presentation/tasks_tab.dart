import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:micro_tasker/core/constants/asset_paths.dart';
import 'package:micro_tasker/core/shared_files/snackbar/snack_bar_public_api.dart';
import 'package:micro_tasker/core/shared_files/widgets/action_page_icon.dart';
import 'package:micro_tasker/core/shared_files/widgets/custom_app_bar.dart';
import 'package:micro_tasker/core/shared_files/widgets/floating_action_button_wrapper.dart';
import 'package:micro_tasker/core/shared_files/widgets/hero_image_background_layer.dart';
import 'package:micro_tasker/core/utils/container_design_utils.dart';
import 'package:micro_tasker/core/utils/sliver_scroll_max_width_box.dart';
import 'package:micro_tasker/features/projects/bloc/project_bloc.dart';
import 'package:micro_tasker/features/tasks/bloc/task_bloc.dart';
import 'package:micro_tasker/features/tasks/data/models/task_model.dart';
import 'package:micro_tasker/features/tasks/presentation/sections/tasks_list.dart';
import 'package:micro_tasker/features/tasks/presentation/sections/widgets/create_new_task_button.dart';

class TasksTab extends StatelessWidget {
  const new({super.key, required this.onMenuTap});

  final VoidCallback onMenuTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Each task tile shows its project's name and color.
    final projects = context.select((ProjectBloc b) => b.projects);

    return BlocConsumer<TaskBloc, TaskState>(
      listener: (context, state) {
        if (state is TaskFailure) {
          showErrorSnackBar(context, message: state.errorMessage);
        }
      },
      builder: (context, state) {
        final isInitialLoading = state is TaskLoading && state.isInitialLoad;
        final tasks = switch (state) {
          TaskLoaded s => s.tasks,
          TaskLoading s => s.tasks ?? const [],
          _ => const <TaskModel>[],
        };
        return Stack(
          children: [
            const Positioned.fill(child: HeroImageBackgroundLayer()),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  CustomAppBar(
                    title: 'Tasks',
                    isBackButtonEnabled: false,
                    actions: [ActionPageIcon(iconPath: AssetPaths.keys)],
                  ),
                  Expanded(
                    child: Container(
                      clipBehavior: .hardEdge,
                      padding: .symmetric(
                        horizontal: ContainerDesignUtils.padding,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        borderRadius: ContainerDesignUtils.topRadius,
                      ),
                      child: SliverScrollMaxWidthBox(
                        slivers: [
                          SliverToBoxAdapter(child: const SizedBox(height: 16)),
                          TasksList(
                            tasks: tasks,
                            projects: projects,
                            isInitialLoading: isInitialLoading,
                            errorMessage: state is TaskFailure
                                ? state.errorMessage
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const FloatingActionButtonWrapper(
              actionButton: CreateNewTaskButton(),
            ),
          ],
        );
      },
    );
  }
}
