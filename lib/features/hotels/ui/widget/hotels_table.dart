import 'package:flutter/material.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';
import 'package:admin_dashboard/core/widgets/app_widgets.dart'; // عشان الـ SectionContainer و الـ NetworkImagePreview
import 'package:admin_dashboard/features/cities/data/city.dart';
import 'package:admin_dashboard/features/hotels/data/hotel.dart';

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
    required this.onDelete
  });

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      padding: EdgeInsets.zero,
      child: ListView(
        shrinkWrap: true,
        children: [
          DataTable(
            columnSpacing: 20,
            columns: const [
              DataColumn(label: Text('الصورة')),
              DataColumn(label: Text('الاسم')),
              DataColumn(label: Text('المدينة')),
              DataColumn(label: Text('السعر يبدأ من')),
              DataColumn(label: Text('العمليات')),
            ],
            rows: hotels.map((h) => DataRow(cells: [
              DataCell(NetworkImagePreview(url: h.mainImages.isNotEmpty ? h.mainImages.first : null, width: 40, height: 40)),
              DataCell(Text(h.name)),
              DataCell(Text(cities.firstWhere(
                      (c) => c.id == h.cityId,
                  orElse: () => City(
                      id: '',
                      name: 'غير معروف',
                      hotelsCount: 0,
                      createdAt: DateTime.now(),
                      isDeleted: false
                  )
              ).name)),
              DataCell(Text('${h.priceStartsFrom}')),
              DataCell(Row(
                children: [
                  IconButton(icon: const Icon(Icons.edit, color: AppTheme.primary, size: 20), onPressed: () => onEdit(h)),
                  IconButton(icon: const Icon(Icons.delete, color: AppTheme.error, size: 20), onPressed: () => onDelete(h)),
                ],
              )),
            ])).toList(),
          ),
        ],
      ),
    );
  }
}