import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:admin_dashboard/core/services/injection_container.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';
import 'package:admin_dashboard/core/utils/app_constants.dart';
import 'package:admin_dashboard/features/auth/logic/cubit/auth_cubit.dart';
import 'package:admin_dashboard/features/auth/logic/cubit/auth_state.dart';

// ═══════════════════════════════════════════════════════════════════════════════
//  STAYLY MAIN LAYOUT
// ═══════════════════════════════════════════════════════════════════════════════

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
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 900;

    return BlocProvider(
      create: (_) => sl<AuthCubit>(),
      child: BlocListener<AuthCubit, AuthState>(
        listener: (ctx, state) {
          if (state is AuthUnauthenticated) ctx.go(AppConstants.loginRoute);
        },
        child: Scaffold(
          backgroundColor: AppTheme.background,
          drawer: isMobile
              ? Drawer(
                  backgroundColor: AppTheme.sidebarBg,
                  child: _Sidebar(collapsed: false, onToggle: () {}),
                )
              : null,
          body: Container(
            decoration: const BoxDecoration(
              gradient: AppTheme.backgroundGradient,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Desktop Sidebar ────────────────────────────────────────
                if (!isMobile)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    width: _sidebarCollapsed ? 64 : 240,
                    child: _Sidebar(
                      collapsed: _sidebarCollapsed,
                      onToggle: () => setState(
                        () => _sidebarCollapsed = !_sidebarCollapsed,
                      ),
                    ),
                  ),
                // ── Main Column ────────────────────────────────────────────
                Expanded(
                  child: Column(
                    children: [
                      _TopBar(
                        isMobile: isMobile,
                        onDesktopToggle: isMobile
                            ? null
                            : () => setState(
                                () => _sidebarCollapsed = !_sidebarCollapsed,
                              ),
                      ),
                      Expanded(child: widget.child),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Top Bar ───────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final bool isMobile;
  final VoidCallback? onDesktopToggle;
  const _TopBar({required this.isMobile, this.onDesktopToggle});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: const Color(0xCCFCFAF8), // 80% opacity
        border: const Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 10),
      child: Row(
        children: [
          // Sidebar trigger
          _IconBtn(
            icon: Icons.menu_rounded,
            onTap: isMobile
                ? () => Scaffold.of(context).openDrawer()
                : onDesktopToggle,
          ),
          // Separator (desktop only)
          if (!isMobile) ...[
            const SizedBox(width: 16),
            Container(width: 1, height: 24, color: AppTheme.border),
            const SizedBox(width: 16),
            // Search field
            _SearchBar(),
          ],
          const Spacer(),
          // Notification bell
          _NotificationBtn(),
          const SizedBox(width: 8),
          // User avatar chip
          _UserChip(isMobile: isMobile),
          SizedBox(height: 12.h),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      height: 36,
      decoration: BoxDecoration(
        color: AppTheme.backgroundAlt.withOpacity(0.6),
        border: Border.all(color: AppTheme.border.withOpacity(0.7)),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          const SizedBox(width: 10),
          Icon(Icons.search_rounded, size: 18.sp, color: AppTheme.textMuted),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: TextField(
                textAlign: TextAlign.right,
                style: TextStyle(fontSize: 12.sp, color: AppTheme.textPrimary),
                decoration: InputDecoration(
                  hintText: '  بحث في الفنادق والمدن...  ',
                  hintTextDirection: TextDirection.rtl,
                  hintStyle: TextStyle(
                    color: AppTheme.textMuted.withOpacity(0.7),
                    fontSize: 12.sp,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationBtn extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppTheme.card,
            border: Border.all(color: AppTheme.border),
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          ),
          child: const Icon(
            Icons.notifications_outlined,
            size: 16,
            color: AppTheme.textMuted,
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppTheme.accent,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}

class _UserChip extends StatelessWidget {
  final bool isMobile;
  const _UserChip({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(

        decoration: BoxDecoration(
          color: AppTheme.card,
          border: Border.all(color: AppTheme.border),
          borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 12,
              backgroundColor: AppTheme.primary.withOpacity(0.15),
              child:  Text(
                'A',
                style: TextStyle(
                  color: AppTheme.primary,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (!isMobile) ...[
               SizedBox(width: 10.w),
               Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Admin',
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 10.sp),
                  ),
                  Text(
                    'Abdo shahin',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _IconBtn({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(icon, color: AppTheme.textMuted, size: 22),
    );
  }
}

// ─── Sidebar ───────────────────────────────────────────────────────────────────

class _Sidebar extends StatelessWidget {
  final bool collapsed;
  final VoidCallback onToggle;
  const _Sidebar({required this.collapsed, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: double.infinity,
      decoration: const BoxDecoration(
        color: AppTheme.sidebarBg,
        border: Border(right: BorderSide(color: AppTheme.sidebarBorder)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Logo / Brand ─────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppTheme.sidebarBorder)),
            ),
            child: Row(
              children: [
                // Logo mark
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                    boxShadow: AppTheme.shadowGlow,
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: AppTheme.textOnPrimary,
                    size: 16,
                  ),
                ),
                if (!collapsed) ...[
                   SizedBox(width: 10.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                       Text(
                        'AQUA',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w400,
                          fontFamily: 'Merriweather',
                          letterSpacing: -0.3,
                        ),
                      ),
                      const Text(
                        'HOTEL ADMIN',
                        style: TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 10,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── MANAGE group ─────────────────────────────────────
                  if (!collapsed) _GroupLabel('MANAGE'),
                  _NavItem(
                    icon: Icons.grid_view_rounded,
                    label: 'Overview',
                    route: AppConstants.dashboardRoute,
                    collapsed: collapsed,
                  ),
                  _NavItem(
                    icon: Icons.location_city_rounded,
                    label: 'Cities',
                    route: AppConstants.citiesRoute,
                    collapsed: collapsed,
                  ),
                  _NavItem(
                    icon: Icons.hotel_rounded,
                    label: 'Hotels',
                    route: AppConstants.hotelsRoute,
                    collapsed: collapsed,
                  ),
                  _NavItem(
                    icon: Icons.bed_rounded,
                    label: 'Rooms',
                    route: AppConstants.roomsRoute,
                    collapsed: collapsed,
                  ),

                  // ── OPERATIONS group ─────────────────────────────────
                  const SizedBox(height: 16),
                  if (!collapsed) _GroupLabel('OPERATIONS'),
                  _NavItem(
                    icon: Icons.receipt_long_rounded,
                    label: 'Bookings',
                    route: AppConstants.bookingsRoute,
                    collapsed: collapsed,
                  ),
                  _NavItem(
                    icon: Icons.people_outline_rounded,
                    label: 'Guests',
                    route: AppConstants.usersRoute,
                    collapsed: collapsed,
                  ),
                  _NavItem(
                    icon: Icons.settings_outlined,
                    label: 'Settings',
                    route: '/settings',
                    collapsed: collapsed,
                  ),
                ],
              ),
            ),
          ),

          // ── Upgrade card / footer ─────────────────────────────────────
          if (!collapsed) _UpgradeCard() else _CollapsedUpgradeBtn(),
        ],
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  final String text;
  const _GroupLabel(this.text);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, bottom: 6, top: 4),
      child: Text(
        text,
        style: const TextStyle(
          color: AppTheme.textMuted,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.4,
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final bool collapsed;
  const _NavItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.collapsed,
  });

  @override
  Widget build(BuildContext context) {
    final currentRoute = GoRouterState.of(context).matchedLocation;
    final isActive =
        currentRoute == route ||
        (route != AppConstants.dashboardRoute &&
            currentRoute.startsWith(route));

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: InkWell(
        onTap: () => context.go(route),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 40,
          padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 12),
          decoration: BoxDecoration(
            color: isActive ? AppTheme.sidebarActive : Colors.transparent,
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          ),
          child: Row(
            mainAxisAlignment: collapsed
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 18,
                color: isActive ? AppTheme.primary : AppTheme.textSecondary,
              ),
              if (!collapsed) ...[
                const SizedBox(width: 12),
                Text(
                  label,
                  style: TextStyle(
                    color: isActive ? AppTheme.primary : AppTheme.textSecondary,
                    fontSize: 14,
                    fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _UpgradeCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        boxShadow: AppTheme.shadowElegant,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Upgrade to Pro',
            style: TextStyle(
              color: AppTheme.textOnPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w400,
              fontFamily: 'Merriweather',
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Unlock advanced analytics & multi-property tools.',
            style: TextStyle(
              color: AppTheme.textOnPrimary.withOpacity(0.80),
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.textOnPrimary,
                side: BorderSide(
                  color: AppTheme.textOnPrimary.withOpacity(0.3),
                ),
                backgroundColor: AppTheme.textOnPrimary.withOpacity(0.12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                ),
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              child: const Text('Learn more'),
            ),
          ),
        ],
      ),
    );
  }
}

class _CollapsedUpgradeBtn extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        ),
        child: const Icon(
          Icons.star_rounded,
          color: AppTheme.textOnPrimary,
          size: 18,
        ),
      ),
    );
  }
}
