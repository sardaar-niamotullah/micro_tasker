import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:micro_tasker/features/tasks/presentation/tasks_tab.dart';
import 'package:micro_tasker/core/shared_files/cubits/navigation_cubit.dart';
import 'package:micro_tasker/core/shared_files/widgets/main_bottom_nav_bar.dart';
import 'package:micro_tasker/features/projects/presentation/projects_tab.dart';

class MainScaffold extends StatefulWidget {
  const new({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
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
      key: _scaffoldKey,
      backgroundColor: scheme.onSurface,

      // ────────────────────────────────────────────────────────────
      // Bottom nav bar (small screens only)
      // ────────────────────────────────────────────────────────────
      bottomNavigationBar: MainBottomNavBar(),

      // ────────────────────────────────────────────────────────────
      // Body (rail on wide screens + tabs)
      // ────────────────────────────────────────────────────────────
      body: IndexedStack(index: currentIndex, children: _tabs),
    );
  }
}
