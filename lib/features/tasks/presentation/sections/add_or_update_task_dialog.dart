import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:micro_tasker/core/constants/asset_paths.dart';
import 'package:micro_tasker/core/constants/project_colors.dart';
import 'package:micro_tasker/core/shared_files/buttons/cancel_button.dart';
import 'package:micro_tasker/core/shared_files/buttons/primary_button.dart';
import 'package:micro_tasker/core/shared_files/widgets/common_text_input.dart';
import 'package:micro_tasker/core/shared_files/widgets/dialog_box_wrapper.dart';
import 'package:micro_tasker/core/utils/container_design_utils.dart';
import 'package:micro_tasker/core/utils/text_utils.dart';
import 'package:micro_tasker/features/projects/bloc/project_bloc.dart';
import 'package:micro_tasker/features/projects/data/models/project_model.dart';
import 'package:micro_tasker/features/tasks/bloc/task_bloc.dart';
import 'package:micro_tasker/features/tasks/cubit/active_project_cubit.dart';
import 'package:micro_tasker/features/tasks/cubit/task_form_cubit.dart';
import 'package:micro_tasker/features/tasks/data/models/task_model.dart';
import 'package:micro_tasker/features/tasks/presentation/sections/pick_project_bottom_sheet.dart';

class AddOrUpdateTaskDialog extends StatelessWidget {
  const new({super.key, this.task});

  final TaskModel? task;

  @override
  Widget build(BuildContext context) {
    final projects = context.read<ProjectBloc>().projects;
    // A new task starts in the project that is active in the projects bar.
    final activeProject = context.read<ActiveProjectCubit>().resolve(projects);

    return BlocProvider(
      create: (_) {
        final cubit = TaskFormCubit();
        if (task != null) {
          cubit.populate(task!);
        } else {
          cubit.initializeNewTask(activeProject?.id);
        }
        return cubit;
      },
      child: BlocListener<TaskBloc, TaskState>(
        listenWhen: (previous, current) =>
            current is TaskLoaded && (current.isCreated || current.isUpdated),
        listener: (context, state) => context.pop(),
        child: DialogBoxWrapper(
          title: task == null ? 'Add task' : 'Update task',
          iconPath: AssetPaths.editPen,
          content: BlocBuilder<TaskFormCubit, TaskFormState>(
            builder: (context, formState) {
              final formCubit = context.read<TaskFormCubit>();
              final scheme = Theme.of(context).colorScheme;
              final project = projects
                  .where((p) => p.id == formState.selectedProjectId)
                  .firstOrNull;
              return Column(
                crossAxisAlignment: .start,
                children: [
                  const SizedBox(height: 16),
                  CommonTextInput(
                    label: 'Task name',
                    hintText: task == null
                        ? 'Give your task a name'
                        : 'Update your task name',
                    labelBehavior: task == null ? .auto : .always,
                    prefixIconPath: AssetPaths.keys,
                    controller: formCubit.nameController,
                    errorText: formState.nameError,
                  ),
                  const SizedBox(height: 16),
                  Text('Project', style: TextUtils.title3(context)),
                  const SizedBox(height: 12),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: projects.isEmpty
                          ? null
                          : () async {
                              final picked =
                                  await showModalBottomSheet<ProjectModel>(
                                    context: context,
                                    builder: (_) => PickProjectBottomSheet(
                                      projects: projects,
                                      selectedProjectId: project?.id,
                                    ),
                                  );
                              if (picked != null) {
                                formCubit.selectProject(picked.id);
                              }
                            },
                      borderRadius: ContainerDesignUtils.allRadius,
                      child: Ink(
                        padding: .symmetric(
                          vertical: 12,
                          horizontal: ContainerDesignUtils.halfPadding,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.onSurface,
                          borderRadius: ContainerDesignUtils.allRadius,
                        ),
                        child: Row(
                          children: [
                            if (project != null)
                              Container(
                                padding: .all(2),
                                decoration: BoxDecoration(
                                  shape: .circle,
                                  color: ProjectColors.colors[project.colorId]
                                      .withValues(alpha: .5),
                                ),
                                child: Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    shape: .circle,
                                    color:
                                        ProjectColors.colors[project.colorId],
                                  ),
                                ),
                              ),
                            const SizedBox(width: 12),
                            Text(
                              project?.name ?? 'Add a project first',
                              style: TextUtils.paragraphBold(context),
                              maxLines: 1,
                              overflow: .ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  BlocSelector<TaskBloc, TaskState, bool>(
                    selector: (s) => s is TaskLoading,
                    builder: (context, isSubmitting) {
                      return Row(
                        children: [
                          CancelButton(
                            enable: !isSubmitting,
                            isCupertinoVersion: true,
                            onPressed: () => context.pop(),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: PrimaryButton(
                              title: 'Save',
                              enable: formState.canSubmit && !isSubmitting,
                              isLoading: isSubmitting,
                              onPressed: () =>
                                  formCubit.submitTaskForm(context),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
