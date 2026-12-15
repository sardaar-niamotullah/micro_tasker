import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:micro_tasker/core/shared_files/widgets/bottom_nav_bar_icon.dart';
import 'package:micro_tasker/features/settings/presentation/settings_bottom_sheet.dart';
import 'package:tailwind_breakpoints/tailwind_breakpoints.dart';
import 'package:micro_tasker/core/constants/asset_paths.dart';
import 'package:micro_tasker/core/shared_files/cubits/navigation_cubit.dart';
import 'package:micro_tasker/core/utils/text_utils.dart';

class MainBottomNavBar extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tabIndex = context.watch<NavigationCubit>().currentIndex;
    final currentIndex = tabIndex;

    return Material(
      color: scheme.onSurface,
      elevation: 8,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: Breakpoints.lg + 160),
          child: Theme(
            data: Theme.of(context).copyWith(
              splashFactory: InkRipple.splashFactory,
              splashColor: scheme.primary.withValues(alpha: .01),
              highlightColor: Colors.transparent,
              hoverColor: Colors.transparent,
            ),
            child: BottomNavigationBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              // ────────────────────────────────────────────────────────────
              // Navigation logic
              // ────────────────────────────────────────────────────────────
              currentIndex: currentIndex,
              onTap: (index) {
                if (index == 2) {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    builder: (context) => const SettingsBottomSheet(),
                  );
                  return;
                }
                context.read<NavigationCubit>().navigateTo(
                  NavigationTab.values[index],
                );
              },
              type: .fixed,
              selectedItemColor: scheme.primary,
              unselectedItemColor: scheme.onTertiary,
              selectedLabelStyle: TextUtils.paragraphSmallBold(
                context,
                color: scheme.primaryContainer,
              ),
              unselectedLabelStyle: TextUtils.paragraphSmallBold(
                context,
                color: scheme.onTertiary,
              ),
              items: [
                BottomNavigationBarItem(
                  icon: BottomNavBarIcon(
                    iconPath: AssetPaths.keys,
                    isActive: currentIndex == 0,
                  ),
                  label: 'Tasks',
                ),
                BottomNavigationBarItem(
                  icon: BottomNavBarIcon(
                    iconPath: AssetPaths.projects,
                    isActive: currentIndex == 1,
                  ),
                  label: 'Projects',
                ),
                BottomNavigationBarItem(
                  icon: BottomNavBarIcon(
                    iconPath: AssetPaths.gear,
                    isActive: currentIndex == 2,
                  ),
                  label: 'Settings',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
