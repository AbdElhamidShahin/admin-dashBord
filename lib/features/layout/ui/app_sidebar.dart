import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';
import 'package:admin_dashboard/core/utils/app_constants.dart';

// ═══════════════════════════════════════════════════════════════════════════════
//  STAYLY SIDEBAR — shared across desktop, tablet, mobile (drawer)
// ═══════════════════════════════════════════════════════════════════════════════

class AppSidebar extends StatelessWidget {
  /// When [collapsed] is true the sidebar shows only icons (tablet icon rail).
  final bool collapsed;

  /// Called when the collapse toggle button is tapped (tablet only).
  final VoidCallback? onToggle;

  /// Whether to render as a Drawer (adds close button at top).
  final bool isDrawer;

  const AppSidebar({
    super.key,
    this.collapsed = false,
    this.onToggle,
    this.isDrawer = false,
  });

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
          // ── Logo / Brand ───────────────────────────────────────────────────
          _SidebarHeader(
            collapsed: collapsed,
            isDrawer: isDrawer,
            onToggle: onToggle,
          ),

          // ── Nav Items ──────────────────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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

          // ── Footer upgrade card ────────────────────────────────────────────
          if (!collapsed) const _UpgradeCard() else const _CollapsedUpgradeBtn(),
        ],
      ),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _SidebarHeader extends StatelessWidget {
  final bool collapsed;
  final bool isDrawer;
  final VoidCallback? onToggle;

  const _SidebarHeader({
    required this.collapsed,
    required this.isDrawer,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.sidebarBorder)),
      ),
      child: Row(children: [
        // Logo mark
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
            boxShadow: AppTheme.shadowGlow,
          ),
          child: const Icon(Icons.auto_awesome_rounded,
              color: AppTheme.textOnPrimary, size: 16),
        ),

        if (!collapsed) ...[
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Stayly',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'Merriweather',
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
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
          ),
          // Close button for drawer mode
          if (isDrawer)
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded,
                  size: 20, color: AppTheme.textMuted),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            )
          // Collapse toggle for tablet
          else if (onToggle != null)
            GestureDetector(
              onTap: onToggle,
              child: Icon(
                collapsed
                    ? Icons.chevron_right_rounded
                    : Icons.chevron_left_rounded,
                size: 20,
                color: AppTheme.textMuted,
              ),
            ),
        ],
      ]),
    );
  }
}

// ─── Group Label ──────────────────────────────────────────────────────────────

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

// ─── Nav Item ─────────────────────────────────────────────────────────────────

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
    final isActive = currentRoute == route ||
        (route != AppConstants.dashboardRoute &&
            currentRoute.startsWith(route));

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: InkWell(
        onTap: () {
          // Close drawer if open
          if (Scaffold.of(context).isDrawerOpen) {
            Navigator.of(context).pop();
          }
          context.go(route);
        },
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
            mainAxisAlignment:
                collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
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
                    color:
                        isActive ? AppTheme.primary : AppTheme.textSecondary,
                    fontSize: 14,
                    fontWeight:
                        isActive ? FontWeight.w500 : FontWeight.w400,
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

// ─── Upgrade card ─────────────────────────────────────────────────────────────

class _UpgradeCard extends StatelessWidget {
  const _UpgradeCard();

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
                    color: AppTheme.textOnPrimary.withOpacity(0.3)),
                backgroundColor: AppTheme.textOnPrimary.withOpacity(0.12),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppTheme.radiusSmall)),
                textStyle: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w500),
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
  const _CollapsedUpgradeBtn();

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
        child: const Icon(Icons.star_rounded,
            color: AppTheme.textOnPrimary, size: 18),
      ),
    );
  }
}
