import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';
import 'package:admin_dashboard/core/widgets/app_widgets.dart';
import 'package:admin_dashboard/core/widgets/image_picker_widget.dart';
import 'package:admin_dashboard/features/cities/data/models/city.dart';
import 'package:admin_dashboard/features/hotels/data/models/hotel.dart';
import 'package:admin_dashboard/features/hotels/logic/cubit/hotels_cubit.dart';

class HotelFormDialog extends StatefulWidget {
  final Hotel? hotel;
  final List<City> cities;
  const HotelFormDialog({super.key, this.hotel, required this.cities});

  @override
  State<HotelFormDialog> createState() => _HotelFormDialogState();
}

class _HotelFormDialogState extends State<HotelFormDialog> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl    = TextEditingController();
  final _descCtrl    = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _priceCtrl   = TextEditingController();
  final _ratingCtrl  = TextEditingController();
  final _reviewCtrl  = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _cancelPolicyCtrl = TextEditingController();
  String? _selectedCityId;
  Map<String, bool> _amenities = {};
  List<Uint8List> _newImages   = [];
  List<String> _newExts        = [];
  bool _isLoading = false;

  bool get _isEdit => widget.hotel != null;

  @override
  void initState() {
    super.initState();
    final h = widget.hotel;
    _nameCtrl.text = h?.name ?? '';
    _descCtrl.text = h?.description ?? '';
    _addressCtrl.text = h?.address ?? '';
    _priceCtrl.text = h?.priceStartsFrom.toString() ?? '';
    _ratingCtrl.text = h?.rating.toString() ?? '0';
    _reviewCtrl.text = h?.reviewsCount.toString() ?? '0';
    _locationCtrl.text = h?.location ?? '';
    _latCtrl.text = h?.lat.toString() ?? '';
    _lngCtrl.text = h?.lng.toString() ?? '';
    _categoryCtrl.text = h?.category ?? 'Popular';
    _cancelPolicyCtrl.text = h?.cancellationPolicy ?? '';

    _selectedCityId = h?.cityId ?? (widget.cities.isNotEmpty ? widget.cities.first.id : null);

    _amenities = Map<String, bool>.from(h?.amenities ?? {
      'wifi': true,
      'swimming_pool': false,
      'parking': false,
      'restaurant': false,
      'gym': false,
    });
  }

  @override
  void dispose() {
    for (final c in [_nameCtrl, _descCtrl, _addressCtrl, _priceCtrl,
                     _ratingCtrl, _reviewCtrl, _locationCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);

    final hotel = Hotel(
      id: _isEdit ? widget.hotel!.id : '',
      cityId: _selectedCityId!,
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      lat: double.tryParse(_latCtrl.text) ?? 0.0,
      lng: double.tryParse(_lngCtrl.text) ?? 0.0,
      priceStartsFrom: double.tryParse(_priceCtrl.text) ?? 0.0,
      rating: double.tryParse(_ratingCtrl.text) ?? 0.0,
      reviewsCount: int.tryParse(_reviewCtrl.text) ?? 0,
      category: _categoryCtrl.text.trim(),
      cancellationPolicy: _cancelPolicyCtrl.text.trim(),
      location: _locationCtrl.text.trim(),
      mainImages: _isEdit ? widget.hotel!.mainImages : [],
      amenities: _amenities,
      views: _isEdit ? widget.hotel!.views : [], // يمكنك إضافة منطق لتعديلها لاحقاً
    );

    context.read<HotelsCubit>().saveHotel(
      hotel: hotel,
      imageBytesList: _newImages.isEmpty ? null : _newImages,
      imageExtensions: _newExts.isEmpty ? null : _newExts,
      isUpdate: _isEdit,
    ).then((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }
  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.card,
      insetPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 580, maxHeight: 660),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // ── Header ──────────────────────────────────────────────────────
          Padding(
            padding: EdgeInsets.fromLTRB(24, 20, 12, 0),
            child: Row(children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                ),
                child: Icon(Icons.hotel_rounded, color: AppTheme.textOnPrimary, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    _isEdit ? 'تعديل الفندق' : 'إضافة فندق جديد',
                    style: TextStyle(color: AppTheme.textPrimary,
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    _isEdit ? 'تعديل بيانات الفندق الحالي' : 'أضف فندقاً جديداً لمحفظتك',
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                  ),
                ]),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, color: AppTheme.textMuted),
              ),
            ]),
          ),
          Divider(height: 20.h, color: AppTheme.border),
          // ── Form ────────────────────────────────────────────────────────
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 4),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // صور الفندق
                    _SectionLabel('صور الفندق'),
                    const SizedBox(height: 8),
                    MultiImagePickerWidget(
                      label: 'اختر صوراً للفندق',
                      existingUrls: widget.hotel?.mainImages ?? [],
                      onImagesPicked: (bytes, exts) => setState(() {
                        _newImages = bytes;
                        _newExts   = exts;
                      }),
                    ),
                    const SizedBox(height: 20),

                    // المدينة
                    _SectionLabel('المدينة *'),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedCityId,
                      decoration: const InputDecoration(
                        hintText: 'اختر المدينة',
                        prefixIcon: Icon(Icons.location_on_outlined, size: 18),
                      ),
                      items: widget.cities
                          .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedCityId = v),
                      validator: (v) => v == null ? 'يرجى اختيار المدينة' : null,
                    ),
                    const SizedBox(height: 16),

                    // اسم الفندق
                    _SectionLabel('اسم الفندق *'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        hintText: 'مثال: فندق القاهرة الكبير',
                        prefixIcon: Icon(Icons.business_rounded, size: 18),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'اسم الفندق مطلوب' : null,
                    ),
                    const SizedBox(height: 16),

                    // الوصف
                    _SectionLabel('وصف الفندق'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _descCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'اكتب وصفاً مختصراً للفندق...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // السعر والعنوان
                    Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          _SectionLabel('السعر يبدأ من (\$)'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _priceCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              hintText: '150',
                              prefixIcon: Icon(Icons.attach_money, size: 18),
                            ),
                          ),
                        ]),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          _SectionLabel('التقييم (1-5)'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _ratingCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              hintText: '4.5',
                              prefixIcon: Icon(Icons.star_outline_rounded, size: 18),
                            ),
                            validator: (v) {
                              if (v != null && v.isNotEmpty) {
                                final d = double.tryParse(v);
                                if (d == null || d < 1 || d > 5) {
                                  return '1 إلى 5';
                                }
                              }
                              return null;
                            },
                          ),
                        ]),
                      ),
                    ]),
                    const SizedBox(height: 16),

                    // العنوان
                    _SectionLabel('العنوان'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _addressCtrl,
                      decoration: const InputDecoration(
                        hintText: 'مثال: 15 شارع النيل، القاهرة',
                        prefixIcon: Icon(Icons.place_outlined, size: 18),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // المرافق
                    _SectionLabel('المرافق المتاحة'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: _amenities.entries.map((e) {
                        final labels = {
                          'wifi':          'واي فاي',
                          'swimming_pool': 'مسبح',
                          'parking':       'مواقف سيارات',
                          'restaurant':    'مطعم',
                          'gym':           'صالة رياضية',
                        };
                        return _AmenityChip(
                          label: labels[e.key] ?? e.key,
                          value: e.value,
                          onChanged: (v) => setState(() => _amenities[e.key] = v),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // رابط الموقع
                    _SectionLabel('رابط الموقع على الخريطة'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _locationCtrl,
                      decoration: const InputDecoration(
                        hintText: 'https://maps.google.com/...',
                        prefixIcon: Icon(Icons.map_outlined, size: 18),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
          // ── Actions ─────────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppTheme.border)),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('إلغاء'),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: AppTheme.textOnPrimary,
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 11),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 18, height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white,
                        ),
                      )
                    : Text(
                        _isEdit ? 'حفظ التعديلات' : 'إضافة الفندق',
                        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                      ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ── Helper widgets ───────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(
          color: AppTheme.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ));
  }
}

class _AmenityChip extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _AmenityChip(
      {required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: value
              ? AppTheme.primary.withOpacity(0.10)
              : AppTheme.backgroundAlt,
          borderRadius: BorderRadius.circular(AppTheme.radiusPill),
          border: Border.all(
            color: value ? AppTheme.primary.withOpacity(0.30) : AppTheme.border,
          ),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(
            value ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 14,
            color: value ? AppTheme.primary : AppTheme.textMuted,
          ),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: value ? AppTheme.primary : AppTheme.textMuted,
              )),
        ]),
      ),
    );
  }
}
