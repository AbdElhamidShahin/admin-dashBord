import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:admin_dashboard/core/widgets/app_widgets.dart'; // تأكد من المسارات
import 'package:admin_dashboard/core/widgets/image_picker_widget.dart';
import 'package:admin_dashboard/features/cities/data/city.dart';
import 'package:admin_dashboard/features/hotels/data/hotel.dart';
import '../../../../core/utils/hotel_form_controllers.dart';
import 'hotel_form_components.dart';

class HotelFormDialog extends StatefulWidget {
  final Hotel? hotel;
  final List<City> cities;

  const HotelFormDialog({super.key, this.hotel, required this.cities});

  @override
  State<HotelFormDialog> createState() => _HotelFormDialogState();
}

class _HotelFormDialogState extends State<HotelFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late HotelFormControllers _controllers;
  String? _selectedCityId;
  Map<String, bool> _amenities = {};
  List<Uint8List> _newImages = [];
  List<String> _newExtensions = [];

  @override
  void initState() {
    super.initState();
    _controllers = HotelFormControllers(widget.hotel);
    _selectedCityId = widget.hotel?.cityId ?? (widget.cities.isNotEmpty ? widget.cities.first.id : null);
    _initAmenities();
  }

  void _initAmenities() {
    final h = widget.hotel;
    _amenities = {
      "wifi": h?.amenities?['wifi'] ?? true,
      "swimming_pool": h?.amenities?['swimming_pool'] ?? true,
      "parking": h?.amenities?['parking'] ?? true,
      "restaurant": h?.amenities?['restaurant'] ?? true,
      "gym": h?.amenities?['gym'] ?? false,
    };
  }

  @override
  void dispose() {
    _controllers.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.hotel != null;

    return AlertDialog(
      title: Text(isEdit ? 'تعديل فندق' : 'إضافة فندق جديد'),
      content: SizedBox(
        width: 700.w,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FormSection(
                  title: "البيانات الأساسية والصور",
                  child: Column(
                    children: [
                      MultiImagePickerWidget(
                        label: "صور الفندق",
                        existingUrls: widget.hotel?.mainImages ?? [],
                        onImagesPicked: (bytes, exts) => setState(() {
                          _newImages = bytes;
                          _newExtensions = exts;
                        }),
                      ),
                      SizedBox(height: 20.h),
                      DropdownButtonFormField<String>(
                        value: _selectedCityId,
                        decoration: const InputDecoration(labelText: 'المدينة *', border: OutlineInputBorder()),
                        items: widget.cities.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                        onChanged: (val) => setState(() => _selectedCityId = val),
                      ),
                    ],
                  ),
                ),
                FormSection(
                  title: "التفاصيل والوصف",
                  child: HotelDetailsFields(controllers: _controllers),
                ),

                FormSection(
                  title: "المميزات الإضافية (Amenities)",
                  child: AmenitiesGrid(
                    amenities: _amenities,
                    onChanged: (key, val) => setState(() => _amenities[key] = val),
                  ),
                ),FormSection(
                  title: "التقييمات والمراجعات",
                  child: HotelRatingFields(controllers: _controllers),
                ),

                FormSection(
                  title: "الموقع الجغرافي والروابط",
                  child: HotelLocationFields(controllers: _controllers),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        AppButton(
          label: isEdit ? 'تعديل' : 'إضافة',
          onPressed: _submitForm,
        ),
      ],
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate() && _selectedCityId != null) {
      // منطق الحفظ بتاعك هنا
    }
  }
}