import 'package:micro_tasker/core/shared_files/buttons/theme_color_switch_button.dart';
import 'package:micro_tasker/core/shared_files/cubits/user_preferences_cubit.dart';
import 'package:micro_tasker/core/shared_files/enums/user_preference_enums.dart';
import 'package:micro_tasker/core/theme/theme.dart';
import 'package:micro_tasker/core/utils/container_design_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ThemeColorSwitchButtonsTile extends StatelessWidget {
  const new({super.key});

  void _onThemeColorTap(
    BuildContext context, {
    required AppThemeColor themeColor,
  }) {
    context.read<UserPreferencesCubit>().setThemeColor(themeColor);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserPreferencesCubit, UserPreferencesState>(
      buildWhen: (a, b) => a.themeColor != b.themeColor,
      builder: (context, preferences) {
        return Container(
          height: 30,
          width: 148,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.onSurface,
            borderRadius: ContainerDesignUtils.allRadius,
          ),
          child: Row(
            mainAxisAlignment: .spaceAround,
            children: [
              ThemeColorSwitchButton(
                themeColor: AppTheme.greenBright,
                isActive: preferences.themeColor == AppThemeColor.green,
                onTap: () =>
                    _onThemeColorTap(context, themeColor: AppThemeColor.green),
              ),
              ThemeColorSwitchButton(
                themeColor: AppTheme.purpleBright,
                isActive: preferences.themeColor == AppThemeColor.purple,
                onTap: () =>
                    _onThemeColorTap(context, themeColor: AppThemeColor.purple),
              ),
              ThemeColorSwitchButton(
                themeColor: AppTheme.pinkBright,
                isActive: preferences.themeColor == AppThemeColor.pink,
                onTap: () =>
                    _onThemeColorTap(context, themeColor: AppThemeColor.pink),
              ),
              ThemeColorSwitchButton(
                themeColor: AppTheme.blueBright,
                isActive: preferences.themeColor == AppThemeColor.blue,
                onTap: () =>
                    _onThemeColorTap(context, themeColor: AppThemeColor.blue),
              ),
            ],
          ),
        );
      },
    );
  }
}
