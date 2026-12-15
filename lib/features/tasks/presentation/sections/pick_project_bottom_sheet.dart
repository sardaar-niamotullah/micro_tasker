import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:micro_tasker/core/constants/project_colors.dart';
import 'package:micro_tasker/core/shared_files/bottom_sheet/bottom_sheet_wrapper.dart';
import 'package:micro_tasker/core/shared_files/buttons/cancel_button.dart';
import 'package:micro_tasker/core/shared_files/buttons/primary_button.dart';
import 'package:micro_tasker/core/utils/text_utils.dart';
import 'package:micro_tasker/features/projects/data/models/project_model.dart';

class PickProjectBottomSheet extends StatefulWidget {
  const new({super.key, required this.projects, this.selectedProjectId});

  final List<ProjectModel> projects;
  final String? selectedProjectId;

  @override
  State<PickProjectBottomSheet> createState() => _PickProjectBottomSheetState();
}

class _PickProjectBottomSheetState extends State<PickProjectBottomSheet> {
  late int selectedIndex;
  late final FixedExtentScrollController controller;

  @override
  void initState() {
    super.initState();
    final index = widget.projects.indexWhere(
      (p) => p.id == widget.selectedProjectId,
    );
    selectedIndex = index == -1 ? 0 : index;
    controller = FixedExtentScrollController(initialItem: selectedIndex);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ProjectColors.colors;

    return BottomSheetWrapper(
      contents: [
        SizedBox(
          height: 180,
          child: CupertinoTheme(
            data: CupertinoThemeData(
              textTheme: CupertinoTextThemeData(
                pickerTextStyle: TextUtils.title1(context),
              ),
            ),
            child: CupertinoPicker(
              scrollController: controller,
              looping: widget.projects.length > 3,
              itemExtent: 40,
              onSelectedItemChanged: (index) => selectedIndex = index,
              children: [
                for (final p in widget.projects)
                  Row(
                    children: [
                      const SizedBox(width: 64),
                      Container(
                        padding: .all(2),
                        decoration: BoxDecoration(
                          shape: .circle,
                          color: colors[p.colorId].withValues(alpha: .5),
                        ),
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            shape: .circle,
                            color: colors[p.colorId],
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        p.name,
                        style: TextUtils.title3(context),
                        textAlign: .right,
                        maxLines: 1,
                        overflow: .ellipsis,
                      ),
                      const SizedBox(width: 64),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: CancelButton(
                enable: true,
                isCupertinoVersion: true,
                onPressed: () => context.pop(),
              ),
            ),
            Expanded(
              flex: 3,
              child: PrimaryButton(
                title: 'Done',
                onPressed: () => context.pop(widget.projects[selectedIndex]),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
