import 'package:flutter/material.dart';
import 'package:admin_dashboard/features/hotels/data/hotel.dart';

class HotelFormControllers {
  final name = TextEditingController();
  final desc = TextEditingController();
  final address = TextEditingController();
  final price = TextEditingController();
  final lat = TextEditingController();
  final lng = TextEditingController();
  final cancelPolicy = TextEditingController();
  final views = TextEditingController();
  final rating = TextEditingController();
  final reviewCount = TextEditingController();
  final locationUrl = TextEditingController();
  HotelFormControllers(Hotel? h) {
    name.text = h?.name ?? '';
    desc.text = h?.description ?? '';
    address.text = h?.address ?? '';
    price.text = h?.priceStartsFrom?.toString() ?? '';
    lat.text = h?.lat?.toString() ?? '';
    lng.text = h?.lng?.toString() ?? '';
    cancelPolicy.text = h?.cancellationPolicy ?? "إلغاء مجاني قبل 48 ساعة";
    views.text = h?.views?.join(', ') ?? "";rating.text = h?.rating?.toString() ?? '5.0';
    reviewCount.text = h?.reviewCount?.toString() ?? '0';
    locationUrl.text = h?.locationUrl ?? '';
  }

  void dispose() {
    name.dispose();
    desc.dispose();
    address.dispose();
    price.dispose();
    lat.dispose();
    lng.dispose();
    cancelPolicy.dispose();
    views.dispose();
    rating.dispose();
    reviewCount.dispose();
    locationUrl.dispose();
  }
}