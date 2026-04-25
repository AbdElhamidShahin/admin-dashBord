import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/services/injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/image_picker_widget.dart';
import '../../../cities/domain/entities/city.dart';
import '../../../cities/presentation/cubit/cities_cubit.dart';
import '../../../cities/presentation/cubit/cities_state.dart';
import '../../domain/entities/hotel.dart';
import '../cubit/hotels_cubit.dart';
import '../cubit/hotels_state.dart';

class HotelsPage extends StatelessWidget {
  const HotelsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<HotelsCubit>()..loadHotels()),
        BlocProvider(create: (_) => sl<CitiesCubit>()..loadCities()),
      ],
      child: const _HotelsView(),
    );
  }
}

class _HotelsView extends StatelessWidget {
  const _HotelsView();

  void _showForm(BuildContext context, List<City> cities, {Hotel? hotel}) {
    showDialog(
      context: context,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: context.read<HotelsCubit>()),
          BlocProvider.value(value: context.read<CitiesCubit>()),
        ],
        child: _HotelFormDialog(hotel: hotel, cities: cities),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HotelsCubit, HotelsState>(
      listener: (context, state) {
        if (state is HotelActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.message),
            backgroundColor: AppTheme.accent,
          ));
        } else if (state is HotelActionError) {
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
              BlocBuilder<CitiesCubit, CitiesState>(
                builder: (context, citiesState) {
                  final cities = _getCities(citiesState);
                  return PageHeader(
                    title: 'Hotels',
                    subtitle: 'Manage all hotels across cities',
                    action: AppButton(
                      label: 'Add Hotel',
                      icon: Icons.add,
                      onPressed: () => _showForm(context, cities),
                    ),
                  );
                },
              ),
              SizedBox(height: 24.h),
              Expanded(
                child: BlocBuilder<HotelsCubit, HotelsState>(
                  builder: (context, state) {
                    if (state is HotelsLoading) {
                      return const Center(
                          child: CircularProgressIndicator(
                              color: AppTheme.primary));
                    }
                    if (state is HotelsError) {
                      return EmptyState(
                        message: state.message,
                        icon: Icons.error_outline,
                        actionLabel: 'Retry',
                        onAction: () =>
                            context.read<HotelsCubit>().loadHotels(),
                      );
                    }
                    final hotels = _getHotels(state);
                    if (hotels.isEmpty) {
                      return EmptyState(
                        message: 'No hotels found. Add your first hotel!',
                        icon: Icons.hotel_rounded,
                        actionLabel: 'Add Hotel',
                        onAction: () {
                          final cities = _getCities(
                              context.read<CitiesCubit>().state);
                          _showForm(context, cities);
                        },
                      );
                    }
                    return Stack(
                      children: [
                        BlocBuilder<CitiesCubit, CitiesState>(
                          builder: (context, citiesState) {
                            final cities = _getCities(citiesState);
                            return _HotelsTable(
                              hotels: hotels,
                              cities: cities,
                              onEdit: (h) => _showForm(context, cities, hotel: h),
                              onDelete: (h) async {
                                final confirm =
                                    await showDeleteConfirmDialog(context, h.name);
                                if (confirm == true && context.mounted) {
                                  context.read<HotelsCubit>().deleteHotel(h.id);
                                }
                              },
                            );
                          },
                        ),
                        if (state is HotelActionLoading)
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

  List<Hotel> _getHotels(HotelsState state) {
    if (state is HotelsLoaded) return state.hotels;
    if (state is HotelActionLoading) return state.hotels;
    if (state is HotelActionSuccess) return state.hotels;
    if (state is HotelActionError) return state.hotels;
    return [];
  }

  List<City> _getCities(CitiesState state) {
    if (state is CitiesLoaded) return state.cities;
    if (state is CityActionSuccess) return state.cities;
    return [];
  }
}

class _HotelsTable extends StatelessWidget {
  final List<Hotel> hotels;
  final List<City> cities;
  final void Function(Hotel) onEdit;
  final void Function(Hotel) onDelete;

  const _HotelsTable({
    required this.hotels,
    required this.cities,
    required this.onEdit,
    required this.onDelete,
  });

  String _cityName(String cityId) {
    try {
      return cities.firstWhere((c) => c.id == cityId).name;
    } catch (_) {
      return cityId.length >= 8 ? cityId.substring(0, 8) : cityId;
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
            child: Text('${hotels.length} hotels',
                style: TextStyle(
                    color: AppTheme.textSecondary, fontSize: 13.sp)),
          ),
          const Divider(height: 1, color: AppTheme.cardBorder),
          Expanded(
            child: SingleChildScrollView(
              child: Table(
                columnWidths: const {
                  0: FixedColumnWidth(56),
                  1: FlexColumnWidth(2.5),
                  2: FlexColumnWidth(1.5),
                  3: FlexColumnWidth(1.5),
                  4: FlexColumnWidth(1),
                  5: FlexColumnWidth(1.5),
                  6: FlexColumnWidth(1.5),
                  7: FixedColumnWidth(120),
                },
                children: [
                  _buildHeader(),
                  ...hotels.map((h) => _buildRow(context, h)),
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
      children: ['', 'Name', 'City', 'Category', 'Rating', 'Price From', 'Status', 'Actions']
          .map((l) => Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 12),
                child: Text(l,
                    style: const TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5)),
              ))
          .toList(),
    );
  }

  TableRow _buildRow(BuildContext context, Hotel h) {
    return TableRow(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.divider)),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: NetworkImagePreview(
            url: h.mainImages.isNotEmpty ? h.mainImages.first : null,
            width: 36,
            height: 36,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text(h.name,
              style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text(_cityName(h.cityId),
              style: const TextStyle(color: AppTheme.textSecondary)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(h.category,
                style: const TextStyle(
                    color: AppTheme.primary, fontSize: 11)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            children: [
              const Icon(Icons.star_rounded,
                  color: AppTheme.warning, size: 14),
              const SizedBox(width: 4),
              Text(h.rating.toStringAsFixed(1),
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 13)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text(
            h.priceStartsFrom != null
                ? '\$${h.priceStartsFrom!.toStringAsFixed(0)}'
                : '—',
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: StatusBadge(isActive: !h.isDeleted),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              IconButton(
                onPressed: () => onEdit(h),
                icon: const Icon(Icons.edit_outlined,
                    color: AppTheme.primary, size: 18),
                tooltip: 'Edit',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: () => onDelete(h),
                icon: const Icon(Icons.delete_outline,
                    color: AppTheme.error, size: 18),
                tooltip: 'Delete',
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

class _HotelFormDialog extends StatefulWidget {
  final Hotel? hotel;
  final List<City> cities;
  const _HotelFormDialog({this.hotel, required this.cities});

  @override
  State<_HotelFormDialog> createState() => _HotelFormDialogState();
}

class _HotelFormDialogState extends State<_HotelFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _latCtrl;
  late final TextEditingController _lngCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _cancelCtrl;
  String? _selectedCityId;
  String _category = 'Popular';
  List<Uint8List> _imageBytesList = [];
  List<String> _imageExtensions = [];

  bool get _isEdit => widget.hotel != null;

  final _categories = ['Popular', 'Luxury', 'Budget', 'Business', 'Resort', 'Boutique'];

  @override
  void initState() {
    super.initState();
    final h = widget.hotel;
    _nameCtrl = TextEditingController(text: h?.name ?? '');
    _descCtrl = TextEditingController(text: h?.description ?? '');
    _addressCtrl = TextEditingController(text: h?.address ?? '');
    _latCtrl = TextEditingController(text: h?.lat?.toString() ?? '');
    _lngCtrl = TextEditingController(text: h?.lng?.toString() ?? '');
    _priceCtrl =
        TextEditingController(text: h?.priceStartsFrom?.toString() ?? '');
    _cancelCtrl =
        TextEditingController(text: h?.cancellationPolicy ?? '');
    _selectedCityId = h?.cityId ??
        (widget.cities.isNotEmpty ? widget.cities.first.id : null);
    _category = h?.category ?? 'Popular';
  }

  @override
  void dispose() {
    for (final c in [
      _nameCtrl, _descCtrl, _addressCtrl, _latCtrl,
      _lngCtrl, _priceCtrl, _cancelCtrl
    ]) { c.dispose(); }
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedCityId == null) return;
    final cubit = context.read<HotelsCubit>();
    if (_isEdit) {
      cubit.updateHotel(
        id: widget.hotel!.id,
        cityId: _selectedCityId!,
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        address: _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
        lat: double.tryParse(_latCtrl.text),
        lng: double.tryParse(_lngCtrl.text),
        category: _category,
        cancellationPolicy: _cancelCtrl.text.trim().isEmpty ? null : _cancelCtrl.text.trim(),
        priceStartsFrom: double.tryParse(_priceCtrl.text),
        newImageBytesList: _imageBytesList.isEmpty ? null : _imageBytesList,
        newImageExtensions: _imageExtensions.isEmpty ? null : _imageExtensions,
        existingImages: widget.hotel!.mainImages,
      );
    } else {
      cubit.createHotel(
        cityId: _selectedCityId!,
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        address: _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
        lat: double.tryParse(_latCtrl.text),
        lng: double.tryParse(_lngCtrl.text),
        category: _category,
        cancellationPolicy: _cancelCtrl.text.trim().isEmpty ? null : _cancelCtrl.text.trim(),
        priceStartsFrom: double.tryParse(_priceCtrl.text),
        imageBytesList: _imageBytesList.isEmpty ? null : _imageBytesList,
        imageExtensions: _imageExtensions.isEmpty ? null : _imageExtensions,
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
        constraints: BoxConstraints(maxHeight: 0.85.sh),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(24.w, 20.h, 12.w, 0),
              child: Row(
                children: [
                  Text(_isEdit ? 'Edit Hotel' : 'Add Hotel',
                      style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600)),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: AppTheme.textMuted),
                  ),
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
                      _label('City'),
                      SizedBox(height: 8.h),
                      DropdownButtonFormField<String>(
                        value: _selectedCityId,
                        dropdownColor: AppTheme.surface,
                        style: const TextStyle(color: AppTheme.textPrimary),
                        decoration: const InputDecoration(),
                        items: widget.cities
                            .map((c) => DropdownMenuItem(
                                  value: c.id,
                                  child: Text(c.name),
                                ))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _selectedCityId = v),
                        validator: (v) =>
                            v == null ? 'Please select a city' : null,
                      ),
                      SizedBox(height: 16.h),
                      _label('Hotel Name'),
                      SizedBox(height: 8.h),
                      TextFormField(
                        controller: _nameCtrl,
                        style: const TextStyle(color: AppTheme.textPrimary),
                        decoration: const InputDecoration(hintText: 'e.g. Grand Hyatt'),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Name required'
                            : null,
                      ),
                      SizedBox(height: 16.h),
                      _label('Description'),
                      SizedBox(height: 8.h),
                      TextFormField(
                        controller: _descCtrl,
                        style: const TextStyle(color: AppTheme.textPrimary),
                        maxLines: 3,
                        decoration: const InputDecoration(
                            hintText: 'Hotel description...'),
                      ),
                      SizedBox(height: 16.h),
                      _label('Address'),
                      SizedBox(height: 8.h),
                      TextFormField(
                        controller: _addressCtrl,
                        style: const TextStyle(color: AppTheme.textPrimary),
                        decoration: const InputDecoration(hintText: '123 Main St'),
                      ),
                      SizedBox(height: 16.h),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _label('Latitude'),
                                SizedBox(height: 8.h),
                                TextFormField(
                                  controller: _latCtrl,
                                  style: const TextStyle(
                                      color: AppTheme.textPrimary),
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                                  decoration:
                                      const InputDecoration(hintText: '30.0444'),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _label('Longitude'),
                                SizedBox(height: 8.h),
                                TextFormField(
                                  controller: _lngCtrl,
                                  style: const TextStyle(
                                      color: AppTheme.textPrimary),
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                                  decoration:
                                      const InputDecoration(hintText: '31.2357'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _label('Category'),
                                SizedBox(height: 8.h),
                                DropdownButtonFormField<String>(
                                  value: _category,
                                  dropdownColor: AppTheme.surface,
                                  style: const TextStyle(
                                      color: AppTheme.textPrimary),
                                  decoration: const InputDecoration(),
                                  items: _categories
                                      .map((c) => DropdownMenuItem(
                                            value: c,
                                            child: Text(c),
                                          ))
                                      .toList(),
                                  onChanged: (v) =>
                                      setState(() => _category = v!),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _label('Price Starts From (\$)'),
                                SizedBox(height: 8.h),
                                TextFormField(
                                  controller: _priceCtrl,
                                  style: const TextStyle(
                                      color: AppTheme.textPrimary),
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  decoration:
                                      const InputDecoration(hintText: '99.00'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      _label('Cancellation Policy'),
                      SizedBox(height: 8.h),
                      TextFormField(
                        controller: _cancelCtrl,
                        style: const TextStyle(color: AppTheme.textPrimary),
                        decoration: const InputDecoration(
                            hintText: 'Free cancellation within 24 hours...'),
                      ),
                      SizedBox(height: 20.h),
                      MultiImagePickerWidget(
                        label: 'Hotel Images',
                        existingUrls: widget.hotel?.mainImages ?? [],
                        onImagesPicked: (bytesList, exts) {
                          _imageBytesList = bytesList;
                          _imageExtensions = exts;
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
                    label: _isEdit ? 'Update Hotel' : 'Create Hotel',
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
