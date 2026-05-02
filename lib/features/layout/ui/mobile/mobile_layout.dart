import 'package:flutter/material.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';
import 'package:admin_dashboard/features/layout/ui/app_sidebar.dart';
import 'package:admin_dashboard/features/layout/ui/app_top_bar.dart';

// ═══════════════════════════════════════════════════════════════════════════════
//  MOBILE LAYOUT
//  Hidden sidebar in a Drawer + top bar + full-width content
// ═══════════════════════════════════════════════════════════════════════════════

class MobileLayout extends StatelessWidget {
  final Widget child;
  const MobileLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      // Sidebar exposed as swipe-able Drawer
      drawer:const Drawer(
        backgroundColor: AppTheme.sidebarBg,
        width: 260,
        child:  AppSidebar(
          collapsed: false,
          isDrawer: true,
        ),
      ),
      body: Container(
        decoration:
            const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: Column(
          children: [
            // Top bar — hamburger opens Drawer
            Builder(
              builder: (ctx) => AppTopBar(
                onMenuTap: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
            // Page content
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
