import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:admin_dashboard/core/services/injection_container.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';
import 'package:admin_dashboard/core/utils/app_constants.dart';
import 'package:admin_dashboard/features/auth/logic/auth_cubit.dart';
import 'package:admin_dashboard/features/auth/logic/auth_state.dart';

class MainLayout extends StatefulWidget {
  final Widget child;
  const MainLayout({super.key, required this.child});
  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  bool _sidebarCollapsed = false;

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.of(context).size.width < 900;

    return BlocProvider(
      create: (_) => sl<AuthCubit>(),
      child: BlocListener<AuthCubit, AuthState>(
        listener: (ctx, state) {
          if (state is AuthUnauthenticated) ctx.go(AppConstants.loginRoute);
        },
        child: Scaffold(
          backgroundColor: AppTheme.background,
          // Mobile: drawer-based sidebar
          drawer: isNarrow ? Drawer(
            backgroundColor: AppTheme.sidebarBg,
            child: _Sidebar(collapsed: false, onToggle: () {}),
          ) : null,
          body: Row(children: [
            // Desktop: persistent sidebar
            if (!isNarrow)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: _sidebarCollapsed ? 64.w : 240.w,
                child: _Sidebar(
                  collapsed: _sidebarCollapsed,
                  onToggle: () => setState(() => _sidebarCollapsed = !_sidebarCollapsed),
                ),
              ),
            Expanded(
              child: Column(children: [
                // Top bar on mobile with hamburger
                if (isNarrow)
                  _MobileTopBar(),
                Expanded(child: widget.child),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _MobileTopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      color: AppTheme.sidebarBg,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(children: [
        IconButton(
          icon: const Icon(Icons.menu_rounded, color: AppTheme.textSecondary),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
        const SizedBox(width: 8),
        Container(
          width: 28, height: 28,
          decoration: BoxDecoration(
            color: AppTheme.primary.withOpacity(0.15),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Icon(Icons.hotel_rounded, color: AppTheme.primary, size: 16),
        ),
        const SizedBox(width: 10),
        Text('HotelAdmin', style: TextStyle(
          color: AppTheme.textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

class _Sidebar extends StatelessWidget {
  final bool collapsed;
  final VoidCallback onToggle;
  const _Sidebar({required this.collapsed, required this.onToggle});

  static const _items = [
    _NavItem(label: 'لوحة التحكم', icon: Icons.dashboard_rounded, route: AppConstants.dashboardRoute, section: 'نظرة عامة'),
    _NavItem(label: 'المستخدمون', icon: Icons.people_rounded, route: AppConstants.usersRoute, section: 'إدارة'),
    _NavItem(label: 'الحجوزات', icon: Icons.calendar_month_rounded, route: AppConstants.bookingsRoute),
    _NavItem(label: 'المدن', icon: Icons.location_city_rounded, route: AppConstants.citiesRoute, section: 'العقارات'),
    _NavItem(label: 'الفنادق', icon: Icons.hotel_rounded, route: AppConstants.hotelsRoute),
    _NavItem(label: 'الغرف', icon: Icons.bed_rounded, route: AppConstants.roomsRoute),
  ];

  @override
  Widget build(BuildContext context) {
    final loc = GoRouterState.of(context).matchedLocation;
    return Container(
      color: AppTheme.sidebarBg,
      child: Column(children: [
        // Logo row
        Container(
          height: 64,
          padding: EdgeInsets.symmetric(horizontal: collapsed ? 14.w : 20.w),
          child: Row(children: [
            Container(
              width: 32.w, height: 32.w,
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
              ),
              child: Icon(Icons.hotel_rounded, color: AppTheme.primary, size: 16.sp),
            ),
            if (!collapsed) ...[
              SizedBox(width: 10.w),
              Expanded(child: Text('HotelAdmin', style: TextStyle(
                color: AppTheme.textPrimary, fontSize: 15.sp, fontWeight: FontWeight.w700))),
              InkWell(
                onTap: onToggle,
                borderRadius: BorderRadius.circular(6),
                child: Icon(Icons.chevron_left_rounded, color: AppTheme.textMuted, size: 18.sp),
              ),
            ] else ...[
              Spacer(),
              InkWell(
                onTap: onToggle,
                borderRadius: BorderRadius.circular(6),
                child: Icon(Icons.chevron_right_rounded, color: AppTheme.textMuted, size: 18.sp),
              ),
            ],
          ]),
        ),
        const Divider(color: AppTheme.divider, height: 1),
        SizedBox(height: 8.h),
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: _buildItems(loc, context)),
            ),
          ),
        ),
        const Divider(color: AppTheme.divider, height: 1),
        Padding(
          padding: EdgeInsets.all(10.w),
          child: Builder(builder: (ctx) => _NavTile(
            item: const _NavItem(label: 'تسجيل الخروج', icon: Icons.logout_rounded, route: ''),
            isActive: false, collapsed: collapsed,
            onTap: () => ctx.read<AuthCubit>().signOut(),
            isDestructive: true,
          )),
        ),
      ]),
    );
  }

  List<Widget> _buildItems(String loc, BuildContext ctx) {
    final widgets = <Widget>[];
    String? lastSection;
    for (final item in _items) {
      if (item.section != null && item.section != lastSection) {
        if (!collapsed) {
          if (lastSection != null) widgets.add(SizedBox(height: 6.h));
          widgets.add(Padding(
            padding: EdgeInsets.only(left: 8.w, bottom: 4.h, top: 4.h),
            child: Text(item.section!, style: TextStyle(
              color: AppTheme.textMuted, fontSize: 9.sp,
              fontWeight: FontWeight.w600, letterSpacing: 1.0)),
          ));
        }
        lastSection = item.section;
      }
      widgets.add(_NavTile(
        item: item, isActive: loc == item.route,
        collapsed: collapsed,
      ));
    }
    return widgets;
  }
}

class _NavTile extends StatelessWidget {
  final _NavItem item;
  final bool isActive, collapsed, isDestructive;
  final VoidCallback? onTap;

  const _NavTile({
    required this.item, required this.isActive, required this.collapsed,
    this.onTap, this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppTheme.error
        : isActive ? AppTheme.primary : AppTheme.textSecondary;

    Widget tile = AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      margin: EdgeInsets.only(bottom: 3.h),
      padding: EdgeInsets.symmetric(
        horizontal: collapsed ? 14.w : 11.w,
        vertical: 9.h,
      ),
      decoration: BoxDecoration(
        color: isActive ? AppTheme.sidebarSelected : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: isActive ? Border.all(color: AppTheme.primary.withOpacity(0.25)) : null,
      ),
      child: collapsed
          ? Icon(item.icon, color: color, size: 18.sp)
          : Row(children: [
              Icon(item.icon, color: color, size: 17.sp),
              SizedBox(width: 11.w),
              Expanded(child: Text(item.label, style: TextStyle(
                color: color, fontSize: 13.sp,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400),
                overflow: TextOverflow.ellipsis)),
              if (isActive)
                Container(width: 6.w, height: 6.w,
                    decoration: BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle)),
            ]),
    );

    if (collapsed) {
      tile = Tooltip(message: item.label, preferBelow: false, child: tile);
    }

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap ?? () { if (item.route.isNotEmpty) context.go(item.route); },
        child: tile,
      ),
    );
  }
}

class _NavItem {
  final String label, route;
  final IconData icon;
  final String? section;
  const _NavItem({required this.label, required this.icon, required this.route, this.section});
}
