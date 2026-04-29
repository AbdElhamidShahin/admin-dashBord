import 'package:flutter/material.dart';
import 'package:admin_dashboard/features/hotels/data/models/hotel.dart';

class HotelFormControllers {
  final name = TextEditingController();
  final desc = TextEditingController();
  final address = TextEditingController();
  final price = TextEditingController();
  final lat = TextEditingController();
  final lng = TextEditingController();
  final category = TextEditingController(); // جديد: لمطابقة قاعدة البيانات
  final cancelPolicy = TextEditingController();
  final views = TextEditingController();
  final rating = TextEditingController();
  final reviewCount = TextEditingController();
  final locationUrl = TextEditingController();

  HotelFormControllers(Hotel? h) {
    name.text         = h?.name ?? '';
    desc.text         = h?.description ?? '';
    address.text      = h?.address ?? '';
    price.text        = h?.priceStartsFrom?.toString() ?? '';

    // الحقول دي كانت موجودة بس مش مربوطة بالـ Model في الـ Constructor
    lat.text          = h?.lat?.toString() ?? '';
    lng.text          = h?.lng?.toString() ?? '';
    category.text     = h?.category ?? 'Popular'; // القيمة الافتراضية للجدول
    cancelPolicy.text = h?.cancellationPolicy ?? '';

    // بالنسبة للـ views بما إنها List<String> في الـ Model
    // هنحولها لنص مفصول بفواصل عشان نقدر نعدلها في TextFormField
    views.text        = h?.views != null ? h!.views.join(', ') : '';

    rating.text       = h?.rating?.toString() ?? '5.0';
    reviewCount.text  = h?.reviewsCount?.toString() ?? '0';
    locationUrl.text  = h?.location ?? '';
  }

  void dispose() {
    name.dispose();
    desc.dispose();
    address.dispose();
    price.dispose();
    lat.dispose();
    lng.dispose();
    category.dispose(); // لا تنسى الـ dispose
    cancelPolicy.dispose();
    views.dispose();
    rating.dispose();
    reviewCount.dispose();
    locationUrl.dispose();
  }
}