import 'package:appointment2/constant/images/app-images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../../constant/widget/card-doctor.dart';
import '../../../di.dart';
import '../favorites/favorite_cubit.dart';
import '../favorites/favorite_state.dart';
import 'doctorViewModel.dart';
import 'doctor_details_screen/doctor_details_screen.dart';
import 'doctorstate.dart';

class _A {
  static const primary      = Color(0xFF0A6E6E);
  static const primaryLight = Color(0xFFE6F4F4);
  static const accent       = Color(0xFF00C2B2);
  static const surface      = Color(0xFFF7FAFA);
  static const textDark     = Color(0xFF0D1F22);
  static const textMid      = Color(0xFF4A6572);
  static const textLight    = Color(0xFF8FA9B2);
  static const divider      = Color(0xFFE3ECEE);
  static const shadow       = Color(0x14006060);
}

class AllDoctorsScreen extends StatefulWidget {
  static String routeName = "search";
  final String? initialCategory;

  const AllDoctorsScreen({super.key, this.initialCategory});

  @override
  State<AllDoctorsScreen> createState() => _AllDoctorsScreenState();
}

class _AllDoctorsScreenState extends State<AllDoctorsScreen> {
  String selectedFilter = "All";
  String searchQuery    = "";
  final TextEditingController _searchController = TextEditingController();
  bool _searchFocused = false;

  final filters = [
    "All", "General", "Cardiology", "Dentistry", "Pulmono",
    "Neurology", "Gastro", "Laborato", "Vaccinat",
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialCategory != null) {
      selectedFilter = widget.initialCategory!;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final cubit = getIt<DoctorCubit>();
            if (widget.initialCategory != null &&
                widget.initialCategory != "All") {
              cubit.getDoctorsByCategory(widget.initialCategory!);
            } else {
              cubit.getAllDoctors();
            }
            return cubit;
          },
        ),
        BlocProvider(
          create: (_) => getIt<FavoriteCubit>()..getFavorites(),
        ),
      ],
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: _A.surface,
          body: Column(
            children: [
              _buildHeader(context),
              _buildFilterChips(context),
              const SizedBox(height: 8),
              _buildResultCount(context),
              Expanded(child: _buildDoctorList(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      color: _A.primary,
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 12, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: Colors.white, size: 18),
                ),
              ),
              const SizedBox(width: 14),
              Text(
                l10n.findADoctor,
                style: const TextStyle(
                  color: Colors.white, fontSize: 20,
                  fontWeight: FontWeight.w800, letterSpacing: -0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Focus(
            onFocusChange: (f) => setState(() => _searchFocused = f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: _searchFocused
                    ? [BoxShadow(
                    color: Colors.white.withOpacity(0.3),
                    blurRadius: 12, offset: const Offset(0, 4))]
                    : [],
              ),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(fontSize: 14.5, color: _A.textDark),
                decoration: InputDecoration(
                  hintText: l10n.searchDoctorSpecialty,
                  hintStyle: const TextStyle(
                      color: _A.textLight, fontSize: 14),
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: _A.textLight, size: 20),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.close_rounded,
                        color: _A.textLight, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => searchQuery = "");
                    },
                  )
                      : null,
                  filled: true,
                  fillColor: Colors.transparent,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                ),
                onChanged: (v) => setState(() => searchQuery = v),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: filters.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final f        = filters[i];
            final selected = selectedFilter == f;
            return GestureDetector(
              onTap: () {
                setState(() => selectedFilter = f);
                if (f == "All") {
                  context.read<DoctorCubit>().getAllDoctors();
                } else {
                  context.read<DoctorCubit>().getDoctorsByCategory(f);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? _A.primary : _A.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected ? _A.primary : _A.divider,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  f,
                  style: TextStyle(
                    color: selected ? Colors.white : _A.textMid,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildResultCount(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<DoctorCubit, DoctorState>(
      builder: (_, state) {
        int count = 0;
        if (state is DoctorSuccess) {
          count = state.doctors
              .where((d) => (d.name?.toLowerCase() ?? "")
              .contains(searchQuery.toLowerCase()))
              .length;
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                state is DoctorSuccess
                    ? l10n.doctorsFound(count)
                    : "",
                style: const TextStyle(
                  fontSize: 13.5, fontWeight: FontWeight.w600,
                  color: _A.textMid,
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.swap_vert_rounded,
                      size: 16, color: _A.textLight),
                  const SizedBox(width: 4),
                  Text(
                    l10n.sortDefault,
                    style: const TextStyle(
                        fontSize: 12.5, color: _A.textLight),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDoctorList(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<DoctorCubit, DoctorState>(
      builder: (context, state) {
        if (state is DoctorLoading) {
          return const Center(
              child: CircularProgressIndicator(color: _A.primary));
        }
        if (state is DoctorError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline,
                    color: _A.textLight, size: 48),
                const SizedBox(height: 12),
                Text(state.message,
                    style: const TextStyle(color: _A.textMid)),
              ],
            ),
          );
        }
        if (state is DoctorSuccess) {
          final filtered = state.doctors
              .where((d) => (d.name?.toLowerCase() ?? "")
              .contains(searchQuery.toLowerCase()))
              .toList();

          if (filtered.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72, height: 72,
                    decoration: const BoxDecoration(
                      color: _A.primaryLight, shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.search_off_rounded,
                        color: _A.primary, size: 34),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.noDoctorsFound,
                    style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700,
                      color: _A.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.tryDifferentSearch,
                    style: const TextStyle(
                        fontSize: 13.5, color: _A.textMid),
                  ),
                ],
              ),
            );
          }

          return BlocBuilder<FavoriteCubit, FavoriteState>(
            builder: (context, favState) {
              List<String> favIds = [];
              if (favState is FavoriteSuccess) {
                favIds = favState.doctors
                    .map((e) => e.id ?? "")
                    .toList();
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final doctor = filtered[index];
                  final isFav  = favIds.contains(doctor.id);
                  return GestureDetector(
                    onTap: () => Navigator.pushNamed(
                      context,
                      DoctorDetailsScreen.routeName,
                      arguments: doctor.id,
                    ),
                    child: _DoctorListCard(
                      doctor:   doctor,
                      isFav:    isFav,
                      onFavTap: () => context
                          .read<FavoriteCubit>()
                          .toggleFavorite(doctor.id!, isFav),
                    ),
                  );
                },
              );
            },
          );
        }
        return const SizedBox();
      },
    );
  }
}

class _DoctorListCard extends StatelessWidget {
  final dynamic doctor;
  final bool isFav;
  final VoidCallback onFavTap;

  const _DoctorListCard({
    required this.doctor,
    required this.isFav,
    required this.onFavTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: _A.shadow, blurRadius: 10, offset: Offset(0, 3))
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                color: _A.primaryLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.person_rounded,
                  color: _A.primary, size: 34),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctor.name ?? "",
                    style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700,
                      color: _A.textDark,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    doctor.categoryName ?? "",
                    style: const TextStyle(fontSize: 13, color: _A.primary),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 14, color: Colors.amber),
                      const SizedBox(width: 3),
                      const Text("4.8",
                          style: TextStyle(
                            fontSize: 12.5, fontWeight: FontWeight.w700,
                            color: _A.textDark,
                          )),
                      const SizedBox(width: 4),
                      Text(l10n.reviewsCount,
                          style: const TextStyle(
                              fontSize: 12, color: _A.textLight)),
                    ],
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: onFavTap,
              child: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: isFav ? const Color(0xFFFFE4EE) : _A.surface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFav ? Colors.pink : _A.textLight,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}