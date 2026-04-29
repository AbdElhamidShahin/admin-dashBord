import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';
import 'package:admin_dashboard/core/widgets/app_widgets.dart';
import 'package:admin_dashboard/features/cities/data/models/city.dart';
import 'package:admin_dashboard/features/hotels/data/models/hotel.dart';

class HotelsTable extends StatelessWidget {
  final List<Hotel> hotels;
  final List<City> cities;
  final void Function(Hotel) onEdit;
  final void Function(Hotel) onDelete;

  const HotelsTable({
    super.key,
    required this.hotels,
    required this.cities,
    required this.onEdit,
    required this.onDelete,
  });

  String _cityName(String cityId) {
    if (cityId.isEmpty) return 'غير معروف';
    try {
      return cities.firstWhere((c) => c.id == cityId).name;
    } catch (_) {
      return 'غير معروف';
    }
  }

  String _price(double? p) {
    if (p == null || p == 0) return '—';
    return '\$${p.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;
    return isMobile
        ? _MobileList(
            hotels: hotels,
            cityName: _cityName,
            price: _price,
            onEdit: onEdit,
            onDelete: onDelete,
          )
        : _DesktopTable(
            hotels: hotels,
            cityName: _cityName,
            price: _price,
            onEdit: onEdit,
            onDelete: onDelete,
          );
  }
}

// ─── Desktop Table ────────────────────────────────────────────────────────────
class _DesktopTable extends StatelessWidget {
  final List<Hotel> hotels;
  final String Function(String) cityName;
  final String Function(double?) price;
  final void Function(Hotel) onEdit;
  final void Function(Hotel) onDelete;

  const _DesktopTable({
    required this.hotels,
    required this.cityName,
    required this.price,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            decoration: const BoxDecoration(
              color: AppTheme.surface,
              border: Border(bottom: BorderSide(color: AppTheme.cardBorder)),
            ),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(children: [
              SizedBox(width: 56.w, child: _hdr('الصورة')),
              Expanded(flex: 3, child: _hdr('اسم الفندق')),
              Expanded(flex: 2, child: _hdr('المدينة')),
              SizedBox(width: 110.w, child: _hdr('السعر يبدأ من')),
              SizedBox(width: 80.w, child: _hdr('الإجراءات')),
            ]),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: hotels.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: AppTheme.divider),
              itemBuilder: (_, i) => _DesktopRow(
                hotel: hotels[i],
                cityName: cityName(hotels[i].cityId),
                price: price(hotels[i].priceStartsFrom),
                onEdit: () => onEdit(hotels[i]),
                onDelete: () => onDelete(hotels[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _hdr(String t) => Text(t,
      style: const TextStyle(
        color: AppTheme.textMuted,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ));
}

class _DesktopRow extends StatelessWidget {
  final Hotel hotel;
  final String cityName;
  final String price;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _DesktopRow({
    required this.hotel,
    required this.cityName,
    required this.price,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      child: Row(children: [
        SizedBox(
          width: 56.w,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: NetworkImagePreview(
              url: hotel.mainImages.isNotEmpty ? hotel.mainImages.first : null,
              width: 44.w,
              height: 44.w,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(hotel.name,
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis),
        ),
        Expanded(
          flex: 2,
          child: Row(children: [
            Icon(Icons.location_on_outlined,
                size: 13.sp, color: AppTheme.textMuted),
            SizedBox(width: 4.w),
            Expanded(
              child: Text(cityName,
                  style: TextStyle(
                      color: AppTheme.textSecondary, fontSize: 13.sp),
                  overflow: TextOverflow.ellipsis),
            ),
          ]),
        ),
        SizedBox(
          width: 110.w,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.10),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(price,
                style: TextStyle(
                  color: AppTheme.primary,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center),
          ),
        ),
        SizedBox(
          width: 80.w,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _ActionBtn(
                icon: Icons.edit_outlined,
                color: AppTheme.primary,
                onTap: onEdit),
            SizedBox(width: 6.w),
            _ActionBtn(
                icon: Icons.delete_outline_rounded,
                color: AppTheme.error,
                onTap: onDelete),
          ]),
        ),
      ]),
    );
  }
}

// ─── Mobile Cards ─────────────────────────────────────────────────────────────
class _MobileList extends StatelessWidget {
  final List<Hotel> hotels;
  final String Function(String) cityName;
  final String Function(double?) price;
  final void Function(Hotel) onEdit;
  final void Function(Hotel) onDelete;

  const _MobileList({
    required this.hotels,
    required this.cityName,
    required this.price,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      itemCount: hotels.length,
      separatorBuilder: (_, __) => SizedBox(height: 10.h),
      itemBuilder: (_, i) => _MobileCard(
        hotel: hotels[i],
        cityName: cityName(hotels[i].cityId),
        price: price(hotels[i].priceStartsFrom),
        onEdit: () => onEdit(hotels[i]),
        onDelete: () => onDelete(hotels[i]),
      ),
    );
  }
}

class _MobileCard extends StatelessWidget {
  final Hotel hotel;
  final String cityName;
  final String price;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _MobileCard({
    required this.hotel,
    required this.cityName,
    required this.price,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              bottomLeft: Radius.circular(12),
            ),
            child: NetworkImagePreview(
              url: hotel.mainImages.isNotEmpty ? hotel.mainImages.first : null,
              width: 80.w,
              height: 88.h,
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(12.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(hotel.name,
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  SizedBox(height: 5.h),
                  Row(children: [
                    Icon(Icons.location_on_outlined,
                        size: 12.sp, color: AppTheme.textMuted),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: Text(cityName,
                          style: TextStyle(
                              color: AppTheme.textSecondary, fontSize: 12.sp),
                          overflow: TextOverflow.ellipsis),
                    ),
                  ]),
                  SizedBox(height: 8.h),
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(price,
                          style: TextStyle(
                            color: AppTheme.primary,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                          )),
                    ),
                    const Spacer(),
                    _ActionBtn(
                        icon: Icons.edit_outlined,
                        color: AppTheme.primary,
                        onTap: onEdit),
                    SizedBox(width: 6.w),
                    _ActionBtn(
                        icon: Icons.delete_outline_rounded,
                        color: AppTheme.error,
                        onTap: onDelete),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Shared ───────────────────────────────────────────────────────────────────
class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: Icon(icon, color: color, size: 14),
      ),
    );
  }
}
