import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/services/injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../cubit/dashboard_cubit.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<DashboardCubit>()..loadStats(),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(28.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageHeader(
              title: 'Dashboard',
              subtitle: 'Overview of your hotel booking system',
            ),
            SizedBox(height: 28.h),
            BlocBuilder<DashboardCubit, DashboardState>(
              builder: (context, state) {
                if (state is DashboardLoading) {
                  return const Center(
                      child: CircularProgressIndicator(
                          color: AppTheme.primary));
                }
                if (state is DashboardError) {
                  return Center(
                    child: Text(state.message,
                        style: const TextStyle(color: AppTheme.error)),
                  );
                }
                if (state is DashboardLoaded) {
                  return _StatsGrid(state: state);
                }
                return const SizedBox.shrink();
              },
            ),
            SizedBox(height: 28.h),
            _QuickActionsSection(),
          ],
        ),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  final DashboardLoaded state;
  const _StatsGrid({required this.state});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final crossAxisCount = constraints.maxWidth > 900 ? 3 : 2;
      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16.w,
        mainAxisSpacing: 16.h,
        childAspectRatio: 1.8,
        children: [
          StatCard(
            label: 'Total Cities',
            value: state.citiesCount.toString(),
            icon: Icons.location_city_rounded,
            color: AppTheme.primary,
            subtitle: 'Registered destinations',
          ),
          StatCard(
            label: 'Total Hotels',
            value: state.hotelsCount.toString(),
            icon: Icons.hotel_rounded,
            color: AppTheme.accent,
            subtitle: 'Across all cities',
          ),
          StatCard(
            label: 'Total Rooms',
            value: state.roomsCount.toString(),
            icon: Icons.bed_rounded,
            color: AppTheme.warning,
            subtitle: 'Available & booked',
          ),
        ],
      );
    });
  }
}

class _QuickActionsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 16.h),
        LayoutBuilder(builder: (context, constraints) {
          return GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: constraints.maxWidth > 700 ? 3 : 2,
            crossAxisSpacing: 12.w,
            mainAxisSpacing: 12.h,
            childAspectRatio: 2.5,
            children: [
              _QuickActionCard(
                label: 'Manage Cities',
                icon: Icons.location_city_rounded,
                color: AppTheme.primary,
                onTap: () => context.go(AppConstants.citiesRoute),
              ),
              _QuickActionCard(
                label: 'Manage Hotels',
                icon: Icons.hotel_rounded,
                color: AppTheme.accent,
                onTap: () => context.go(AppConstants.hotelsRoute),
              ),
              _QuickActionCard(
                label: 'Manage Rooms',
                icon: Icons.bed_rounded,
                color: AppTheme.warning,
                onTap: () => context.go(AppConstants.roomsRoute),
              ),
            ],
          );
        }),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 36.w,
              height: 36.w,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 18.sp),
            ),
            SizedBox(width: 12.w),
            Text(label,
                style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500)),
            const Spacer(),
            Icon(Icons.arrow_forward_ios_rounded,
                color: AppTheme.textMuted, size: 12.sp),
          ],
        ),
      ),
    );
  }
}
