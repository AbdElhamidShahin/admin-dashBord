import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:admin_dashboard/core/services/injection_container.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';
import 'package:admin_dashboard/core/widgets/app_widgets.dart';
import 'package:admin_dashboard/core/widgets/image_picker_widget.dart';
import 'package:admin_dashboard/features/cities/data/models/city.dart';
import 'package:admin_dashboard/features/cities/logic/cubit/cities_cubit.dart';

class CitiesPage extends StatelessWidget {
  const CitiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CitiesCubit>()..loadCities(),
      child: const _CitiesView(),
    );
  }
}

class _CitiesView extends StatelessWidget {
  const _CitiesView();

  void _showForm(BuildContext context, {City? city}) {
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<CitiesCubit>(),
        child: _CityFormDialog(city: city),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CitiesCubit, CitiesState>(
      listener: (context, state) {
        if (state is CityActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.message),
            backgroundColor: AppTheme.accent,
          ));
        } else if (state is CityActionError) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.message),
            backgroundColor: AppTheme.error,
          ));
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
              PageHeader(
                title: 'المدن',
                subtitle: 'Manage all cities in the system',
                action: AppButton(
                  label: 'إضافة مدينة',
                  icon: Icons.add,
                  onPressed: () => _showForm(context),
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: BlocBuilder<CitiesCubit, CitiesState>(
                  builder: (context, state) {
                    if (state is CitiesLoading) {
                      return const Center(
                          child: CircularProgressIndicator(
                              color: AppTheme.primary));
                    }
                    if (state is CitiesError) {
                      return EmptyState(
                        message: state.message,
                        icon: Icons.error_outline,
                        actionLabel: 'إعادة المحاولة',
                        onAction: () =>
                            context.read<CitiesCubit>().loadCities(),
                      );
                    }

                    final cities = _getCities(state);
                    if (cities.isEmpty) {
                      return EmptyState(
                        message: 'No cities found. Add your first city!',
                        icon: Icons.location_city_rounded,
                        actionLabel: 'إضافة مدينة',
                        onAction: () => _showForm(context),
                      );
                    }

                    return Stack(
                      children: [
                        _CitiesTable(
                          cities: cities,
                          onEdit: (c) => _showForm(context, city: c),
                          onDelete: (c) async {
                            final confirm = await showDeleteConfirmDialog(
                                context, c.name);
                            if (confirm == true && context.mounted) {
                              context.read<CitiesCubit>().deleteCity(c.id);
                            }
                          },
                        ),
                        if (state is CityActionLoading)
                          const LoadingOverlay(),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
  }

  List<City> _getCities(CitiesState state) {
    if (state is CitiesLoaded) return state.cities;
    if (state is CityActionLoading) return state.cities;
    if (state is CityActionSuccess) return state.cities;
    if (state is CityActionError) return state.cities;
    return [];
  }
}

class _CitiesTable extends StatelessWidget {
  final List<City> cities;
  final void Function(City) onEdit;
  final void Function(City) onDelete;

  const _CitiesTable({
    required this.cities,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '${cities.length} cities',
              style: TextStyle(
                  color: AppTheme.textSecondary, fontSize: 13),
            ),
          ),
          const Divider(height: 1, color: AppTheme.cardBorder),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 600),
              child: SingleChildScrollView(
                child: Table(
                    columnWidths: const {
                      0: FixedColumnWidth(56),
                      1: FlexColumnWidth(2),
                      2: FlexColumnWidth(3),
                      3: FlexColumnWidth(1.5),
                      4: FlexColumnWidth(1.5),
                      5: FixedColumnWidth(120),
                    },
                    children: [
                      _buildHeader(),
                      ...cities.map((city) => _buildRow(context, city)),
                    ],
                ),
              ),
            ),
          ),
        ]),
      );
  }

  TableRow _buildHeader() {
    return TableRow(
      decoration: const BoxDecoration(color: AppTheme.surface),
      children: ['', 'Name', 'Image', 'Hotels', 'Created', 'Actions']
          .map((label) => Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 12),
                child: Text(label,
                    style: const TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5)),
              ))
          .toList(),
    );
  }

  TableRow _buildRow(BuildContext context, City city) {
    return TableRow(
      decoration: BoxDecoration(
        border: const Border(top: BorderSide(color: AppTheme.divider)),
        color: Colors.transparent,
      ),
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: SizedBox.shrink(),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text(city.name,
              style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w500)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: NetworkImagePreview(
            url: city.imageUrl,
            width: 48,
            height: 36,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text(city.hotelsCount.toString(),
              style: const TextStyle(color: AppTheme.textSecondary)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text(
            '${city.createdAt.day}/${city.createdAt.month}/${city.createdAt.year}',
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              IconButton(
                onPressed: () => onEdit(city),
                icon: const Icon(Icons.edit_outlined,
                    color: AppTheme.primary, size: 18),
                tooltip: 'Edit',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: () => onDelete(city),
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

class _CityFormDialog extends StatefulWidget {
  final City? city;
  const _CityFormDialog({this.city});

  @override
  State<_CityFormDialog> createState() => _CityFormDialogState();
}

class _CityFormDialogState extends State<_CityFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  Uint8List? _imageBytes;
  String? _imageExtension;

  bool get _isEdit => widget.city != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.city?.name ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final cubit = context.read<CitiesCubit>();
    if (_isEdit) {
      cubit.updateCity(
        id: widget.city!.id,
        name: _nameCtrl.text.trim(),
        imageBytes: _imageBytes,
        imageExtension: _imageExtension,
        existingImageUrl: widget.city!.imageUrl,
      );
    } else {
      cubit.createCity(
        name: _nameCtrl.text.trim(),
        imageBytes: _imageBytes,
        imageExtension: _imageExtension,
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
        width: 480,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    _isEdit ? 'Edit City' : 'إضافة مدينة',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: AppTheme.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text('City Name',
                  style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameCtrl,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(hintText: 'e.g. Cairo'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Name is required';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ImagePickerWidget(
                label: 'City Image',
                existingUrl: widget.city?.imageUrl,
                onImagePicked: (bytes, ext) {
                  _imageBytes = bytes;
                  _imageExtension = ext;
                },
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AppButton(
                    label: 'Cancel',
                    isOutlined: true,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  AppButton(
                    label: _isEdit ? 'Update City' : 'Create City',
                    icon: _isEdit ? Icons.save_outlined : Icons.add,
                    onPressed: _submit,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
