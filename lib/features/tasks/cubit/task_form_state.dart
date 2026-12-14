part of 'task_form_cubit.dart';

class TaskFormState extends Equatable {
  const new({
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

  TaskFormState copyWith({
    TaskModel? savedTask,
    String? selectedProjectId,
    DateTime? Function()? deadline,
    String? Function()? nameError,
    Set<String>? touched,
    bool? canSubmit,
    bool? hasChanges,
  }) {
    return TaskFormState(
      savedTask: savedTask ?? this.savedTask,
      selectedProjectId: selectedProjectId ?? this.selectedProjectId,
      deadline: deadline != null ? deadline() : this.deadline,
      nameError: nameError != null ? nameError() : this.nameError,
      touched: touched ?? this.touched,
      canSubmit: canSubmit ?? this.canSubmit,
      hasChanges: hasChanges ?? this.hasChanges,
    );
  }
}
