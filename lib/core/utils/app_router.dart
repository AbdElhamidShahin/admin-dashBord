import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:admin_dashboard/core/services/supabase_service.dart';
import 'package:admin_dashboard/core/utils/app_constants.dart';
import 'package:admin_dashboard/features/auth/ui/screens/login_screen.dart';
import 'package:admin_dashboard/features/dashboard/ui/screens/dashboard_screen.dart';
import 'package:admin_dashboard/features/cities/ui/screens/cities_screen.dart';
import 'package:admin_dashboard/features/hotels/ui/screens/hotels_screen.dart';
import 'package:admin_dashboard/features/rooms/ui/screens/rooms_screen.dart';
import 'package:admin_dashboard/features/users/ui/screens/users_screen.dart';
import 'package:admin_dashboard/features/bookings/ui/screens/bookings_screen.dart';
import 'package:admin_dashboard/features/layout/ui/main_layout.dart';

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
