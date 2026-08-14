import 'package:ganiea/core/route/app_routes.dart';
import 'package:ganiea/core/route/routes_name.dart';
import 'package:ganiea/feature/presentetion/login.dart';
import 'package:go_router/go_router.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.onboarding,

  routes: [
    GoRoute(
      path: AppRoutes.onboarding,
      name: RoutesName.onboarding,
      builder: (context, state) => Login(),
    ),
    GoRoute(
      path: AppRoutes.login,
      name: RoutesName.login,
      builder: (context, state) => Login(),
    ),
  ],
);
