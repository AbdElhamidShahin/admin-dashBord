import 'package:flutter/material.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';
import 'package:admin_dashboard/core/responsive/responsive_layout.dart';

// ═══════════════════════════════════════════════════════════════════════════════
//  APP TOP BAR — responsive header used in all layout variants
// ═══════════════════════════════════════════════════════════════════════════════

class AppTopBar extends StatelessWidget {
  /// Called on mobile to open the Drawer.
  final VoidCallback? onMenuTap;

  /// Called on desktop/tablet to toggle sidebar collapse.
  final VoidCallback? onSidebarToggle;

  const AppTopBar({
    super.key,
    this.onMenuTap,
    this.onSidebarToggle,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = AppBreakpoints.of(context);
    final isMobile = screenSize == ScreenSize.mobile;

    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: const Color(0xCCFCFAF8),
        border: const Border(
          bottom: BorderSide(color: AppTheme.border),
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 24,
      ),
      child: Row(children: [
        // Menu / sidebar toggle
        _TopBarIconBtn(
          icon: Icons.menu_rounded,
          onTap: isMobile ? onMenuTap : onSidebarToggle,
        ),

        if (!isMobile) ...[
          const SizedBox(width: 16),
          Container(width: 1, height: 24, color: AppTheme.border),
          const SizedBox(width: 16),
          const _SearchBar(),
        ],

        const Spacer(),

        // Notification bell
        const _NotificationBtn(),
        const SizedBox(width: 8),

        // User chip
        _UserChip(isMobile: isMobile),
      ]),
    );
  }
}

// ─── Search bar ───────────────────────────────────────────────────────────────

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      height: 36,
      decoration: BoxDecoration(
        color: AppTheme.backgroundAlt.withOpacity(0.6),
        border: Border.all(color: AppTheme.border.withOpacity(0.7)),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
      child: Row(children: [
        const SizedBox(width: 10),
        const Icon(Icons.search_rounded,
            size: 16, color: AppTheme.textMuted),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            style: const TextStyle(
                fontSize: 14, color: AppTheme.textPrimary),
            decoration: InputDecoration(
              hintText: 'بحث في الفنادق والمدن...',
              hintStyle: TextStyle(
                  color: AppTheme.textMuted.withOpacity(0.7),
                  fontSize: 14),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              isDense: true,
            ),
          ),
        ),
      ]),
    );
  }
}

// ─── Notification button ──────────────────────────────────────────────────────

class _NotificationBtn extends StatelessWidget {
  const _NotificationBtn();

  @override
  Widget build(BuildContext context) {
    return Stack(clipBehavior: Clip.none, children: [
      Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppTheme.card,
          border: Border.all(color: AppTheme.border),
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        ),
        child: const Icon(Icons.notifications_outlined,
            size: 16, color: AppTheme.textMuted),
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
    ]);
  }
}

// ─── User chip ────────────────────────────────────────────────────────────────

class _UserChip extends StatelessWidget {
  final bool isMobile;
  const _UserChip({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
      decoration: BoxDecoration(
        color: AppTheme.card,
        border: Border.all(color: AppTheme.border),
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: AppTheme.primary.withOpacity(0.15),
          child: const Text('E',
              style: TextStyle(
                  color: AppTheme.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ),
        if (!isMobile) ...[
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Text('Elena Marsh',
                  style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
              Text('Admin',
                  style: TextStyle(
                      color: AppTheme.textMuted, fontSize: 10)),
            ],
          ),
        ],
      ]),
    );
  }
}

// ─── Generic icon button ──────────────────────────────────────────────────────

class _TopBarIconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _TopBarIconBtn({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(icon, color: AppTheme.textMuted, size: 22),
    );
  }
}
