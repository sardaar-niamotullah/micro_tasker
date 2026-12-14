import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:micro_tasker/core/constants/asset_paths.dart';
import 'package:micro_tasker/core/constants/project_colors.dart';
import 'package:micro_tasker/core/shared_files/buttons/cancel_button.dart';
import 'package:micro_tasker/core/shared_files/buttons/primary_button.dart';
import 'package:micro_tasker/core/shared_files/widgets/common_text_input.dart';
import 'package:micro_tasker/core/shared_files/widgets/dialog_box_wrapper.dart';
import 'package:micro_tasker/core/utils/text_utils.dart';
import 'package:micro_tasker/features/projects/bloc/project_bloc.dart';
import 'package:micro_tasker/features/tasks/bloc/task_bloc.dart';
import 'package:micro_tasker/features/tasks/cubit/task_form_cubit.dart';
import 'package:micro_tasker/features/tasks/data/models/task_model.dart';

class AddOrUpdateTaskDialog extends StatelessWidget {
  const new({super.key, this.task});

  final TaskModel? task;

  @override
  Widget build(BuildContext context) {
    final projects = context.read<ProjectBloc>().projects;
    final colors = ProjectColors.colors;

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
              final l10n = MaterialLocalizations.of(context);
              final deadline = formState.deadline!;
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
                  DropdownMenu<String>(
                    expandedInsets: EdgeInsets.zero,
                    label: const Text('Project'),
                    hintText: projects.isEmpty ? 'Add a project first' : null,
                    initialSelection: formState.selectedProjectId,
                    onSelected: (id) {
                      if (id != null) formCubit.selectProject(id);
                    },
                    dropdownMenuEntries: [
                      for (final p in projects)
                        DropdownMenuEntry(
                          value: p.id,
                          label: p.name,
                          leadingIcon: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              shape: .circle,
                              color: colors[p.colorId],
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Deadline', style: TextUtils.title3(context)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: deadline,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked == null) return;
                            formCubit.selectDeadline(
                              DateTime(
                                picked.year,
                                picked.month,
                                picked.day,
                                deadline.hour,
                                deadline.minute,
                              ),
                            );
                          },
                          child: Text(l10n.formatMediumDate(deadline)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.fromDateTime(deadline),
                            );
                            if (picked == null) return;
                            formCubit.selectDeadline(
                              DateTime(
                                deadline.year,
                                deadline.month,
                                deadline.day,
                                picked.hour,
                                picked.minute,
                              ),
                            );
                          },
                          child: Text(
                            l10n.formatTimeOfDay(
                              TimeOfDay.fromDateTime(deadline),
                            ),
                          ),
                        ),
                      ),
                    ],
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
