import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:micro_tasker/features/tasks/presentation/tasks_tab.dart';
import 'package:micro_tasker/core/shared_files/cubits/navigation_cubit.dart';
import 'package:micro_tasker/core/shared_files/widgets/liquid_glass_nav_bar.dart';
import 'package:micro_tasker/features/projects/presentation/projects_tab.dart';
import 'package:tailwind_breakpoints/tailwind_breakpoints.dart';

class MainScaffold extends StatefulWidget {
  const new({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  late final List<Widget> _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = [TasksTab(), ProjectsTab()];
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = context.watch<NavigationCubit>().currentIndex;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.onSurface,
      body: Stack(
        children: [
          IndexedStack(index: currentIndex, children: _tabs),

          Positioned.fill(
            child: Align(
              alignment: .bottomCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: Breakpoints.lg),
                child: Align(
                  alignment: .bottomRight,
                  child: Padding(
                    padding: const .only(right: 16, left: 16, bottom: 24),
                    child: const LiquidGlassNavBar(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
