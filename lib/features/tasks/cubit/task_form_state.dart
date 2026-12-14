part of 'task_form_cubit.dart';

class TaskFormState extends Equatable {
  const TaskFormState({
    this.savedTask,
    this.selectedProjectId,
    this.deadline,
    this.nameError,
    this.touched = const {},
    this.canSubmit = false,
    this.hasChanges = false,
  });

  final TaskModel? savedTask;
  final String? selectedProjectId;
  final DateTime? deadline;
  final String? nameError;
  final Set<String> touched;
  final bool canSubmit;
  final bool hasChanges;

  @override
  List<Object?> get props => [
    savedTask,
    selectedProjectId,
    deadline,
    nameError,
    touched,
    canSubmit,
    hasChanges,
  ];

  static const _unset = Object();

  TaskFormState copyWith({
    TaskModel? savedTask,
    String? selectedProjectId,
    Object? deadline = _unset,
    String? Function()? nameError,
    Set<String>? touched,
    bool? canSubmit,
    bool? hasChanges,
  }) {
    return TaskFormState(
      savedTask: savedTask ?? this.savedTask,
      selectedProjectId: selectedProjectId ?? this.selectedProjectId,
      deadline: identical(deadline, _unset)
          ? this.deadline
          : deadline as DateTime?,
      nameError: nameError != null ? nameError() : this.nameError,
      touched: touched ?? this.touched,
      canSubmit: canSubmit ?? this.canSubmit,
      hasChanges: hasChanges ?? this.hasChanges,
    );
  }
}
