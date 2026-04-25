import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:universal_html/html.dart' as html;
import '../../../../core/services/injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/entities/booking.dart';
import '../cubit/bookings_cubit.dart';

// ─── Safe String Helpers ──────────────────────────────────────────────────────

/// Truncate a string safely — never crashes on short strings.
String _safe(String? s, {int max = 0, String fallback = '—'}) {
  if (s == null || s.trim().isEmpty) return fallback;
  if (max <= 0 || s.length <= max) return s;
  return '${s.substring(0, max)}…';
}

/// Show user name: prefer resolved userName, else first 8 chars of userId, else '—'
String _guestName(Booking b) {
  if (b.userName != null && b.userName!.trim().isNotEmpty) {
    return b.userName!.trim();
  }
  final uid = b.userId.trim();
  if (uid.isEmpty) return '—';
  return uid.length > 8 ? uid.substring(0, 8) : uid;
}

// ─── Page ─────────────────────────────────────────────────────────────────────

class BookingsPage extends StatelessWidget {
  const BookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BookingsCubit>()..loadBookings(),
      child: const _BookingsView(),
    );
  }
}

class _BookingsView extends StatefulWidget {
  const _BookingsView();

  @override
  State<_BookingsView> createState() => _BookingsViewState();
}

class _BookingsViewState extends State<_BookingsView> {
  String _searchQuery = '';
  String _statusFilter = '';
  String _paymentFilter = '';
  String _sortField = 'date'; // 'date' | 'amount'
  bool _sortAsc = false;
  int _currentPage = 0;
  int _rowsPerPage = 10;
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Booking> _filtered(List<Booking> all) {
    final q = _searchQuery.toLowerCase().trim();
    var list = all.where((b) {
      final matchQ = q.isEmpty ||
          _guestName(b).toLowerCase().contains(q) ||
          b.hotelName.toLowerCase().contains(q) ||
          b.id.toLowerCase().contains(q);
      final matchS = _statusFilter.isEmpty || b.status == _statusFilter;
      final matchP =
          _paymentFilter.isEmpty || b.paymentStatus == _paymentFilter;
      return matchQ && matchS && matchP;
    }).toList();

    list.sort((a, b) {
      int cmp;
      if (_sortField == 'amount') {
        cmp = a.totalAmount.compareTo(b.totalAmount);
      } else {
        cmp = a.createdAt.compareTo(b.createdAt);
      }
      return _sortAsc ? cmp : -cmp;
    });
    return list;
  }

  List<Booking> _paged(List<Booking> list) {
    if (list.isEmpty) return [];
    final start = _currentPage * _rowsPerPage;
    if (start >= list.length) return [];
    final end = (start + _rowsPerPage).clamp(0, list.length);
    return list.sublist(start, end);
  }

  void _exportCsv(List<Booking> bookings) {
    final fmt = DateFormat('yyyy-MM-dd');
    final rows = [
      'Guest,Hotel,Room ID,Check-in,Check-out,Amount,Status,Payment,Method,Created',
      ...bookings.map(
        (b) => [
          _guestName(b),
          b.hotelName,
          b.roomId,
          fmt.format(b.checkIn),
          fmt.format(b.checkOut),
          b.totalAmount.toStringAsFixed(2),
          b.status,
          b.paymentStatus,
          b.paymentMethod ?? '',
          fmt.format(b.createdAt),
        ].map((c) => '"${c.replaceAll('"', '""')}"').join(','),
      ),
    ];
    final csv = rows.join('\n');
    if (kIsWeb) {
      final bytes = utf8.encode(csv);
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: url)
        ..setAttribute('download', 'bookings_export.csv')
        ..click();
      html.Url.revokeObjectUrl(url);
    }
  }

  void _showBookingModal(BuildContext context, Booking b) {
    showDialog(
      context: context,
      builder: (_) => _BookingDetailModal(booking: b),
    );
  }

  List<Booking> _getBookings(BookingsState state) {
    if (state is BookingsLoaded) return state.bookings;
    if (state is BookingActionLoading) return state.bookings;
    if (state is BookingActionSuccess) return state.bookings;
    if (state is BookingActionError) return state.bookings;
    return [];
  }

  void _toggleSort(String field) {
    setState(() {
      if (_sortField == field) {
        _sortAsc = !_sortAsc;
      } else {
        _sortField = field;
        _sortAsc = false;
      }
      _currentPage = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<BookingsCubit, BookingsState>(
      listener: (context, state) {
        if (state is BookingActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppTheme.accent,
            ),
          );
        } else if (state is BookingActionError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppTheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: Padding(
          padding: EdgeInsets.all(28.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeader(
                title: 'Bookings',
                subtitle: 'All reservations with relational guest data',
              ),
              SizedBox(height: 20.h),
              Expanded(
                child: BlocBuilder<BookingsCubit, BookingsState>(
                  builder: (context, state) {
                    if (state is BookingsLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.primary,
                        ),
                      );
                    }
                    if (state is BookingsError) {
                      return EmptyState(
                        message: state.message,
                        icon: Icons.error_outline,
                        actionLabel: 'Retry',
                        onAction: () =>
                            context.read<BookingsCubit>().loadBookings(),
                      );
                    }

                    final all = _getBookings(state);
                    final filtered = _filtered(all);
                    final paged = _paged(filtered);

                    return SectionContainer(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          // ── Toolbar ──────────────────────────────────────
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 12.h,
                            ),
                            child: Wrap(
                              spacing: 10.w,
                              runSpacing: 8.h,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                SizedBox(
                                  width: 200.w,
                                  child: TextField(
                                    controller: _searchCtrl,
                                    style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 13,
                                    ),
                                    decoration: const InputDecoration(
                                      hintText: 'Search guest / hotel…',
                                      prefixIcon: Icon(
                                        Icons.search_rounded,
                                        color: AppTheme.textMuted,
                                        size: 18,
                                      ),
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                    ),
                                    onChanged: (v) => setState(() {
                                      _searchQuery = v;
                                      _currentPage = 0;
                                    }),
                                  ),
                                ),
                                _DropFilter(
                                  value: _statusFilter,
                                  hint: 'All Status',
                                  items: const {
                                    '': 'All Status',
                                    'confirmed': 'Confirmed',
                                    'pending': 'Pending',
                                    'cancelled': 'Cancelled',
                                  },
                                  onChanged: (v) => setState(() {
                                    _statusFilter = v;
                                    _currentPage = 0;
                                  }),
                                ),
                                _DropFilter(
                                  value: _paymentFilter,
                                  hint: 'All Payments',
                                  items: const {
                                    '': 'All Payments',
                                    'paid': 'Paid',
                                    'pending': 'Pending',
                                  },
                                  onChanged: (v) => setState(() {
                                    _paymentFilter = v;
                                    _currentPage = 0;
                                  }),
                                ),
                                _DropFilter(
                                  value: _rowsPerPage.toString(),
                                  hint: '10 / page',
                                  items: const {
                                    '10': '10 / page',
                                    '20': '20 / page',
                                    '50': '50 / page',
                                  },
                                  onChanged: (v) => setState(() {
                                    _rowsPerPage = int.tryParse(v) ?? 10;
                                    _currentPage = 0;
                                  }),
                                ),
                                AppButton(
                                  label: 'Export CSV',
                                  icon: Icons.download_rounded,
                                  isOutlined: true,
                                  onPressed: () => _exportCsv(filtered),
                                ),
                                Text(
                                  '${filtered.length} bookings',
                                  style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 1, color: AppTheme.cardBorder),
                          // ── Table ────────────────────────────────────────
                          Expanded(
                            child: paged.isEmpty
                                ? const EmptyState(
                                    message: 'No bookings found',
                                    icon: Icons.calendar_today_outlined,
                                  )
                                : Stack(
                                    children: [
                                      SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: SingleChildScrollView(
                                          child: _BookingsTable(
                                            bookings: paged,
                                            sortField: _sortField,
                                            sortAsc: _sortAsc,
                                            onSort: _toggleSort,
                                            onRowTap: (b) =>
                                                _showBookingModal(context, b),
                                            onDelete: (b) async {
                                              final safeId = _safe(b.id,
                                                  max: 8, fallback: 'this');
                                              final confirm =
                                                  await showDeleteConfirmDialog(
                                                context,
                                                'booking #$safeId',
                                              );
                                              if (confirm == true &&
                                                  context.mounted) {
                                                context
                                                    .read<BookingsCubit>()
                                                    .deleteBooking(b.id);
                                              }
                                            },
                                          ),
                                        ),
                                      ),
                                      if (state is BookingActionLoading)
                                        const LoadingOverlay(),
                                    ],
                                  ),
                          ),
                          // ── Pagination ───────────────────────────────────
                          const Divider(height: 1, color: AppTheme.cardBorder),
                          _PaginationRow(
                            currentPage: _currentPage,
                            totalItems: filtered.length,
                            rowsPerPage: _rowsPerPage,
                            onPageChanged: (p) =>
                                setState(() => _currentPage = p),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Bookings Table ───────────────────────────────────────────────────────────

class _BookingsTable extends StatelessWidget {
  final List<Booking> bookings;
  final String sortField;
  final bool sortAsc;
  final void Function(String) onSort;
  final void Function(Booking) onRowTap;
  final void Function(Booking) onDelete;

  const _BookingsTable({
    required this.bookings,
    required this.sortField,
    required this.sortAsc,
    required this.onSort,
    required this.onRowTap,
    required this.onDelete,
  });

  Widget _sortIcon(String field) {
    if (sortField != field) {
      return const Icon(Icons.unfold_more_rounded,
          size: 14, color: AppTheme.textMuted);
    }
    return Icon(
      sortAsc
          ? Icons.keyboard_arrow_up_rounded
          : Icons.keyboard_arrow_down_rounded,
      size: 14,
      color: AppTheme.primary,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Table(
      defaultColumnWidth: const IntrinsicColumnWidth(),
      children: [
        // Header row
        TableRow(
          decoration: const BoxDecoration(color: AppTheme.surface),
          children: [
            _hCell('Guest'),
            _hCell('Hotel'),
            _hCell('Room'),
            _hCell('Check-in'),
            _hCell('Check-out'),
            _sortableHCell('Amount', 'amount', _sortIcon('amount')),
            _hCell('Status'),
            _hCell('Payment'),
            _hCell('Method'),
            _sortableHCell('Created', 'date', _sortIcon('date')),
            _hCell(''),
          ],
        ),
        // Data rows
        ...bookings.map((b) => _bookingRow(context, b)),
      ],
    );
  }

  TableRow _bookingRow(BuildContext context, Booking b) {
    final fmt = DateFormat('dd MMM yy');
    return TableRow(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.divider)),
      ),
      children: [
        // Guest name — safe, never crashes
        _dCell(_guestName(b), primary: true, onTap: () => onRowTap(b)),
        _dCell(_safe(b.hotelName, fallback: '—'), onTap: () => onRowTap(b)),
        _dCell(_safe(b.roomId, max: 14, fallback: '—')),
        _dCell(fmt.format(b.checkIn)),
        _dCell(fmt.format(b.checkOut)),
        _dCell('\$${b.totalAmount.toStringAsFixed(0)}', primary: true),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: _BookingStatusBadge(status: b.status),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: _PaymentStatusBadge(status: b.paymentStatus),
        ),
        _dCell(b.paymentMethod ?? '—'),
        _dCell(fmt.format(b.createdAt)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: InkWell(
            onTap: () => onDelete(b),
            borderRadius: BorderRadius.circular(6),
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppTheme.cardBorder),
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: AppTheme.error,
                size: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _hCell(String label) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Text(
          label,
          style: const TextStyle(
            color: AppTheme.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.7,
          ),
        ),
      );

  Widget _sortableHCell(String label, String field, Widget icon) {
    return InkWell(
      onTap: () => onSort(field),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppTheme.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.7,
              ),
            ),
            const SizedBox(width: 4),
            icon,
          ],
        ),
      ),
    );
  }

  Widget _dCell(String value, {bool primary = false, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Text(
          value,
          style: TextStyle(
            color: primary ? AppTheme.textPrimary : AppTheme.textSecondary,
            fontWeight: primary ? FontWeight.w500 : FontWeight.w400,
            fontSize: 13,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

// ─── Booking Detail Modal ─────────────────────────────────────────────────────

class _BookingDetailModal extends StatelessWidget {
  final Booking booking;
  const _BookingDetailModal({required this.booking});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd MMM yyyy');
    // SAFE: never crash on short IDs
    final shortId = _safe(booking.id, max: 12, fallback: booking.id).toUpperCase();

    return Dialog(
      backgroundColor: AppTheme.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppTheme.cardBorder),
      ),
      child: Container(
        width: 520.w,
        constraints: BoxConstraints(maxHeight: 0.85.sh),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: EdgeInsets.fromLTRB(24.w, 20.h, 12.w, 0),
              child: Row(
                children: [
                  Container(
                    width: 36.w,
                    height: 36.w,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(
                      Icons.receipt_long_rounded,
                      color: AppTheme.primary,
                      size: 18.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Booking Details',
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '#$shortId',
                          style: TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 11.sp,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: AppTheme.textMuted),
                  ),
                ],
              ),
            ),
            const Divider(color: AppTheme.cardBorder),
            // Body
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ModalSection(
                      title: 'GUEST INFORMATION',
                      rows: [
                        _ModalRow(
                          label: 'Guest Name',
                          value: _guestName(booking),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    _ModalSection(
                      title: 'BOOKING INFORMATION',
                      rows: [
                        _ModalRow(
                          label: 'Hotel',
                          value: _safe(booking.hotelName, fallback: '—'),
                        ),
                        _ModalRow(
                          label: 'Room ID',
                          value: _safe(booking.roomId, fallback: '—'),
                        ),
                        _ModalRow(
                          label: 'Check-in',
                          value: fmt.format(booking.checkIn),
                        ),
                        _ModalRow(
                          label: 'Check-out',
                          value: fmt.format(booking.checkOut),
                        ),
                        _ModalRow(
                          label: 'Total Amount',
                          value: '\$${booking.totalAmount.toStringAsFixed(2)}',
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    _ModalSection(
                      title: 'PAYMENT INFORMATION',
                      rows: [
                        _ModalRow(
                          label: 'Payment Method',
                          value: booking.paymentMethod ?? 'N/A',
                        ),
                        _ModalRow(
                          label: 'Created',
                          value: fmt.format(booking.createdAt),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        _BookingStatusBadge(status: booking.status),
                        SizedBox(width: 8.w),
                        _PaymentStatusBadge(status: booking.paymentStatus),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModalSection extends StatelessWidget {
  final String title;
  final List<_ModalRow> rows;
  const _ModalSection({required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: AppTheme.textMuted,
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),
        SizedBox(height: 10.h),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.cardBorder),
          ),
          child: Column(
            children: rows.asMap().entries.map((e) {
              final isLast = e.key == rows.length - 1;
              return Column(
                children: [
                  e.value,
                  if (!isLast) const Divider(height: 1, color: AppTheme.divider),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _ModalRow extends StatelessWidget {
  final String label;
  final String value;
  const _ModalRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120.w,
            child: Text(
              label,
              style: TextStyle(color: AppTheme.textMuted, fontSize: 12.sp),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Status Badges ────────────────────────────────────────────────────────────

class _BookingStatusBadge extends StatelessWidget {
  final String status;
  const _BookingStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status.toLowerCase()) {
      case 'confirmed':
        color = AppTheme.accent; // Green
        break;
      case 'cancelled':
        color = AppTheme.error; // Red
        break;
      default:
        color = AppTheme.warning; // Yellow/Orange for pending
    }
    // Capitalise first letter safely
    final label = status.isEmpty
        ? 'Unknown'
        : status[0].toUpperCase() + status.substring(1);

    return _Badge(label: label, color: color);
  }
}

class _PaymentStatusBadge extends StatelessWidget {
  final String status;
  const _PaymentStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    // Paid → Green, everything else (pending/unpaid/unknown) → Orange
    final isPaid = status.toLowerCase() == 'paid';
    final color = isPaid ? AppTheme.accent : const Color(0xFFF97316);
    final label = isPaid ? 'Paid' : 'Pending';
    return _Badge(label: label, color: color);
  }
}

/// Shared badge widget with dot indicator — DRY
class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Toolbar Dropdown ─────────────────────────────────────────────────────────

class _DropFilter extends StatelessWidget {
  final String value;
  final String hint;
  final Map<String, String> items;
  final void Function(String) onChanged;

  const _DropFilter({
    required this.value,
    required this.hint,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.cardBorder),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          dropdownColor: AppTheme.surface,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          items: items.entries
              .map(
                (e) => DropdownMenuItem(
                  value: e.key,
                  child: Text(e.value, style: const TextStyle(fontSize: 13)),
                ),
              )
              .toList(),
          onChanged: (v) => onChanged(v ?? ''),
        ),
      ),
    );
  }
}

// ─── Pagination Row ───────────────────────────────────────────────────────────

class _PaginationRow extends StatelessWidget {
  final int currentPage;
  final int totalItems;
  final int rowsPerPage;
  final void Function(int) onPageChanged;

  const _PaginationRow({
    required this.currentPage,
    required this.totalItems,
    required this.rowsPerPage,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final totalPages = totalItems == 0
        ? 1
        : (totalItems / rowsPerPage).ceil().clamp(1, 9999);
    final start = totalItems == 0 ? 0 : currentPage * rowsPerPage + 1;
    final end = totalItems == 0
        ? 0
        : ((currentPage + 1) * rowsPerPage).clamp(0, totalItems);

    // Show at most 7 page buttons; ellipsis logic for large sets
    final List<int> pageNumbers = _buildPageNumbers(currentPage, totalPages);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          Text(
            totalItems > 0 ? 'Showing $start–$end of $totalItems' : 'No results',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.sp),
          ),
          const Spacer(),
          Row(
            children: [
              _PBtn(
                label: '‹',
                enabled: currentPage > 0,
                onTap: () => onPageChanged(currentPage - 1),
              ),
              ...pageNumbers.map(
                (i) => _PBtn(
                  label: '${i + 1}',
                  isActive: i == currentPage,
                  onTap: () => onPageChanged(i),
                ),
              ),
              _PBtn(
                label: '›',
                enabled: currentPage < totalPages - 1,
                onTap: () => onPageChanged(currentPage + 1),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<int> _buildPageNumbers(int current, int total) {
    if (total <= 7) return List.generate(total, (i) => i);
    final start = (current - 2).clamp(0, total - 5);
    return List.generate(5, (i) => start + i);
  }
}

class _PBtn extends StatelessWidget {
  final String label;
  final bool isActive;
  final bool enabled;
  final VoidCallback onTap;

  const _PBtn({
    required this.label,
    this.isActive = false,
    this.enabled = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: isActive ? AppTheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isActive ? AppTheme.primary : AppTheme.cardBorder,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isActive
                    ? Colors.white
                    : enabled
                        ? AppTheme.textSecondary
                        : AppTheme.textMuted,
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
