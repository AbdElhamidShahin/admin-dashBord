 import 'package:flutter/material.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';
import 'package:admin_dashboard/features/layout/ui/app_sidebar.dart';
import 'package:admin_dashboard/features/layout/ui/app_top_bar.dart';

// ═══════════════════════════════════════════════════════════════════════════════
//  DESKTOP LAYOUT
//  Fixed sidebar (collapsible) + top bar + scrollable content area
// ═══════════════════════════════════════════════════════════════════════════════

class DesktopLayout extends StatefulWidget {
  final Widget child;
  const DesktopLayout({super.key, required this.child});

  @override
  State<DesktopLayout> createState() => _DesktopLayoutState();
}

class _DesktopLayoutState extends State<DesktopLayout> {
  bool _collapsed = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Fixed sidebar with animated width
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOut,
            width: _collapsed ? 64 : 240,
            child: AppSidebar(
              collapsed: _collapsed,
              onToggle: () => setState(() => _collapsed = !_collapsed),
            ),
          ),

          // Main area: top bar + content
          Expanded(
            child: Column(
              children: [
                AppTopBar(
                  onSidebarToggle: () =>
                      setState(() => _collapsed = !_collapsed),
                ),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
