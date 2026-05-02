import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:admin_dashboard/core/services/injection_container.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';
import 'package:admin_dashboard/core/utils/app_constants.dart';
import 'package:admin_dashboard/core/widgets/app_widgets.dart';

import 'package:admin_dashboard/features/dashboard/logic/cubit/dashboard_cubit.dart';

import 'package:admin_dashboard/features/bookings/data/models/booking_model.dart';

String _safeInitial(String? name) {
  if (name == null || name.trim().isEmpty) return '?';
  return name.trim()[0].toUpperCase();
}

String _safeGuestName(BookingModel b) {
  if (b.userName != null && b.userName!.trim().isNotEmpty) {
    return b.userName!.trim();
  }
  final uid = b.userId.trim();
  if (uid.isEmpty) return '—';
  return uid.length > 8 ? uid.substring(0, 8) : uid;
}

String _safeCapitalise(String s) {
  if (s.isEmpty) return s;
  return s[0].toUpperCase() + s.substring(1);
}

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
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageHeader(
              title: 'لوحة التحكم',
              subtitle: 'نظرة عامة على نظام الحجز',
            ),
            const SizedBox(height: 28),
            BlocBuilder<DashboardCubit, DashboardState>(
              builder: (context, state) {
                if (state is DashboardLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppTheme.primary),
                  );
                }
                if (state is DashboardError) {
                  return Center(
                    child: Text(
                      state.message,
                      style: const TextStyle(color: AppTheme.error),
                    ),
                  );
                }
                if (state is DashboardLoaded) {
                  return LayoutBuilder(
                    builder: (ctx, constraints) {
                      final isMobile = constraints.maxWidth < 700;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _StatsGrid(state: state),
                          const SizedBox(height: 24),
                          if (isMobile) ...[
                            _RecentBookingsSection(
                              bookings: state.recentBookings,
                            ),
                            const SizedBox(height: 16),
                            _QuickActionsSection(),
                          ] else
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: _RecentBookingsSection(
                                    bookings: state.recentBookings,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  flex: 2,
                                  child: _QuickActionsSection(),
                                ),
                              ],
                            ),
                        ],
                      );
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final cols = w > 1100
            ? 4
            : w > 700
            ? 3
            : w > 400
            ? 2
            : 1;
        final aspect = w < 400 ? 2.8 : 1.55;
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: cols,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: aspect,
          children: [
            StatCard(
              label: 'إجمالي الإيرادات',
              value: '\$${(state.totalRevenue / 1000).toStringAsFixed(1)}k',
              icon: Icons.attach_money_rounded,
              color: AppTheme.accent,
              subtitle: 'من كل الحجوزات',
            ),
            StatCard(
              label: 'إجمالي الحجوزات',
              value: state.bookingsCount.toString(),
              icon: Icons.calendar_month_rounded,
              color: AppTheme.primary,
              subtitle: 'كل الحجوزات',
            ),
            StatCard(
              label: 'الحجوزات النشطة',
              value: state.activeBookings.toString(),
              icon: Icons.check_circle_outline_rounded,
              color: AppTheme.accent,
              subtitle: 'حالة مؤكدة',
            ),
            StatCard(
              label: 'إجمالي المستخدمين',
              value: state.usersCount.toString(),
              icon: Icons.people_rounded,
              color: AppTheme.warning,
              subtitle: 'حسابات مسجلة',
            ),
            StatCard(
              label: 'إجمالي المدن',
              value: state.citiesCount.toString(),
              icon: Icons.location_city_rounded,
              color: AppTheme.primary,
              subtitle: 'وجهات مسجلة',
            ),
            StatCard(
              label: 'إجمالي الفنادق',
              value: state.hotelsCount.toString(),
              icon: Icons.hotel_rounded,
              color: AppTheme.accent,
              subtitle: 'في كل المدن',
            ),
            StatCard(
              label: 'إجمالي الغرف',
              value: state.roomsCount.toString(),
              icon: Icons.bed_rounded,
              color: AppTheme.warning,
              subtitle: 'متاحة ومحجوزة',
            ),
          ],
        );
      },
    );
  }
}

class _RecentBookingsSection extends StatelessWidget {
  final List<BookingModel> bookings;
  const _RecentBookingsSection({required this.bookings});

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const  Text(
                  'آخر الحجوزات',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => context.go(AppConstants.bookingsRoute),
                  child:const Text(
                    'عرض الكل →',
                    style: TextStyle(color: AppTheme.primary, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.cardBorder),
          if (bookings.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'لا توجد حجوزات بعد',
                  style: TextStyle(color: AppTheme.textMuted),
                ),
              ),
            )
          else
            ...bookings.map((b) => _RecentBookingRow(booking: b)),
        ],
      ),
    );
  }
}

class _RecentBookingRow extends StatelessWidget {
  final BookingModel booking;
  const _RecentBookingRow({required this.booking});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd MMM');
    Color statusColor;
    switch (booking.status) {
      case 'confirmed':
        statusColor = AppTheme.accent;
        break;
      case 'cancelled':
        statusColor = AppTheme.error;
        break;
      default:
        statusColor = AppTheme.warning;
    }

    return Container(
      padding:const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.divider)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Center(
              child: Text(
                _safeInitial(booking.userName),
                style:const TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _safeGuestName(booking),
                  style:const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  booking.hotelName,
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '\$${booking.totalAmount.toStringAsFixed(0)}',
            style:const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _safeCapitalise(booking.status),
              style: TextStyle(
                color: statusColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            fmt.format(booking.createdAt),
            style:const TextStyle(color: AppTheme.textMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _QuickActionsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const   Padding(
            padding:  EdgeInsets.all(16),
            child: Text(
              'إجراءات سريعة',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Divider(height: 1, color: AppTheme.cardBorder),
          ...[
            const _QuickItem(
              label: 'إدارة المستخدمين',
              icon: Icons.people_rounded,
              color: AppTheme.warning,
              route: AppConstants.usersRoute,
            ),
            const   _QuickItem(
              label: 'عرض الحجوزات',
              icon: Icons.calendar_month_rounded,
              color: AppTheme.primary,
              route: AppConstants.bookingsRoute,
            ),
            const _QuickItem(
              label: 'إدارة المدن',
              icon: Icons.location_city_rounded,
              color: AppTheme.primary,
              route: AppConstants.citiesRoute,
            ),
            const  _QuickItem(
              label: 'إدارة الفنادق',
              icon: Icons.hotel_rounded,
              color: AppTheme.accent,
              route: AppConstants.hotelsRoute,
            ),
            const  _QuickItem(
              label: 'إدارة الغرف',
              icon: Icons.bed_rounded,
              color: AppTheme.warning,
              route: AppConstants.roomsRoute,
            ),
          ].map((item) => item),
        ],
      ),
    );
  }
}

class _QuickItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final String route;

  const _QuickItem({
    required this.label,
    required this.icon,
    required this.color,
    required this.route,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.go(route),
      child: Container(
        padding:const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.divider)),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style:const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppTheme.textMuted,
              size: 11,
            ),
          ],
        ),
      ),
    );
  }
}
