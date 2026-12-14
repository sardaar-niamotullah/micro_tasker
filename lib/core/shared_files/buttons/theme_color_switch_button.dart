import 'package:flutter_svg/svg.dart';
import 'package:micro_tasker/core/constants/asset_paths.dart';
import 'package:material_ui/material_ui.dart';
import 'package:micro_tasker/core/theme/theme.dart';

class ThemeColorSwitchButton extends StatelessWidget {
  const new({
    super.key,
    required this.themeColor,
    required this.onTap,
    this.isActive = false,
  });

  final Color themeColor;
  final VoidCallback onTap;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        mouseCursor: SystemMouseCursors.click,
        child: Ink(
          height: 22,
          width: 22,
          decoration: BoxDecoration(color: themeColor, shape: .circle),
          child: Center(
            child: SvgPicture.asset(
              height: 12,
              AssetPaths.doneOutline,
              colorFilter: .mode(
                AppTheme.white.withValues(alpha: isActive ? 1 : 0),
                .srcIn,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
