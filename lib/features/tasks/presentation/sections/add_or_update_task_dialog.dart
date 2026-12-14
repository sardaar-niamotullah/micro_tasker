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
import 'package:micro_tasker/features/tasks/cubit/task_form_cubit.dart';
import 'package:micro_tasker/features/tasks/data/models/task_model.dart';
import 'package:micro_tasker/features/tasks/presentation/sections/pick_deadline_bottom_sheet.dart';
import 'package:micro_tasker/features/tasks/presentation/sections/pick_project_bottom_sheet.dart';

class AddOrUpdateTaskDialog extends StatelessWidget {
  const new({super.key, this.task});

  final TaskModel? task;

  @override
  Widget build(BuildContext context) {
    final projects = context.read<ProjectBloc>().projects;

    return BlocProvider(
      create: (_) {
        final cubit = TaskFormCubit();
        if (task != null) {
          cubit.populate(task!);
        } else {
          cubit.initializeNewTask(projects.firstOrNull?.id);
        }
        return cubit;
      },
      child: BlocListener<TaskBloc, TaskState>(
        listenWhen: (previous, current) =>
            current is TaskLoaded && (current.isCreated || current.isUpdated),
        listener: (context, state) => context.pop(),
        child: DialogBoxWrapper(
          title: task == null ? 'Add task' : 'Update task',
          iconPath: AssetPaths.penLine,
          content: BlocBuilder<TaskFormCubit, TaskFormState>(
            builder: (context, formState) {
              final formCubit = context.read<TaskFormCubit>();
              final scheme = Theme.of(context).colorScheme;
              final l10n = MaterialLocalizations.of(context);
              final deadline = formState.deadline;
              final project = projects
                  .where((p) => p.id == formState.selectedProjectId)
                  .firstOrNull;
              final tileShape = RoundedRectangleBorder(
                borderRadius: ContainerDesignUtils.allRadius,
              );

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
                    prefixIconPath: AssetPaths.penLine,
                    controller: formCubit.nameController,
                    errorText: formState.nameError,
                  ),
                  const SizedBox(height: 16),
                  Text('Project', style: TextUtils.title3(context)),
                  const SizedBox(height: 12),
                  ListTile(
                    tileColor: scheme.onSurface,
                    shape: tileShape,
                    leading: project == null
                        ? null
                        : Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              shape: .circle,
                              color: ProjectColors.colors[project.colorId],
                            ),
                          ),
                    title: Text(
                      project?.name ?? 'Add a project first',
                      style: TextUtils.paragraphBold(context),
                      maxLines: 1,
                      overflow: .ellipsis,
                    ),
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
                  ),
                  const SizedBox(height: 16),
                  Text('Deadline', style: TextUtils.title3(context)),
                  const SizedBox(height: 12),
                  ListTile(
                    tileColor: scheme.onSurface,
                    shape: tileShape,
                    title: Text(
                      deadline == null
                          ? 'No deadline'
                          : '${l10n.formatMediumDate(deadline)}, '
                                '${l10n.formatTimeOfDay(TimeOfDay.fromDateTime(deadline))}',
                      style: TextUtils.paragraphBold(context),
                    ),
                    onTap: () async {
                      final result =
                          await showModalBottomSheet<DeadlineSelectionResult>(
                            context: context,
                            builder: (_) =>
                                PickDeadlineBottomSheet(deadline: deadline),
                          );
                      if (result != null) {
                        formCubit.selectDeadline(result.deadline);
                      }
                    },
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
