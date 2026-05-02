import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:universal_html/html.dart' as html;
import 'package:admin_dashboard/core/services/injection_container.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';
import 'package:admin_dashboard/core/widgets/app_widgets.dart';
import 'package:admin_dashboard/features/bookings/logic/cubit/bookings_cubit.dart';
import 'package:admin_dashboard/features/bookings/data/models/booking_model.dart';

// ─── Safe helpers ─────────────────────────────────────────────────────────────
String _safe(String? s, {int max = 0, String fallback = '—'}) {
  if (s == null || s.trim().isEmpty) return fallback;
  if (max <= 0 || s.length <= max) return s;
  return '${s.substring(0, max)}…';
}

String _guestName(BookingModel b) {
  if (b.userName.trim().isNotEmpty) return b.userName.trim();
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
  String _q = '';
  String _statusF = '';
  String _payF = '';
  String _sortField = 'date';
  bool _sortAsc = false;
  int _page = 0;
  int _rpp = 10;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<BookingModel> _filter(List<BookingModel> all) {
    final q = _q.toLowerCase();
    var list = all.where((b) {
      final mq = q.isEmpty ||
          _guestName(b).toLowerCase().contains(q) ||
          b.hotelName.toLowerCase().contains(q) ||
          b.id.toLowerCase().contains(q);
      final ms = _statusF.isEmpty || b.status == _statusF;
      final mp = _payF.isEmpty || b.paymentStatus == _payF;
      return mq && ms && mp;
    }).toList();

    list.sort((a, b) {
      final cmp = _sortField == 'amount'
          ? a.totalAmount.compareTo(b.totalAmount)
          : a.createdAt.compareTo(b.createdAt);
      return _sortAsc ? cmp : -cmp;
    });
    return list;
  }

  List<BookingModel> _paged(List<BookingModel> l) {
    if (l.isEmpty) return [];
    final s = _page * _rpp;
    if (s >= l.length) return [];
    return l.sublist(s, (s + _rpp).clamp(0, l.length));
  }

  void _toggleSort(String f) => setState(() {
        _sortField == f ? _sortAsc = !_sortAsc : (_sortField = f, _sortAsc = false);
        _page = 0;
      });

  void _csv(List<BookingModel> list) {
    final fmt = DateFormat('yyyy-MM-dd');
    final rows = [
      'الضيف,الفندق,رقم الغرفة,تسجيل الدخول,تسجيل الخروج,الإجمالي,الحالة,الدفع,طريقة الدفع,تاريخ الإنشاء',
      ...list.map((b) => [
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
          ].map((c) => '"${c.replaceAll('"', '""')}"').join(',')),
    ];
    if (kIsWeb) {
      final blob = html.Blob([utf8.encode(rows.join('\n'))]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: url)
        ..setAttribute('download', 'bookings.csv')
        ..click();
      html.Url.revokeObjectUrl(url);
    }
  }

  List<BookingModel> _currentList(BookingsState s) {
    if (s is BookingsLoaded) return s.bookings;
    if (s is BookingActionLoading) return s.bookings;
    if (s is BookingActionSuccess) return s.bookings;
    if (s is BookingActionError) return s.bookings;
    return [];
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<BookingsCubit, BookingsState>(
      listener: (ctx, s) {
        if (s is BookingActionSuccess) {
          ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
              content: Text(s.message), backgroundColor: AppTheme.accent));
        } else if (s is BookingActionError) {
          ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
              content: Text(s.message), backgroundColor: AppTheme.error));
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: Padding(
          padding: const EdgeInsets.all(24),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const PageHeader(
                title: 'الحجوزات',
                subtitle: 'جميع الحجوزات مع بيانات الضيوف'),
            const SizedBox(height: 20),
            Expanded(
              child: BlocBuilder<BookingsCubit, BookingsState>(
                builder: (ctx, state) {
                  if (state is BookingsLoading) {
                    return const Center(
                        child: CircularProgressIndicator(
                            color: AppTheme.primary));
                  }
                  if (state is BookingsError) {
                    return EmptyState(
                      message: state.message,
                      icon: Icons.error_outline,
                      actionLabel: 'إعادة المحاولة',
                      onAction: () => ctx.read<BookingsCubit>().loadBookings(),
                    );
                  }

                  final all = _currentList(state);
                  final filtered = _filter(all);
                  final paged = _paged(filtered);

                  return SectionContainer(
                    padding: EdgeInsets.zero,
                    child: Column(children: [
                      // ── Toolbar ─────────────────────────────────────────
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: LayoutBuilder(
                          builder: (context, bc) {
                            final isMobile = bc.maxWidth < 600;
                            return Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            SizedBox(
                              width: isMobile ? double.infinity : 210,
                              child: TextField(
                                controller: _search,
                                style: const TextStyle(
                                    color: AppTheme.textPrimary, fontSize: 13),
                                decoration: const InputDecoration(
                                  hintText: 'البحث بالضيف / الفندق…',
                                  prefixIcon: Icon(Icons.search_rounded,
                                      color: AppTheme.textMuted, size: 18),
                                  contentPadding:
                                      EdgeInsets.symmetric(vertical: 10),
                                ),
                                onChanged: (v) =>
                                    setState(() {
                                      _q = v;
                                      _page = 0;
                                    }),
                              ),
                            ),
                            _Drop(
                                value: _statusF,
                                hint: 'كل الحالات',
                                items: const {
                                  '': 'كل الحالات',
                                  'confirmed': 'مؤكد',
                                  'pending': 'معلق',
                                  'cancelled': 'ملغي',
                                },
                                onChanged: (v) => setState(() {
                                      _statusF = v;
                                      _page = 0;
                                    })),
                            _Drop(
                                value: _payF,
                                hint: 'كل المدفوعات',
                                items: const {
                                  '': 'كل المدفوعات',
                                  'paid': 'مدفوع',
                                  'pending': 'معلق',
                                },
                                onChanged: (v) => setState(() {
                                      _payF = v;
                                      _page = 0;
                                    })),
                            _Drop(
                                value: _rpp.toString(),
                                hint: '10 / صفحة',
                                items: const {
                                  '10': '10 / صفحة',
                                  '20': '20 / صفحة',
                                  '50': '50 / صفحة',
                                },
                                onChanged: (v) => setState(() {
                                      _rpp = int.tryParse(v) ?? 10;
                                      _page = 0;
                                    })),
                            AppButton(
                              label: 'تصدير CSV',
                              icon: Icons.download_rounded,
                              isOutlined: true,
                              onPressed: () => _csv(filtered),
                            ),
                            Text('${filtered.length} حجز',
                                style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12)),
                          ],
                            );
                          },
                        ),
                      ),
                      const Divider(height: 1, color: AppTheme.cardBorder),
                      // ── Table ────────────────────────────────────────────
                      Expanded(
                        child: paged.isEmpty
                            ? const EmptyState(
                                message: 'لا توجد حجوزات',
                                icon: Icons.calendar_today_outlined)
                            : Stack(children: [
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: SingleChildScrollView(
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                          minWidth: 860),
                                      child: _Table(
                                      bookings: paged,
                                      sortField: _sortField,
                                      sortAsc: _sortAsc,
                                      onSort: _toggleSort,
                                      onRowTap: (b) => showDialog(
                                          context: ctx,
                                          builder: (_) =>
                                              _DetailModal(booking: b)),
                                      onDelete: (b) async {
                                        final ok =
                                            await showDeleteConfirmDialog(
                                                ctx,
                                                'حجز #${_safe(b.id, max: 8)}');
                                        if (ok == true && ctx.mounted) {
                                          ctx
                                              .read<BookingsCubit>()
                                              .deleteBooking(b.id);
                                        }
                                      },
                                    ),
                                    ),
                                  ),
                                ),
                                if (state is BookingActionLoading)
                                  const LoadingOverlay(),
                              ]),
                      ),
                      const Divider(height: 1, color: AppTheme.cardBorder),
                      // ── Pagination ───────────────────────────────────────
                      _Pager(
                        current: _page,
                        total: filtered.length,
                        rpp: _rpp,
                        onChange: (p) => setState(() => _page = p),
                      ),
                    ]),
                  );
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// ─── Table ─────────────────────────────────────────────────────────────────────
class _Table extends StatelessWidget {
  final List<BookingModel> bookings;
  final String sortField;
  final bool sortAsc;
  final void Function(String) onSort;
  final void Function(BookingModel) onRowTap;
  final void Function(BookingModel) onDelete;
  const _Table(
      {required this.bookings,
      required this.sortField,
      required this.sortAsc,
      required this.onSort,
      required this.onRowTap,
      required this.onDelete});

  Widget _si(String f) {
    if (sortField != f) {
      return const Icon(Icons.unfold_more_rounded,
          size: 14, color: AppTheme.textMuted);
    }
    return Icon(
        sortAsc
            ? Icons.keyboard_arrow_up_rounded
            : Icons.keyboard_arrow_down_rounded,
        size: 14,
        color: AppTheme.primary);
  }

  @override
  Widget build(BuildContext context) {
    return Table(
      defaultColumnWidth: const IntrinsicColumnWidth(),
      children: [
        TableRow(
          decoration: const BoxDecoration(color: AppTheme.surface),
          children: [
            _h('الضيف'),
            _h('الفندق'),
            _h('الغرفة'),
            _h('دخول'),
            _h('خروج'),
            _hs('الإجمالي', 'amount'),
            _h('الحالة'),
            _h('الدفع'),
            _h('الطريقة'),
            _hs('التاريخ', 'date'),
            _h(''),
          ],
        ),
        ...bookings.map((b) => _row(context, b)),
      ],
    );
  }

  Widget _h(String l) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Text(l,
            style: const TextStyle(
                color: AppTheme.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5)),
      );

  Widget _hs(String l, String f) => InkWell(
        onTap: () => onSort(f),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(l,
                style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5)),
            const SizedBox(width: 4),
            _si(f),
          ]),
        ),
      );

  Widget _d(String v, {bool bold = false, VoidCallback? onTap}) =>
      GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text(v,
              style: TextStyle(
                  color: bold ? AppTheme.textPrimary : AppTheme.textSecondary,
                  fontWeight:
                      bold ? FontWeight.w500 : FontWeight.w400,
                  fontSize: 13),
              overflow: TextOverflow.ellipsis),
        ),
      );

  TableRow _row(BuildContext ctx, BookingModel b) {
    final fmt = DateFormat('dd MMM yy');
    return TableRow(
      decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.divider))),
      children: [
        _d(_guestName(b), bold: true, onTap: () => onRowTap(b)),
        _d(_safe(b.hotelName), onTap: () => onRowTap(b)),
        _d(_safe(b.roomId, max: 14)),
        _d(fmt.format(b.checkIn)),
        _d(fmt.format(b.checkOut)),
        _d('\$${b.totalAmount.toStringAsFixed(0)}', bold: true),
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: _BookingBadge(status: b.status)),
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: _PayBadge(status: b.paymentStatus)),
        _d(b.paymentMethod ?? '—'),
        _d(fmt.format(b.createdAt)),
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
              child: const Icon(Icons.delete_outline_rounded,
                  color: AppTheme.error, size: 14),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Detail Modal ─────────────────────────────────────────────────────────────
class _DetailModal extends StatelessWidget {
  final BookingModel booking;
  const _DetailModal({required this.booking});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd MMM yyyy');
    return Dialog(
      backgroundColor: AppTheme.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppTheme.cardBorder),
      ),
      child: Container(
        width: 520,
        constraints: const BoxConstraints(maxHeight: 700),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, 20, 12, 0),
            child: Row(children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(9)),
                child: Icon(Icons.receipt_long_rounded,
                    color: AppTheme.primary, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('تفاصيل الحجز',
                        style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                    Text(
                        '#${_safe(booking.id, max: 12, fallback: booking.id).toUpperCase()}',
                        style:
                            TextStyle(color: AppTheme.textMuted, fontSize: 11),
                        overflow: TextOverflow.ellipsis),
                  ])),
              IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: AppTheme.textMuted)),
            ]),
          ),
          const Divider(color: AppTheme.cardBorder),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Sect(title: 'معلومات الضيف', rows: [
                      _InfoRow(label: 'اسم الضيف', value: _guestName(booking)),
                    ]),
                    const SizedBox(height: 16),
                    _Sect(title: 'معلومات الحجز', rows: [
                      _InfoRow(label: 'الفندق', value: _safe(booking.hotelName)),
                      _InfoRow(label: 'رقم الغرفة', value: _safe(booking.roomId)),
                      _InfoRow(
                          label: 'تسجيل الدخول',
                          value: fmt.format(booking.checkIn)),
                      _InfoRow(
                          label: 'تسجيل الخروج',
                          value: fmt.format(booking.checkOut)),
                      _InfoRow(
                          label: 'الإجمالي',
                          value:
                              '\$${booking.totalAmount.toStringAsFixed(2)}'),
                    ]),
                    const SizedBox(height: 16),
                    _Sect(title: 'معلومات الدفع', rows: [
                      _InfoRow(
                          label: 'طريقة الدفع',
                          value: booking.paymentMethod ?? 'غير محدد'),
                      _InfoRow(
                          label: 'تاريخ الإنشاء',
                          value: fmt.format(booking.createdAt)),
                    ]),
                    const SizedBox(height: 16),
                    Row(children: [
                      _BookingBadge(status: booking.status),
                      const SizedBox(width: 8),
                      _PayBadge(status: booking.paymentStatus),
                    ]),
                  ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Sect extends StatelessWidget {
  final String title;
  final List<_InfoRow> rows;
  const _Sect({required this.title, required this.rows});
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title,
          style: TextStyle(
              color: AppTheme.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8)),
      const SizedBox(height: 10),
      Container(
        decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.cardBorder)),
        child: Column(
          children: rows
              .asMap()
              .entries
              .map((e) => Column(children: [
                    e.value,
                    if (e.key < rows.length - 1)
                      const Divider(height: 1, color: AppTheme.divider),
                  ]))
              .toList(),
        ),
      ),
    ]);
  }
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  const _InfoRow({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
            width: 130,
            child: Text(label,
                style: TextStyle(
                    color: AppTheme.textMuted, fontSize: 12))),
        Expanded(
            child: Text(value,
                style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500))),
      ]),
    );
  }
}

// ─── Badges ───────────────────────────────────────────────────────────────────
class _BookingBadge extends StatelessWidget {
  final String status;
  const _BookingBadge({required this.status});
  @override
  Widget build(BuildContext context) {
    Color c;
    String l;
    switch (status.toLowerCase()) {
      case 'confirmed':
        c = AppTheme.accent;
        l = 'مؤكد';
        break;
      case 'cancelled':
        c = AppTheme.error;
        l = 'ملغي';
        break;
      default:
        c = AppTheme.warning;
        l = 'معلق';
    }
    return _Pill(label: l, color: c);
  }
}

class _PayBadge extends StatelessWidget {
  final String status;
  const _PayBadge({required this.status});
  @override
  Widget build(BuildContext context) {
    final paid = status.toLowerCase() == 'paid';
    return _Pill(
        label: paid ? 'مدفوع' : 'معلق',
        color: paid ? AppTheme.accent : const Color(0xFFF97316));
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color color;
  const _Pill({required this.label, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 5,
            height: 5,
            decoration:
                BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(label,
            style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

// ─── Dropdown Filter ──────────────────────────────────────────────────────────
class _Drop extends StatelessWidget {
  final String value, hint;
  final Map<String, String> items;
  final void Function(String) onChanged;
  const _Drop(
      {required this.value,
      required this.hint,
      required this.items,
      required this.onChanged});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
          color: AppTheme.surface,
          border: Border.all(color: AppTheme.cardBorder),
          borderRadius: BorderRadius.circular(8)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          dropdownColor: AppTheme.surface,
          style: const TextStyle(
              color: AppTheme.textSecondary, fontSize: 13),
          items: items.entries
              .map((e) => DropdownMenuItem(
                  value: e.key,
                  child: Text(e.value,
                      style: const TextStyle(fontSize: 13))))
              .toList(),
          onChanged: (v) => onChanged(v ?? ''),
        ),
      ),
    );
  }
}

// ─── Pagination ───────────────────────────────────────────────────────────────
class _Pager extends StatelessWidget {
  final int current, total, rpp;
  final void Function(int) onChange;
  const _Pager(
      {required this.current,
      required this.total,
      required this.rpp,
      required this.onChange});

  @override
  Widget build(BuildContext context) {
    final pages = total == 0 ? 1 : (total / rpp).ceil().clamp(1, 9999);
    final s = total == 0 ? 0 : current * rpp + 1;
    final e = total == 0 ? 0 : ((current + 1) * rpp).clamp(0, total);
    final wStart = (current - 2).clamp(0, (pages - 5).clamp(0, pages));
    final wCount = (pages - wStart).clamp(0, 5);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(children: [
        Text(total > 0 ? 'عرض $s–$e من $total' : 'لا نتائج',
            style: TextStyle(
                color: AppTheme.textSecondary, fontSize: 12)),
        const Spacer(),
        Row(children: [
          _PB(l: '‹', en: current > 0, onTap: () => onChange(current - 1)),
          ...List.generate(wCount, (i) {
            final idx = wStart + i;
            return _PB(
                l: '${idx + 1}',
                active: idx == current,
                onTap: () => onChange(idx));
          }),
          _PB(
              l: '›',
              en: current < pages - 1,
              onTap: () => onChange(current + 1)),
        ]),
      ]),
    );
  }
}

class _PB extends StatelessWidget {
  final String l;
  final bool active, en;
  final VoidCallback onTap;
  const _PB(
      {required this.l,
      this.active = false,
      this.en = true,
      required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        onTap: en ? onTap : null,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: active ? AppTheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
                color:
                    active ? AppTheme.primary : AppTheme.cardBorder),
          ),
          child: Center(
              child: Text(l,
                  style: TextStyle(
                      color: active
                          ? Colors.white
                          : en
                              ? AppTheme.textSecondary
                              : AppTheme.textMuted,
                      fontSize: 12,
                      fontWeight: active
                          ? FontWeight.w600
                          : FontWeight.w400))),
        ),
      ),
    );
  }
}
