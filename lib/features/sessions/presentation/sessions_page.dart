import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:micro_tasker/core/shared_files/enums/user_preference_enums.dart';
import 'package:micro_tasker/core/shared_files/widgets/action_page_icon.dart';
import 'package:micro_tasker/core/shared_files/widgets/stand_alone_page_outer_structure.dart';
import 'package:material_ui/material_ui.dart';
import 'package:micro_tasker/core/constants/asset_paths.dart';
import 'package:micro_tasker/core/utils/sliver_scroll_max_width_box.dart';
import 'package:micro_tasker/features/report/presentation/sections/sessions_section.dart';
import 'package:micro_tasker/features/sessions/bloc/session_bloc.dart';
import 'package:micro_tasker/features/sessions/presentation/widgets/sessions_filter_tile.dart';

class SessionsPage extends StatefulWidget {
  const new({super.key});

  @override
  State<SessionsPage> createState() => _SessionsPageState();
}

class _SessionsPageState extends State<SessionsPage> {
  late final _bloc = context.read<SessionBloc>();

  @override
  void initState() {
    super.initState();
    _bloc.add(FetchSessionsForPeriodRequested(PeriodRange.last5Days));
  }

  @override
  void dispose() {
    _bloc.add(SessionsCleared());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StandAlonePageOuterStructure(
      title: 'Sessions',
      actions: [ActionPageIcon(iconPath: AssetPaths.sessions)],
      horizontalPadding: 0,
      // ──────────────────────────────────────────────────────────
      // Body content.
      // ──────────────────────────────────────────────────────────
      content: SliverScrollMaxWidthBox(
        slivers: [
          const SessionsFilterTile(),
          SliverToBoxAdapter(child: const SizedBox(height: 4)),
          const SessionsSection(),
        ],
      ),
    );
  }
}
