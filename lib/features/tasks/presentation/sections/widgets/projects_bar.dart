import 'package:material_ui/material_ui.dart';
import 'package:micro_tasker/core/utils/container_design_utils.dart';
import 'package:micro_tasker/core/utils/max_width_box.dart';
import 'package:micro_tasker/core/utils/text_utils.dart';
import 'package:tailwind_breakpoints/tailwind_breakpoints.dart';

class ProjectsBar extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SliverAppBar(
      pinned: false,
      floating: true,
      automaticallyImplyLeading: false,
      automaticallyImplyActions: false,
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      toolbarHeight: 47,
      expandedHeight: 47,
      flexibleSpace: FlexibleSpaceBar(
        background: MaxWidthBox(
          maxWidth: Breakpoints.lg,
          child: Container(
            margin: .symmetric(
              horizontal: context.md ? ContainerDesignUtils.margin : 0,
            ),
            padding: const .only(left: 16, right: 10, top: 8, bottom: 8),
            decoration: BoxDecoration(
              color: scheme.onSurface,
              borderRadius: context.md ? ContainerDesignUtils.allRadius : null,
            ),
            child: Align(
              alignment: .center,
              child: Row(
                crossAxisAlignment: .center,
                mainAxisAlignment: .spaceAround,
                children: [
                  Text('Projects 1', style: TextUtils.paragraphBold(context)),
                  Text('Projects 2', style: TextUtils.paragraphBold(context)),
                  Text('Projects 3', style: TextUtils.paragraphBold(context)),
                  Text('Projects 4', style: TextUtils.paragraphBold(context)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
