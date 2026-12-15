import 'package:flutter_svg/svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:micro_tasker/core/constants/asset_paths.dart';
import 'package:micro_tasker/core/theme/theme.dart';

class CreateNewButton extends StatelessWidget {
  const new({super.key, required this.dialog});

  final Widget dialog;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          showDialog(context: context, builder: (_) => dialog);
        },
        mouseCursor: SystemMouseCursors.click,
        customBorder: CircleBorder(),
        child: Ink(
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: .topLeft,
              end: .bottomRight,
              colors: [scheme.primaryContainer, scheme.primary],
            ),
            shape: .circle,
          ),
          child: Center(
            child: SvgPicture.asset(
              height: 36,
              width: 36,
              AssetPaths.add,
              colorFilter: .mode(AppTheme.white, .srcIn),
            ),
          ),
        ),
      ),
    );
  }
}
