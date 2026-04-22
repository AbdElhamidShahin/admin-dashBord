import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/supabase_service.dart';
import '../utils/app_constants.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/cities/presentation/pages/cities_page.dart';
import '../../features/hotels/presentation/pages/hotels_page.dart';
import '../../features/rooms/presentation/pages/rooms_page.dart';
import '../../features/users/presentation/pages/users_page.dart';
import '../../features/bookings/presentation/pages/bookings_page.dart';
import '../../features/layout/main_layout.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: AppConstants.dashboardRoute,
  redirect: (context, state) {
    final isLoggedIn = SupabaseService.isAuthenticated;
    final isLoginRoute = state.matchedLocation == AppConstants.loginRoute;
    if (!isLoggedIn && !isLoginRoute) return AppConstants.loginRoute;
    if (isLoggedIn && isLoginRoute) return AppConstants.dashboardRoute;
    return null;
  },
  routes: [
    GoRoute(
      path: AppConstants.loginRoute,
      builder: (context, state) => const LoginPage(),
    ),
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) => MainLayout(child: child),
      routes: [
        GoRoute(
          path: AppConstants.dashboardRoute,
          builder: (context, state) => const DashboardPage(),
        ),
        GoRoute(
          path: AppConstants.usersRoute,
          builder: (context, state) => const UsersPage(),
        ),
        GoRoute(
          path: AppConstants.bookingsRoute,
          builder: (context, state) => const BookingsPage(),
        ),
        GoRoute(
          path: AppConstants.citiesRoute,
          builder: (context, state) => const CitiesPage(),
        ),
        GoRoute(
          path: AppConstants.hotelsRoute,
          builder: (context, state) => const HotelsPage(),
        ),
        GoRoute(
          path: AppConstants.roomsRoute,
          builder: (context, state) => const RoomsPage(),
        ),
      ],
    ),
  ],
);
