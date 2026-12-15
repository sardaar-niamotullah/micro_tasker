import 'package:flutter_svg/svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:micro_tasker/core/constants/asset_paths.dart';
import 'package:micro_tasker/core/shared_files/cubits/navigation_cubit.dart';
import 'package:micro_tasker/features/settings/presentation/settings_bottom_sheet.dart';

class LiquidGlassNavBar extends StatelessWidget {
  const new({super.key});

  static const List<String> _tabs = [
    AssetPaths.keys,
    AssetPaths.projects,
    AssetPaths.gear,
  ];

  @override
  Widget build(BuildContext context) {
    final count = _tabs.length;
    final scheme = Theme.of(context).colorScheme;
    final selectedIndex = context.watch<NavigationCubit>().currentIndex;

    return Material(
      color: scheme.onSurface,
      borderRadius: .circular(100),
      clipBehavior: .antiAlias,
      child: Padding(
        padding: const .symmetric(horizontal: 16, vertical: 8),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final segmentWidth = constraints.maxWidth / count;

            return Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  left: segmentWidth * selectedIndex,
                  top: 0,
                  bottom: 0,
                  width: segmentWidth,
                  child: Container(
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: .circular(100),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (var index = 0; index < _tabs.length; index++)
                      Expanded(
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () {
                              if (index == 2) {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  useSafeArea: true,
                                  builder: (context) =>
                                      const SettingsBottomSheet(),
                                );
                                return;
                              }

                              context.read<NavigationCubit>().navigateTo(
                                NavigationTab.values[index],
                              );
                            },
                            child: _Label(
                              context: context,
                              iconPath: _tabs[index],
                              active: index == selectedIndex,
                              activeColor: scheme.primary,
                              inactiveColor: scheme.onTertiary.withValues(
                                alpha: .9,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({
    required this.iconPath,
    required this.active,
    required this.activeColor,
    required this.inactiveColor,
    required this.context,
  });

  final String iconPath;
  final bool active;
  final Color activeColor;
  final Color inactiveColor;
  final BuildContext context;

  @override
  Widget build(BuildContext ctx) {
    final targetColor = active ? activeColor : inactiveColor;

    return Padding(
      padding: const .symmetric(vertical: 6, horizontal: 12),
      child: AnimatedScale(
        scale: active ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutBack,
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: targetColor),
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          builder: (context, color, child) {
            return SvgPicture.asset(
              iconPath,
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(color ?? targetColor, .srcIn),
            );
          },
        ),
      ),
    );
  }
}
