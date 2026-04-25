import 'package:admin_dashboard/features/hotels/ui/widget/hotel_form_dialog.dart';
import 'package:admin_dashboard/features/hotels/ui/widget/hotels_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:admin_dashboard/core/services/injection_container.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';
import 'package:admin_dashboard/core/widgets/app_widgets.dart';
import 'package:admin_dashboard/features/cities/data/city.dart';
import 'package:admin_dashboard/features/cities/logic/cities_cubit.dart';
import 'package:admin_dashboard/features/cities/logic/cities_state.dart';
import 'package:admin_dashboard/features/hotels/data/hotel.dart';
import 'package:admin_dashboard/features/hotels/logic/hotels_cubit.dart';
import 'package:admin_dashboard/features/hotels/logic/hotels_state.dart';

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
        child: HotelFormDialog(hotel: hotel, cities: cities),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HotelsCubit, HotelsState>(
      listener: (context, state) {
        if (state is HotelActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppTheme.accent,
            ),
          );
        } else if (state is HotelActionError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppTheme.error,
            ),
          );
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
                    title: 'الفنادق',
                    subtitle: 'إدارة الفنادق والخدمات',
                    action: AppButton(
                      label: 'إضافة فندق',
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
                          color: AppTheme.primary,
                        ),
                      );
                    }
                    final hotels = _getHotels(state);
                    if (hotels.isEmpty) {
                      return EmptyState(
                        message: 'لا يوجد فنادق مضافة حالياً.',
                        icon: Icons.hotel_rounded,
                        actionLabel: 'إضافة فندق',
                        onAction: () => _showForm(
                          context,
                          _getCities(context.read<CitiesCubit>().state),
                        ),
                      );
                    }
                    return Stack(
                      children: [
                        BlocBuilder<CitiesCubit, CitiesState>(
                          builder: (context, citiesState) {
                            final cities = _getCities(citiesState);
                            return HotelsTable(
                              hotels: hotels,
                              cities: cities,
                              onEdit: (h) =>
                                  _showForm(context, cities, hotel: h),
                              onDelete: (h) async {
                                final confirm = await showDeleteConfirmDialog(
                                  context,
                                  h.name,
                                );
                                if (confirm == true && context.mounted) {
                                  context.read<HotelsCubit>().deleteHotel(h.id);
                                }
                              },
                            );
                          },
                        ),
                        if (state is HotelActionLoading) const LoadingOverlay(),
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
