import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:admin_dashboard/core/services/injection_container.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';
import 'package:admin_dashboard/core/widgets/app_widgets.dart';
import 'package:admin_dashboard/core/widgets/image_picker_widget.dart';
import 'package:admin_dashboard/features/hotels/data/models/hotel.dart';
import 'package:admin_dashboard/features/hotels/logic/cubit/hotels_cubit.dart';
import 'package:admin_dashboard/features/rooms/data/models/room.dart';
import 'package:admin_dashboard/features/rooms/logic/cubit/rooms_cubit.dart';

class RoomsPage extends StatelessWidget {
  const RoomsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<RoomsCubit>()..loadRooms()),
        BlocProvider(create: (_) => sl<HotelsCubit>()..loadHotels()),
      ],
      child: const _RoomsView(),
    );
  }
}

class _RoomsView extends StatelessWidget {
  const _RoomsView();

  void _showForm(BuildContext context, List<Hotel> hotels, {Room? room}) {
    showDialog(
      context: context,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: context.read<RoomsCubit>()),
          BlocProvider.value(value: context.read<HotelsCubit>()),
        ],
        child: _RoomFormDialog(room: room, hotels: hotels),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RoomsCubit, RoomsState>(
      listener: (context, state) {
        if (state is RoomActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppTheme.accent,
            ),
          );
        } else if (state is RoomActionError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppTheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        // تغيير الـ Column إلى SingleChildScrollView رأسي لحماية الشاشة بالكامل من الـ Overflow
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.only(bottom: 24.h), // مساحة أمان سفلية
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ──────────────────────────────────────────────────
                BlocBuilder<HotelsCubit, HotelsState>(
                  builder: (context, hotelsState) {
                    final hotels = _getHotels(hotelsState);
                    return PageHeader(
                      eyebrow: 'Inventory',
                      title: 'الغرف',
                      subtitle: 'جميع الغرف في عقاراتك مع التوفر المباشر.',
                      action: AppButton(
                        label: 'إضافة غرفة',
                        icon: Icons.add,
                        onPressed: () => _showForm(context, hotels),
                      ),
                    );
                  },
                ),
                SizedBox(height: 20.h),

                // ── Table ────────────────────────────────────────────────────
                // تم إزالة الـ Expanded هنا لأن الأب أصبح Scrollable رأسيًا
                BlocBuilder<RoomsCubit, RoomsState>(
                  builder: (context, state) {
                    if (state is RoomsLoading) {
                      return SizedBox(
                        height: 300.h,
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppTheme.primary,
                          ),
                        ),
                      );
                    }
                    if (state is RoomsError) {
                      return EmptyState(
                        message: state.message,
                        icon: Icons.error_outline,
                        actionLabel: 'Retry',
                        onAction: () => context.read<RoomsCubit>().loadRooms(),
                      );
                    }
                    final rooms = _getRooms(state);
                    if (rooms.isEmpty) {
                      return EmptyState(
                        message: 'No rooms found. Add your first room!',
                        icon: Icons.bed_rounded,
                        actionLabel: 'إضافة غرفة',
                        onAction: () {
                          final hotels = _getHotels(
                            context.read<HotelsCubit>().state,
                          );
                          _showForm(context, hotels);
                        },
                      );
                    }
                    return Stack(
                      children: [
                        BlocBuilder<HotelsCubit, HotelsState>(
                          builder: (context, hotelsState) {
                            final hotels = _getHotels(hotelsState);
                            return _RoomsTable(
                              rooms: rooms,
                              hotels: hotels,
                              onEdit: (r) =>
                                  _showForm(context, hotels, room: r),
                              onDelete: (r) async {
                                final confirm = await showDeleteConfirmDialog(
                                  context,
                                  r.name,
                                );
                                if (confirm == true && context.mounted) {
                                  context.read<RoomsCubit>().deleteRoom(r.id);
                                }
                              },
                            );
                          },
                        ),
                        if (state is RoomActionLoading) const LoadingOverlay(),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Room> _getRooms(RoomsState state) {
    if (state is RoomsLoaded) return state.rooms;
    if (state is RoomActionLoading) return state.rooms;
    if (state is RoomActionSuccess) return state.rooms;
    if (state is RoomActionError) return state.rooms;
    return [];
  }

  List<Hotel> _getHotels(HotelsState state) {
    if (state is HotelsLoaded) return state.hotels;
    if (state is HotelActionSuccess) return state.hotels;
    return [];
  }
}

// ─── Rooms Table ─────────────────────────────────────────────────────────────

class _RoomsTable extends StatelessWidget {
  final List<Room> rooms;
  final List<Hotel> hotels;
  final void Function(Room) onEdit;
  final void Function(Room) onDelete;

  const _RoomsTable({
    required this.rooms,
    required this.hotels,
    required this.onEdit,
    required this.onDelete,
  });

  String _hotelName(String hotelId) {
    try {
      return hotels.firstWhere((h) => h.id == hotelId).name;
    } catch (_) {
      return hotelId.length >= 8 ? hotelId.substring(0, 8) : hotelId;
    }
  }

  // مجموع عرض الأعمدة
  static const double _totalWidth =
      56 + 160 + 160 + 70 + 100 + 90 + 90 + 120 + 100; // 946

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // عداد الغرف
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '${rooms.length} rooms',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13.sp),
            ),
          ),
          const Divider(height: 1, color: AppTheme.cardBorder),

          // ✅ الجدول داخل SingleChildScrollView أفقي + SizedBox بعرض ثابت
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: _totalWidth,
              child: Table(
                columnWidths: const {
                  0: FixedColumnWidth(56), // صورة
                  1: FixedColumnWidth(160), // اسم
                  2: FixedColumnWidth(160), // فندق
                  3: FixedColumnWidth(70), // سعة
                  4: FixedColumnWidth(100), // نوع سرير
                  5: FixedColumnWidth(90), // سعر
                  6: FixedColumnWidth(90), // خصم
                  7: FixedColumnWidth(120), // توفر
                  8: FixedColumnWidth(100), // إجراءات
                },
                children: [
                  _buildHeader(),
                  ...rooms.map((r) => _buildRow(context, r)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  TableRow _buildHeader() {
    const headers = [
      '',
      'Name',
      'Hotel',
      'Capacity',
      'Bed Type',
      'Price',
      'Discount',
      'Availability',
      'Actions',
    ];
    return TableRow(
      decoration: const BoxDecoration(color: AppTheme.surface),
      children: headers
          .map(
            (l) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Text(
                l,
                style: const TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  TableRow _buildRow(BuildContext context, Room r) {
    return TableRow(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.divider)),
      ),
      children: [
        // صورة
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: NetworkImagePreview(
            url: r.mainImage,
            width: 36,
            height: 36,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        // اسم
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text(
            r.name,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        // فندق
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text(
            _hotelName(r.hotelId),
            style: const TextStyle(color: AppTheme.textSecondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        // سعة
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text(
            '${r.capacity}',
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
        ),
        // نوع سرير
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text(
            r.bedType ?? '—',
            style: const TextStyle(color: AppTheme.textSecondary),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        // سعر
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text(
            r.price != null ? '\$${r.price!.toStringAsFixed(0)}' : '—',
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        // خصم
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text(
            r.discountPrice != null
                ? '\$${r.discountPrice!.toStringAsFixed(0)}'
                : '—',
            style: const TextStyle(color: AppTheme.accent),
          ),
        ),
        // توفر
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: StatusBadge.fromStatus(
            r.isAvailable ? 'available' : 'maintenance',
          ),
        ),
        // إجراءات
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () => onEdit(r),
                icon: const Icon(
                  Icons.edit_outlined,
                  color: AppTheme.primary,
                  size: 18,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: () => onDelete(r),
                icon: const Icon(
                  Icons.delete_outline,
                  color: AppTheme.error,
                  size: 18,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Room Form Dialog ─────────────────────────────────────────────────────────

class _RoomFormDialog extends StatefulWidget {
  final Room? room;
  final List<Hotel> hotels;
  const _RoomFormDialog({this.room, required this.hotels});

  @override
  State<_RoomFormDialog> createState() => _RoomFormDialogState();
}

class _RoomFormDialogState extends State<_RoomFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _capacityCtrl;
  late final TextEditingController _bedTypeCtrl;
  late final TextEditingController _areaCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _discountCtrl;
  late final TextEditingController _vrCtrl;

  String? _selectedHotelId;
  bool _isAvailable = true;
  Uint8List? _mainImageBytes;
  String? _mainImageExt;
  List<Uint8List> _galleryBytesList = [];
  List<String> _galleryExtensions = [];

  bool get _isEdit => widget.room != null;

  @override
  void initState() {
    super.initState();
    final r = widget.room;
    _nameCtrl = TextEditingController(text: r?.name ?? '');
    _capacityCtrl = TextEditingController(text: r?.capacity.toString() ?? '2');
    _bedTypeCtrl = TextEditingController(text: r?.bedType ?? '');
    _areaCtrl = TextEditingController(text: r?.area?.toString() ?? '');
    _priceCtrl = TextEditingController(text: r?.price?.toString() ?? '');
    _discountCtrl = TextEditingController(
      text: r?.discountPrice?.toString() ?? '',
    );
    _vrCtrl = TextEditingController(text: r?.vrUrl ?? '');
    _selectedHotelId =
        r?.hotelId ??
        (widget.hotels.isNotEmpty ? widget.hotels.first.id : null);
    _isAvailable = r?.isAvailable ?? true;
  }

  @override
  void dispose() {
    for (final c in [
      _nameCtrl,
      _capacityCtrl,
      _bedTypeCtrl,
      _areaCtrl,
      _priceCtrl,
      _discountCtrl,
      _vrCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedHotelId == null) return;

    final cubit = context.read<RoomsCubit>();
    if (_isEdit) {
      cubit.updateRoom(
        id: widget.room!.id,
        hotelId: _selectedHotelId!,
        name: _nameCtrl.text.trim(),
        capacity: int.tryParse(_capacityCtrl.text) ?? 2,
        bedType: _bedTypeCtrl.text.trim().isEmpty
            ? null
            : _bedTypeCtrl.text.trim(),
        area: int.tryParse(_areaCtrl.text),
        price: double.tryParse(_priceCtrl.text),
        discountPrice: double.tryParse(_discountCtrl.text),
        vrUrl: _vrCtrl.text.trim().isEmpty ? null : _vrCtrl.text.trim(),
        isAvailable: _isAvailable,
        mainImageBytes: _mainImageBytes,
        mainImageExtension: _mainImageExt,
        existingMainImage: widget.room!.mainImage,
        newGalleryBytesList: _galleryBytesList.isEmpty
            ? null
            : _galleryBytesList,
        newGalleryExtensions: _galleryExtensions.isEmpty
            ? null
            : _galleryExtensions,
        existingGallery: widget.room!.gallery,
      );
    } else {
      cubit.createRoom(
        hotelId: _selectedHotelId!,
        name: _nameCtrl.text.trim(),
        capacity: int.tryParse(_capacityCtrl.text) ?? 2,
        bedType: _bedTypeCtrl.text.trim().isEmpty
            ? null
            : _bedTypeCtrl.text.trim(),
        area: int.tryParse(_areaCtrl.text),
        price: double.tryParse(_priceCtrl.text),
        discountPrice: double.tryParse(_discountCtrl.text),
        vrUrl: _vrCtrl.text.trim().isEmpty ? null : _vrCtrl.text.trim(),
        mainImageBytes: _mainImageBytes,
        mainImageExtension: _mainImageExt,
        galleryBytesList: _galleryBytesList.isEmpty ? null : _galleryBytesList,
        galleryExtensions: _galleryExtensions.isEmpty
            ? null
            : _galleryExtensions,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.card,
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 580.w, maxHeight: 680.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Header ────────────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(24.w, 20.h, 12.w, 0),
              child: Row(
                children: [
                  Container(
                    width: 36.w,
                    height: 36.h,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                    ),
                    child: Icon(
                      Icons.bed_rounded,
                      color: AppTheme.textOnPrimary,
                      size: 18.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isEdit ? 'تعديل الغرفة' : 'إضافة غرفة جديدة',
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          _isEdit
                              ? 'تعديل بيانات الغرفة الحالية'
                              : 'أضف غرفة جديدة للفندق',
                          style: TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 12.sp,
                          ),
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
            Divider(height: 20.h, color: AppTheme.border),

            // ── Form ──────────────────────────────────────────────────────
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 4.h),

                      // الفندق
                      _lbl('الفندق *'),
                      SizedBox(height: 8.h),
                      DropdownButtonFormField<String>(
                        value: _selectedHotelId,
                        decoration: const InputDecoration(
                          hintText: 'اختر الفندق',
                          prefixIcon: Icon(Icons.hotel_rounded, size: 18),
                        ),
                        items: widget.hotels
                            .map(
                              (h) => DropdownMenuItem(
                                value: h.id,
                                child: Text(h.name),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _selectedHotelId = v),
                        validator: (v) =>
                            v == null ? 'يرجى اختيار الفندق' : null,
                      ),
                      SizedBox(height: 16.h),

                      // اسم الغرفة
                      _lbl('اسم الغرفة *'),
                      SizedBox(height: 8.h),
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          hintText: 'مثال: #201 · جناح المحيط',
                          prefixIcon: Icon(Icons.bed_outlined, size: 18),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'اسم الغرفة مطلوب'
                            : null,
                      ),
                      SizedBox(height: 16.h),

                      // السعة + نوع السرير
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _lbl('عدد النزلاء *'),
                                SizedBox(height: 8.h),
                                TextFormField(
                                  controller: _capacityCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    hintText: '2',
                                    prefixIcon: Icon(
                                      Icons.people_outline,
                                      size: 18,
                                    ),
                                  ),
                                  validator: (v) =>
                                      (v == null || int.tryParse(v) == null)
                                      ? 'رقم صحيح'
                                      : null,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _lbl('نوع السرير'),
                                SizedBox(height: 8.h),
                                TextFormField(
                                  controller: _bedTypeCtrl,
                                  decoration: const InputDecoration(
                                    hintText: 'King / Twin / Double',
                                    prefixIcon: Icon(
                                      Icons.king_bed_outlined,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),

                      // السعر + الخصم + المساحة
                      // ✅ على موبايل نرصهم فوق بعض
                      LayoutBuilder(
                        builder: (ctx, constraints) {
                          final isNarrow = constraints.maxWidth < 420;
                          if (isNarrow) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _priceField(),
                                SizedBox(height: 12.h),
                                _discountField(),
                                SizedBox(height: 12.h),
                                _areaField(),
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: _priceField()),
                              SizedBox(width: 12.w),
                              Expanded(child: _discountField()),
                              SizedBox(width: 12.w),
                              Expanded(child: _areaField()),
                            ],
                          );
                        },
                      ),
                      SizedBox(height: 16.h),

                      // صورة رئيسية
                      _lbl('الصورة الرئيسية'),
                      SizedBox(height: 8.h),
                      ImagePickerWidget(
                        label: 'اختر صورة رئيسية للغرفة',
                        existingUrl: widget.room?.mainImage,
                        onImagePicked: (bytes, ext) => setState(() {
                          _mainImageBytes = bytes;
                          _mainImageExt = ext;
                        }),
                      ),
                      SizedBox(height: 16.h),

                      // معرض صور
                      _lbl('معرض صور إضافية'),
                      SizedBox(height: 8.h),
                      MultiImagePickerWidget(
                        label: 'اختر صوراً إضافية (اختياري)',
                        existingUrls: widget.room?.gallery ?? [],
                        onImagesPicked: (bytes, exts) => setState(() {
                          _galleryBytesList = bytes;
                          _galleryExtensions = exts;
                        }),
                      ),
                      SizedBox(height: 16.h),

                      // رابط VR
                      _lbl('رابط جولة VR (اختياري)'),
                      SizedBox(height: 8.h),
                      TextFormField(
                        controller: _vrCtrl,
                        decoration: const InputDecoration(
                          hintText: 'https://my360tour.com/...',
                          prefixIcon: Icon(Icons.vrpano_outlined, size: 18),
                        ),
                      ),

                      // التوفر (تعديل فقط)
                      if (_isEdit) ...[
                        SizedBox(height: 16.h),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 10.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.backgroundAlt,
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusMedium,
                            ),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 16.sp,
                                color: AppTheme.textMuted,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                'حالة التوفر',
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                _isAvailable ? 'متاحة' : 'غير متاحة',
                                style: TextStyle(
                                  color: _isAvailable
                                      ? AppTheme.success
                                      : AppTheme.textMuted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Switch(
                                value: _isAvailable,
                                onChanged: (v) =>
                                    setState(() => _isAvailable = v),
                                activeColor: AppTheme.success,
                              ),
                            ],
                          ),
                        ),
                      ],
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ),
            ),

            // ── Actions ───────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppTheme.border)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('إلغاء'),
                  ),
                  SizedBox(width: 10.w),
                  ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: AppTheme.textOnPrimary,
                      padding: EdgeInsets.symmetric(
                        horizontal: 24.w,
                        vertical: 11.h,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppTheme.radiusLarge,
                        ),
                      ),
                    ),
                    child: Text(
                      _isEdit ? 'حفظ التعديلات' : 'إضافة الغرفة',
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Field helpers ─────────────────────────────────────────────────────

  Widget _priceField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _lbl('السعر لليلة (\$) *'),
      SizedBox(height: 8.h),
      TextFormField(
        controller: _priceCtrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(
          hintText: '150',
          prefixIcon: Icon(Icons.attach_money, size: 18),
          helperText: 'مطلوب',
          helperStyle: TextStyle(color: AppTheme.warning, fontSize: 11),
        ),
        validator: (v) {
          if (v == null || v.trim().isEmpty) return 'السعر مطلوب';
          if (double.tryParse(v.trim()) == null) return 'رقم صحيح';
          return null;
        },
      ),
    ],
  );

  Widget _discountField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _lbl('سعر بعد الخصم (\$)'),
      SizedBox(height: 8.h),
      TextFormField(
        controller: _discountCtrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(
          hintText: '120',
          prefixIcon: Icon(Icons.discount_outlined, size: 18),
        ),
      ),
    ],
  );

  Widget _areaField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _lbl('المساحة (م²)'),
      SizedBox(height: 8.h),
      TextFormField(
        controller: _areaCtrl,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          hintText: '45',
          prefixIcon: Icon(Icons.square_foot_outlined, size: 18),
        ),
      ),
    ],
  );

  Widget _lbl(String t) => Text(
    t,
    style: const TextStyle(
      color: AppTheme.textPrimary,
      fontSize: 13,
      fontWeight: FontWeight.w500,
    ),
  );
}
