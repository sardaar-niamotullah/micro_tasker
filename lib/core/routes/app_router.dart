import 'package:go_router/go_router.dart';
import 'package:micro_tasker/core/routes/route_names.dart';
import 'package:micro_tasker/features/main_scaffold.dart';

final GoRouter router = _buildRouter();

GoRouter _buildRouter() {
  return GoRouter(
    debugLogDiagnostics: false,
    initialLocation: RouteNames.home,
    routes: [
      GoRoute(
        path: RouteNames.home,
        builder: (context, state) => const MainScaffold(),
      ),
    ],
  );
}
