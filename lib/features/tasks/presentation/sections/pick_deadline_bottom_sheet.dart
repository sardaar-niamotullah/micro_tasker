import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:micro_tasker/core/shared_files/bottom_sheet/bottom_sheet_wrapper.dart';
import 'package:micro_tasker/core/shared_files/buttons/primary_button.dart';
import 'package:micro_tasker/core/utils/text_utils.dart';

class DeadlineSelectionResult {
  const new(this.deadline);

  final DateTime? deadline;
}

class PickDeadlineBottomSheet extends StatefulWidget {
  const new({super.key, this.deadline});

  /// The task's current deadline, null when it has none.
  final DateTime? deadline;

  @override
  State<PickDeadlineBottomSheet> createState() =>
      _PickDeadlineBottomSheetState();
}

class _PickDeadlineBottomSheetState extends State<PickDeadlineBottomSheet> {
  late DateTime selected;

  @override
  void initState() {
    super.initState();
    // Without a deadline the picker opens one hour from now.
    final inOneHour = DateTime.now().add(const Duration(hours: 1));
    selected =
        widget.deadline ??
        DateTime(
          inOneHour.year,
          inOneHour.month,
          inOneHour.day,
          inOneHour.hour,
          inOneHour.minute,
        );
  }

  @override
  Widget build(BuildContext context) {
    return BottomSheetWrapper(
      contents: [
        SizedBox(
          height: 180,
          child: CupertinoTheme(
            data: CupertinoThemeData(
              textTheme: CupertinoTextThemeData(
                dateTimePickerTextStyle: TextUtils.title3(context),
              ),
            ),
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.dateAndTime,
              initialDateTime: selected,
              onDateTimeChanged: (value) => selected = value,
            ),
          ),
        ),
        const SizedBox(height: 16),
        PrimaryButton(
          title: 'Done',
          onPressed: () => context.pop(DeadlineSelectionResult(selected)),
        ),
        if (widget.deadline != null)
          TextButton(
            onPressed: () => context.pop(const DeadlineSelectionResult(null)),
            child: const Text('Remove deadline'),
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}
