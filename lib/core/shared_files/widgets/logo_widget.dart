import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:micro_tasker/core/constants/asset_paths.dart';
import 'package:micro_tasker/core/theme/theme.dart';
import 'package:micro_tasker/core/utils/text_utils.dart';

class LogoWidget extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: .none,
      children: [
        Center(child: SvgPicture.asset(AssetPaths.logoOriginal, height: 128)),
        Positioned(
          left: 0,
          right: 0,
          bottom: -36,
          child: Text(
            'µTasker',
            style: TextUtils.title1(
              context,
              color: AppTheme.white,
            ).copyWith(fontSize: 34),
            textAlign: .center,
          ),
        ),
      ],
    );
  }
}
