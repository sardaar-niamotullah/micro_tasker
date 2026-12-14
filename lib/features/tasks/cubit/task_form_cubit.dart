import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:micro_tasker/core/shared_files/validators/form_validators.dart';
import 'package:micro_tasker/features/tasks/bloc/task_bloc.dart';
import 'package:micro_tasker/features/tasks/data/models/task_model.dart';

part 'task_form_state.dart';

class TaskFormCubit extends Cubit<TaskFormState> {
  new() : super(const TaskFormState()) {
    nameController.addListener(() => _onChanged('name'));
  }
  final nameController = TextEditingController();

  @override
  Future<void> close() {
    nameController.dispose();
    return super.close();
  }

  void _onChanged(String field) => emit(
    _validateFormState(state.copyWith(touched: {...state.touched, field})),
  );

  // ─────────────────────────────────────────────────────────
  // Project and deadline selection
  // ─────────────────────────────────────────────────────────
  void selectProject(String projectId) =>
      emit(_validateFormState(state.copyWith(selectedProjectId: projectId)));

  /// A null [deadline] removes the deadline.
  void selectDeadline(DateTime? deadline) =>
      emit(_validateFormState(state.copyWith(deadline: () => deadline)));

  /// Call once when opening the dialog for a brand-new task, so a project
  /// is preselected before the user touches anything. The deadline starts empty.
  void initializeNewTask(String? projectId) =>
      emit(_validateFormState(TaskFormState(selectedProjectId: projectId)));

  // ─────────────────────────────────────────────────────────
  // Submit
  // ─────────────────────────────────────────────────────────
  bool submitTaskForm(BuildContext context) {
    final validated = _validateFormState(
      state.copyWith(touched: const {'name'}),
    );
    emit(validated);
    if (!validated.canSubmit) return false;

    final name = nameController.text.trim();
    final projectId = validated.selectedProjectId!;
    final deadline = validated.deadline;
    final savedTask = validated.savedTask;
    final bloc = context.read<TaskBloc>();

    if (savedTask == null) {
      bloc.add(
        CreateTasksRequested(
          projectId: projectId,
          name: name,
          deadline: deadline,
        ),
      );
    } else {
      bloc.add(
        UpdateTasksRequested(
          savedTask.copyWith(
            name: name,
            projectId: projectId,
            deadline: () => deadline,
          ),
        ),
      );
    }
    return true;
  }

  // ─────────────────────────────────────────────────────────
  // Populate form from an existing task
  // ─────────────────────────────────────────────────────────
  void populate(TaskModel task) {
    nameController.text = task.name;
    emit(
      _validateFormState(
        TaskFormState(
          savedTask: task,
          selectedProjectId: task.projectId,
          deadline: task.deadline,
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────
  // Validation
  // ─────────────────────────────────────────────────────────
  TaskFormState _validateFormState(TaskFormState s) {
    final name = nameController.text.trim();

    final next = s.copyWith(
      nameError: () => s.touched.contains('name')
          ? FormValidators.validateTaskName(name)
          : null,
    );

    final savedTask = next.savedTask;
    final hasChanges = savedTask == null
        ? name.isNotEmpty
        : name != savedTask.name ||
              next.selectedProjectId != savedTask.projectId ||
              next.deadline != savedTask.deadline;

    final isValid =
        FormValidators.validateTaskName(name) == null &&
        next.selectedProjectId != null;

    return next.copyWith(
      hasChanges: hasChanges,
      canSubmit: hasChanges && isValid,
    );
  }
}
