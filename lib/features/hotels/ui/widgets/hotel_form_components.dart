import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';
import 'package:admin_dashboard/core/utils/hotel_form_controllers.dart';

class FormSection extends StatelessWidget {
  final String title;
  final Widget child;

  const FormSection({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14.sp,
              color: AppTheme.primary,
            ),
          ),
          const Divider(),
          SizedBox(height: 12.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: child,
          ),
        ],
      ),
    );
  }
}

class HotelDetailsFields extends StatelessWidget {
  final HotelFormControllers controllers;
  const HotelDetailsFields({super.key, required this.controllers});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: controllers.name,
          decoration: const InputDecoration(labelText: 'اسم الفندق *'),
        ),
        SizedBox(height: 12.h),
        // إضافة حقل الفئة (Category)
        TextFormField(
          controller: controllers.category,
          decoration: const InputDecoration(labelText: 'الفئة (مثلاً: Popular, Luxury)'),
        ),
        SizedBox(height: 12.h),
        TextFormField(
          controller: controllers.desc,
          decoration: const InputDecoration(labelText: 'الوصف'),
          maxLines: 3,
        ),
        SizedBox(height: 12.h),
        TextFormField(
          controller: controllers.price,
          decoration: const InputDecoration(labelText: 'السعر يبدأ من (\$)'),
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }
}
class AmenitiesGrid extends StatelessWidget {
  final Map<String, bool> amenities;
  final Function(String, bool) onChanged;

  const AmenitiesGrid({
    super.key,
    required this.amenities,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 20.w,
      runSpacing: 10.h,
      children: amenities.entries.map((entry) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(
              value: entry.value,
              onChanged: (v) => onChanged(entry.key, v ?? false),
              activeColor: AppTheme.primary,
            ),
            Text(
              _getAmenityLabel(entry.key),
              style: TextStyle(fontSize: 12.sp),
            ),
          ],
        );
      }).toList(),
    );
  }

  String _getAmenityLabel(String key) {
    switch (key) {
      case 'wifi':
        return 'واي فاي';
      case 'swimming_pool':
        return 'مسبح';
      case 'parking':
        return 'مواقف';
      case 'restaurant':
        return 'مطعم';
      case 'gym':
        return 'جيم';
      default:
        return key;
    }
  }
}
class HotelPolicyFields extends StatelessWidget {
  final HotelFormControllers controllers;
  const HotelPolicyFields({super.key, required this.controllers});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controllers.cancelPolicy,
      decoration: const InputDecoration(
        labelText: 'سياسة الإلغاء',
        hintText: 'اكتب شروط الإلغاء هنا...',
      ),
      maxLines: 2,
    );
  }
}
class HotelRatingFields extends StatelessWidget {
  final HotelFormControllers controllers;
  const HotelRatingFields({super.key, required this.controllers});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: controllers.rating,
            decoration: const InputDecoration(labelText: 'التقييم (مثلاً 4.8)'),
            keyboardType: TextInputType.number,
          ),
        ),
        SizedBox(width: 15.w),
        Expanded(
          child: TextFormField(
            controller: controllers.reviewCount,
            decoration: const InputDecoration(labelText: 'عدد المراجعات'),
            keyboardType: TextInputType.number,
          ),
        ),
      ],
    );
  }
}

class HotelLocationFields extends StatelessWidget {
  final HotelFormControllers controllers;
  const HotelLocationFields({super.key, required this.controllers});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: controllers.locationUrl,
          decoration: const InputDecoration(
            labelText: 'رابط الموقع (Google Maps URL)',
            prefixIcon: Icon(Icons.link),
          ),
        ),
        SizedBox(height: 12.h),
        // إضافة حقول الإحداثيات في صف واحد
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: controllers.lat,
                decoration: const InputDecoration(labelText: 'خط العرض (Lat)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: TextFormField(
                controller: controllers.lng,
                decoration: const InputDecoration(labelText: 'خط الطول (Lng)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        TextFormField(
          controller: controllers.address,
          decoration: const InputDecoration(labelText: 'العنوان بالتفصيل'),
        ),
      ],
    );
  }
}