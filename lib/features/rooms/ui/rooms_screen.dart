import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:admin_dashboard/core/services/injection_container.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';
import 'package:admin_dashboard/core/widgets/app_widgets.dart';
import 'package:admin_dashboard/core/widgets/image_picker_widget.dart';
import 'package:admin_dashboard/features/hotels/data/hotel.dart';
import 'package:admin_dashboard/features/hotels/logic/hotels_cubit.dart';
import 'package:admin_dashboard/features/hotels/logic/hotels_state.dart';
import 'package:admin_dashboard/features/rooms/data/room.dart';
import 'package:admin_dashboard/features/rooms/logic/rooms_cubit.dart';
import 'package:admin_dashboard/features/rooms/logic/rooms_state.dart';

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
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.message),
            backgroundColor: AppTheme.accent,
          ));
        } else if (state is RoomActionError) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.message),
            backgroundColor: AppTheme.error,
          ));
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: Padding(
          padding: EdgeInsets.all(28.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BlocBuilder<HotelsCubit, HotelsState>(
                builder: (context, hotelsState) {
                  final hotels = _getHotels(hotelsState);
                  return PageHeader(
                    title: 'الغرف',
                    subtitle: 'Manage all rooms across hotels',
                    action: AppButton(
                      label: 'إضافة غرفة',
                      icon: Icons.add,
                      onPressed: () => _showForm(context, hotels),
                    ),
                  );
                },
              ),
              SizedBox(height: 24.h),
              Expanded(
                child: BlocBuilder<RoomsCubit, RoomsState>(
                  builder: (context, state) {
                    if (state is RoomsLoading) {
                      return const Center(
                          child: CircularProgressIndicator(
                              color: AppTheme.primary));
                    }
                    if (state is RoomsError) {
                      return EmptyState(
                        message: state.message,
                        icon: Icons.error_outline,
                        actionLabel: 'Retry',
                        onAction: () =>
                            context.read<RoomsCubit>().loadRooms(),
                      );
                    }
                    final rooms = _getRooms(state);
                    if (rooms.isEmpty) {
                      return EmptyState(
                        message: 'No rooms found. Add your first room!',
                        icon: Icons.bed_rounded,
                        actionLabel: 'إضافة غرفة',
                        onAction: () {
                          final hotels =
                              _getHotels(context.read<HotelsCubit>().state);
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
                              onEdit: (r) => _showForm(context, hotels, room: r),
                              onDelete: (r) async {
                                final confirm =
                                    await showDeleteConfirmDialog(context, r.name);
                                if (confirm == true && context.mounted) {
                                  context.read<RoomsCubit>().deleteRoom(r.id);
                                }
                              },
                            );
                          },
                        ),
                        if (state is RoomActionLoading)
                          const LoadingOverlay(),
                      ],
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

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Text('${rooms.length} rooms',
                style: TextStyle(
                    color: AppTheme.textSecondary, fontSize: 13.sp)),
          ),
          const Divider(height: 1, color: AppTheme.cardBorder),
          Expanded(
            child: SingleChildScrollView(
              child: Table(
                columnWidths: const {
                  0: FixedColumnWidth(56),
                  1: FlexColumnWidth(2),
                  2: FlexColumnWidth(2),
                  3: FlexColumnWidth(1),
                  4: FlexColumnWidth(1.2),
                  5: FlexColumnWidth(1.2),
                  6: FlexColumnWidth(1),
                  7: FlexColumnWidth(1.2),
                  8: FixedColumnWidth(120),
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
    return TableRow(
      decoration: const BoxDecoration(color: AppTheme.surface),
      children: [
        '', 'Name', 'Hotel', 'Capacity', 'Bed Type', 'Price', 'Discount', 'Availability', 'Actions'
      ].map((l) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Text(l,
                style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5)),
          )).toList(),
    );
  }

  TableRow _buildRow(BuildContext context, Room r) {
    return TableRow(
      decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.divider))),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: NetworkImagePreview(
            url: r.mainImage,
            width: 36,
            height: 36,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text(r.name,
              style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text(_hotelName(r.hotelId),
              style: const TextStyle(color: AppTheme.textSecondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text('${r.capacity}',
              style: const TextStyle(color: AppTheme.textSecondary)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text(r.bedType ?? '—',
              style: const TextStyle(color: AppTheme.textSecondary)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text(
            r.price != null ? '\$${r.price!.toStringAsFixed(0)}' : '—',
            style: const TextStyle(
                color: AppTheme.textPrimary, fontWeight: FontWeight.w500),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text(
            r.discountPrice != null
                ? '\$${r.discountPrice!.toStringAsFixed(0)}'
                : '—',
            style: const TextStyle(color: AppTheme.accent),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: StatusBadge(
            isActive: r.isAvailable,
            activeLabel: 'Available',
            inactiveLabel: 'Unavailable',
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              IconButton(
                onPressed: () => onEdit(r),
                icon: const Icon(Icons.edit_outlined,
                    color: AppTheme.primary, size: 18),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: () => onDelete(r),
                icon: const Icon(Icons.delete_outline,
                    color: AppTheme.error, size: 18),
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
    _discountCtrl =
        TextEditingController(text: r?.discountPrice?.toString() ?? '');
    _vrCtrl = TextEditingController(text: r?.vrUrl ?? '');
    _selectedHotelId = r?.hotelId ??
        (widget.hotels.isNotEmpty ? widget.hotels.first.id : null);
    _isAvailable = r?.isAvailable ?? true;
  }

  @override
  void dispose() {
    for (final c in [
      _nameCtrl, _capacityCtrl, _bedTypeCtrl, _areaCtrl,
      _priceCtrl, _discountCtrl, _vrCtrl
    ]) { c.dispose(); }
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
        bedType: _bedTypeCtrl.text.trim().isEmpty ? null : _bedTypeCtrl.text.trim(),
        area: int.tryParse(_areaCtrl.text),
        price: double.tryParse(_priceCtrl.text),
        discountPrice: double.tryParse(_discountCtrl.text),
        vrUrl: _vrCtrl.text.trim().isEmpty ? null : _vrCtrl.text.trim(),
        isAvailable: _isAvailable,
        mainImageBytes: _mainImageBytes,
        mainImageExtension: _mainImageExt,
        existingMainImage: widget.room!.mainImage,
        newGalleryBytesList: _galleryBytesList.isEmpty ? null : _galleryBytesList,
        newGalleryExtensions: _galleryExtensions.isEmpty ? null : _galleryExtensions,
        existingGallery: widget.room!.gallery,
      );
    } else {
      cubit.createRoom(
        hotelId: _selectedHotelId!,
        name: _nameCtrl.text.trim(),
        capacity: int.tryParse(_capacityCtrl.text) ?? 2,
        bedType: _bedTypeCtrl.text.trim().isEmpty ? null : _bedTypeCtrl.text.trim(),
        area: int.tryParse(_areaCtrl.text),
        price: double.tryParse(_priceCtrl.text),
        discountPrice: double.tryParse(_discountCtrl.text),
        vrUrl: _vrCtrl.text.trim().isEmpty ? null : _vrCtrl.text.trim(),
        mainImageBytes: _mainImageBytes,
        mainImageExtension: _mainImageExt,
        galleryBytesList: _galleryBytesList.isEmpty ? null : _galleryBytesList,
        galleryExtensions: _galleryExtensions.isEmpty ? null : _galleryExtensions,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppTheme.cardBorder),
      ),
      child: Container(
        width: 600.w,
        constraints: BoxConstraints(maxHeight: 0.90.sh),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(24.w, 20.h, 12.w, 0),
              child: Row(
                children: [
                  Text(_isEdit ? 'Edit Room' : 'إضافة غرفة',
                      style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600)),
                  const Spacer(),
                  IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close,
                          color: AppTheme.textMuted)),
                ],
              ),
            ),
            const Divider(color: AppTheme.cardBorder),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(24.w),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Hotel'),
                      SizedBox(height: 8.h),
                      DropdownButtonFormField<String>(
                        value: _selectedHotelId,
                        dropdownColor: AppTheme.surface,
                        style: const TextStyle(color: AppTheme.textPrimary),
                        decoration: const InputDecoration(),
                        items: widget.hotels
                            .map((h) => DropdownMenuItem(
                                  value: h.id,
                                  child: Text(h.name),
                                ))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _selectedHotelId = v),
                        validator: (v) =>
                            v == null ? 'Select a hotel' : null,
                      ),
                      SizedBox(height: 16.h),
                      _label('Room Name'),
                      SizedBox(height: 8.h),
                      TextFormField(
                        controller: _nameCtrl,
                        style: const TextStyle(color: AppTheme.textPrimary),
                        decoration:
                            const InputDecoration(hintText: 'e.g. Deluxe Suite'),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Name required'
                            : null,
                      ),
                      SizedBox(height: 16.h),
                      Row(children: [
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Capacity'),
                            SizedBox(height: 8.h),
                            TextFormField(
                              controller: _capacityCtrl,
                              style: const TextStyle(color: AppTheme.textPrimary),
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(hintText: '2'),
                              validator: (v) => v == null || int.tryParse(v) == null
                                  ? 'Enter a number'
                                  : null,
                            ),
                          ],
                        )),
                        SizedBox(width: 12.w),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Bed Type'),
                            SizedBox(height: 8.h),
                            TextFormField(
                              controller: _bedTypeCtrl,
                              style: const TextStyle(color: AppTheme.textPrimary),
                              decoration: const InputDecoration(hintText: 'King / Twin'),
                            ),
                          ],
                        )),
                      ]),
                      SizedBox(height: 16.h),
                      Row(children: [
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Area (m²)'),
                            SizedBox(height: 8.h),
                            TextFormField(
                              controller: _areaCtrl,
                              style: const TextStyle(color: AppTheme.textPrimary),
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(hintText: '45'),
                            ),
                          ],
                        )),
                        SizedBox(width: 12.w),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Price (\$)'),
                            SizedBox(height: 8.h),
                            TextFormField(
                              controller: _priceCtrl,
                              style: const TextStyle(color: AppTheme.textPrimary),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(hintText: '150.00'),
                            ),
                          ],
                        )),
                        SizedBox(width: 12.w),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Discount Price (\$)'),
                            SizedBox(height: 8.h),
                            TextFormField(
                              controller: _discountCtrl,
                              style: const TextStyle(color: AppTheme.textPrimary),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(hintText: '120.00'),
                            ),
                          ],
                        )),
                      ]),
                      SizedBox(height: 16.h),
                      _label('VR URL'),
                      SizedBox(height: 8.h),
                      TextFormField(
                        controller: _vrCtrl,
                        style: const TextStyle(color: AppTheme.textPrimary),
                        decoration: const InputDecoration(hintText: 'https://...'),
                      ),
                      if (_isEdit) ...[
                        SizedBox(height: 16.h),
                        Row(
                          children: [
                            Text('Availability',
                                style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w500)),
                            const Spacer(),
                            Switch(
                              value: _isAvailable,
                              onChanged: (v) =>
                                  setState(() => _isAvailable = v),
                              activeColor: AppTheme.accent,
                            ),
                            Text(
                              _isAvailable ? 'Available' : 'Unavailable',
                              style: TextStyle(
                                  color: _isAvailable
                                      ? AppTheme.accent
                                      : AppTheme.textMuted,
                                  fontSize: 13.sp),
                            ),
                          ],
                        ),
                      ],
                      SizedBox(height: 20.h),
                      ImagePickerWidget(
                        label: 'Main Image',
                        existingUrl: widget.room?.mainImage,
                        onImagePicked: (bytes, ext) {
                          _mainImageBytes = bytes;
                          _mainImageExt = ext;
                        },
                        height: 120,
                      ),
                      SizedBox(height: 16.h),
                      MultiImagePickerWidget(
                        label: 'Gallery Images',
                        existingUrls: widget.room?.gallery ?? [],
                        onImagesPicked: (bytesList, exts) {
                          _galleryBytesList = bytesList;
                          _galleryExtensions = exts;
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(color: AppTheme.cardBorder),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AppButton(
                    label: 'Cancel',
                    isOutlined: true,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  SizedBox(width: 12.w),
                  AppButton(
                    label: _isEdit ? 'Update Room' : 'Create Room',
                    icon: _isEdit ? Icons.save_outlined : Icons.add,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Text(text,
      style: TextStyle(
          color: AppTheme.textSecondary,
          fontSize: 13.sp,
          fontWeight: FontWeight.w500));
}
