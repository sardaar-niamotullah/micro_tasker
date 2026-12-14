import 'package:material_ui/material_ui.dart';
import 'package:micro_tasker/core/theme/theme.dart';
import 'package:micro_tasker/core/utils/text_utils.dart';

class AppDrawerButton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {},
        borderRadius: .circular(4),
        mouseCursor: SystemMouseCursors.click,
        child: Row(
          mainAxisSize: .min,
          crossAxisAlignment: .center,
          children: [
            const SizedBox(width: 4),
            Text(
              'µTasker',
              style: TextUtils.title1Normal(context, color: AppTheme.white),
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}
