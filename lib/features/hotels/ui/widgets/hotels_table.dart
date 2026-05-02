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
    final isMobile = MediaQuery.sizeOf(context).width < 700;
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

  // عرض ثابت للجدول — بيحل مشكلة Infinity width
  static const double _tableWidth = 56 + 200 + 140 + 110 + 80 + 32.0;

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        // ✅ mainAxisSize.max عشان يملأ الـ Expanded اللي فوقيه في الصفحة
        mainAxisSize: MainAxisSize.max,
        children: [
          // ── Header ثابت ────────────────────────────────────────────────
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: _tableWidth,
              child: Container(
                decoration: const BoxDecoration(
                  color: AppTheme.surface,
                  border: Border(
                      bottom: BorderSide(color: AppTheme.cardBorder)),
                ),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                child: Row(children: [
                  SizedBox(width: 56, child: _hdr('الصورة')),
                  SizedBox(width: 200, child: _hdr('اسم الفندق')),
                  SizedBox(width: 140, child: _hdr('المدينة')),
                  SizedBox(width: 110, child: _hdr('السعر يبدأ من')),
                  SizedBox(width: 80, child: _hdr('الإجراءات')),
                ]),
              ),
            ),
          ),

          // ── Rows — تسكرول عمودياً وأفقياً ─────────────────────────────
          // ✅ Expanded يمنع الـ Column من الـ overflow
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: _tableWidth,
                // ✅ ListView بدل Column — بيتعامل صح مع unbounded height
                child: ListView.separated(
                  shrinkWrap: false,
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _hdr(String t) => Text(
    t,
    style: const TextStyle(
      color: AppTheme.textMuted,
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
    ),
  );
}

// ─── Desktop Row ──────────────────────────────────────────────────────────────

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
      padding:
      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(children: [
        SizedBox(
          width: 56,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: NetworkImagePreview(
              url: hotel.mainImages.isNotEmpty
                  ? hotel.mainImages.first
                  : null,
              width: 44,
              height: 44,
            ),
          ),
        ),
        SizedBox(
          width: 200,
          child: Text(
            hotel.name,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        SizedBox(
          width: 140,
          child: Row(children: [
            const Icon(Icons.location_on_outlined,
                size: 13, color: AppTheme.textMuted),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                cityName,
                style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ]),
        ),
        SizedBox(
          width: 110,
          child: Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.10),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              price,
              style: TextStyle(
                color: AppTheme.primary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        SizedBox(
          width: 80,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ActionBtn(
                  icon: Icons.edit_outlined,
                  color: AppTheme.primary,
                  onTap: onEdit),
              const SizedBox(width: 6),
              _ActionBtn(
                  icon: Icons.delete_outline_rounded,
                  color: AppTheme.error,
                  onTap: onDelete),
            ],
          ),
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
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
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
              url: hotel.mainImages.isNotEmpty
                  ? hotel.mainImages.first
                  : null,
              width: 80,
              height: 90,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hotel.name,
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 5.h),
                  Row(children: [
                    Icon(Icons.location_on_outlined,
                        size: 12.sp, color: AppTheme.textMuted),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: Text(
                        cityName,
                        style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12.sp),
                        overflow: TextOverflow.ellipsis,
                      ),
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
                      child: Text(
                        price,
                        style: TextStyle(
                          color: AppTheme.primary,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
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