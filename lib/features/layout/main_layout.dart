import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/injection_container.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_constants.dart';
import '../auth/presentation/cubit/auth_cubit.dart';
import '../auth/presentation/cubit/auth_state.dart';

class MainLayout extends StatelessWidget {
  final Widget child;
  const MainLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AuthCubit>(),
      child: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthUnauthenticated) {
            context.go(AppConstants.loginRoute);
          }
        },
        child: Scaffold(
          backgroundColor: AppTheme.background,
          body: Row(
            children: [
              const _Sidebar(),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar();

  static const List<_NavItem> _navItems = [
    _NavItem(
      label: 'Dashboard',
      icon: Icons.dashboard_rounded,
      route: AppConstants.dashboardRoute,
      section: 'OVERVIEW',
    ),
    _NavItem(
      label: 'Users',
      icon: Icons.people_rounded,
      route: AppConstants.usersRoute,
      section: 'MANAGE',
    ),
    _NavItem(
      label: 'Bookings',
      icon: Icons.calendar_month_rounded,
      route: AppConstants.bookingsRoute,
    ),
    _NavItem(
      label: 'Cities',
      icon: Icons.location_city_rounded,
      route: AppConstants.citiesRoute,
      section: 'PROPERTIES',
    ),
    _NavItem(
      label: 'Hotels',
      icon: Icons.hotel_rounded,
      route: AppConstants.hotelsRoute,
    ),
    _NavItem(
      label: 'Rooms',
      icon: Icons.bed_rounded,
      route: AppConstants.roomsRoute,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;

    return Container(
      width: 240.w,
      color: AppTheme.sidebarBg,
      child: Column(
        children: [
          // Logo
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
            child: Row(
              children: [
                Container(
                  width: 36.w,
                  height: 36.w,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: AppTheme.primary.withOpacity(0.3)),
                  ),
                  child: Icon(Icons.hotel_rounded,
                      color: AppTheme.primary, size: 18.sp),
                ),
                SizedBox(width: 12.w),
                Text(
                  'HotelAdmin',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: AppTheme.divider, height: 1),
          SizedBox(height: 8.h),
          // Nav items with section labels
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _buildNavItems(location, context),
                ),
              ),
            ),
          ),
          const Divider(color: AppTheme.divider, height: 1),
          // Sign out
          Padding(
            padding: EdgeInsets.all(12.w),
            child: Builder(
              builder: (ctx) => _SidebarNavItem(
                item: const _NavItem(
                  label: 'Sign Out',
                  icon: Icons.logout_rounded,
                  route: '',
                ),
                isActive: false,
                onTap: () => ctx.read<AuthCubit>().signOut(),
                isDestructive: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildNavItems(String location, BuildContext context) {
    final widgets = <Widget>[];
    String? lastSection;

    for (final item in _navItems) {
      if (item.section != null && item.section != lastSection) {
        if (lastSection != null) widgets.add(SizedBox(height: 8.h));
        widgets.add(Padding(
          padding: EdgeInsets.only(left: 8.w, bottom: 6.h, top: 4.h),
          child: Text(
            item.section!,
            style: TextStyle(
              color: AppTheme.textMuted,
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
        ));
        lastSection = item.section;
      }
      final isActive = location == item.route;
      widgets.add(_SidebarNavItem(item: item, isActive: isActive));
    }
    return widgets;
  }
}

class _SidebarNavItem extends StatelessWidget {
  final _NavItem item;
  final bool isActive;
  final VoidCallback? onTap;
  final bool isDestructive;

  const _SidebarNavItem({
    required this.item,
    required this.isActive,
    this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive
        ? AppTheme.error
        : isActive
            ? AppTheme.primary
            : AppTheme.textSecondary;

    return Padding(
      padding: EdgeInsets.only(bottom: 4.h),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap ??
              () {
                if (item.route.isNotEmpty) context.go(item.route);
              },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding:
                EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: isActive ? AppTheme.sidebarSelected : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border:
                  isActive ? Border.all(color: AppTheme.cardBorder) : null,
            ),
            child: Row(
              children: [
                Icon(item.icon, color: color, size: 18.sp),
                SizedBox(width: 12.w),
                Text(
                  item.label,
                  style: TextStyle(
                    color: color,
                    fontSize: 14.sp,
                    fontWeight:
                        isActive ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                if (isActive) ...[
                  const Spacer(),
                  Container(
                    width: 6.w,
                    height: 6.w,
                    decoration: const BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  final String route;
  final String? section;
  const _NavItem(
      {required this.label,
      required this.icon,
      required this.route,
      this.section});
}
