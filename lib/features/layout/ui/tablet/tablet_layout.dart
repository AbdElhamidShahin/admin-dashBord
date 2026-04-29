import 'package:flutter/material.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';
import 'package:admin_dashboard/features/layout/ui/app_sidebar.dart';
import 'package:admin_dashboard/features/layout/ui/app_top_bar.dart';

// ═══════════════════════════════════════════════════════════════════════════════
//  TABLET LAYOUT
//  Collapsible icon-rail sidebar (starts collapsed) + top bar + content
// ═══════════════════════════════════════════════════════════════════════════════

class TabletLayout extends StatefulWidget {
  final Widget child;
  const TabletLayout({super.key, required this.child});

  @override
  State<TabletLayout> createState() => _TabletLayoutState();
}

class _TabletLayoutState extends State<TabletLayout> {
  // Start collapsed on tablet — gives more horizontal space
  bool _collapsed = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Collapsible sidebar — icon rail when collapsed
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOut,
            width: _collapsed ? 64 : 220,
            child: AppSidebar(
              collapsed: _collapsed,
              onToggle: () => setState(() => _collapsed = !_collapsed),
            ),
          ),

          // Main column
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
