import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:micro_tasker/core/constants/asset_paths.dart';
import 'package:micro_tasker/core/shared_files/buttons/action_button.dart';
import 'package:micro_tasker/core/shared_files/widgets/delete_dialog.dart';
import 'package:micro_tasker/features/tasks/bloc/task_bloc.dart';
import 'package:micro_tasker/features/tasks/data/models/task_model.dart';

class TaskDeleteButton extends StatelessWidget {
  const new({super.key, required this.task});
  final TaskModel task;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ActionButton(
      iconColor: scheme.error,
      iconPath: AssetPaths.delete,
      backgroundColor: scheme.error.withValues(alpha: .1),
      onTap: () => showDialog(
        context: context,
        builder: (_) => BlocConsumer<TaskBloc, TaskState>(
          listener: (context, state) {
            if (state is TaskLoaded || state is TaskFailure) {
              context.pop();
            }
          },
          builder: (context, state) {
            return DeleteDialog(
              isLoading: state is TaskLoading,
              onDeleteTap: () =>
                  context.read<TaskBloc>().add(DeleteTasksRequested(task)),
              message: 'This action cannot be undone.',
            );
          },
        ),
      ),
    );
  }
}
