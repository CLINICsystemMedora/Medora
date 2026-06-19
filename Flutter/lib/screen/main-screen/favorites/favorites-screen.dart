import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../di.dart';
import 'favorite_cubit.dart';
import 'favorite_state.dart';

class _F {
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

class FavoriteScreen extends StatelessWidget {
  static const String routeName = "favorite_screen";
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider(
      create: (_) => getIt<FavoriteCubit>()..getFavorites(),
      child: Scaffold(
        backgroundColor: _F.surface,
        body: Column(
          children: [
            // ── Teal header ──────────────────────────────────────────────
            Container(
              color: _F.primary,
              padding: EdgeInsets.fromLTRB(
                  20, MediaQuery.of(context).padding.top + 12, 20, 20),
              child: Row(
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
                  Expanded(
                    child: Text(l10n.favourites,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3)),
                  ),
                  Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.favorite_rounded,
                        color: Colors.pinkAccent, size: 20),
                  ),
                ],
              ),
            ),

            // ── Body ────────────────────────────────────────────────────
            Expanded(
              child: BlocBuilder<FavoriteCubit, FavoriteState>(
                builder: (context, state) {
                  if (state is FavoriteLoading) {
                    return const Center(
                        child: CircularProgressIndicator(
                            color: _F.primary));
                  }

                  if (state is FavoriteError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline,
                              color: _F.textLight, size: 48),
                          const SizedBox(height: 12),
                          Text(state.message,
                              style: const TextStyle(
                                  color: _F.textMid)),
                        ],
                      ),
                    );
                  }

                  if (state is FavoriteSuccess) {
                    if (state.doctors.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 80, height: 80,
                              decoration: const BoxDecoration(
                                  color: Color(0xFFFFE4EE),
                                  shape: BoxShape.circle),
                              child: const Icon(
                                  Icons.favorite_border_rounded,
                                  color: Colors.pink, size: 36),
                            ),
                            const SizedBox(height: 16),
                            Text(l10n.noFavouritesYet,
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: _F.textDark)),
                            const SizedBox(height: 6),
                            Text(l10n.noFavouritesSubtitle,
                                style: const TextStyle(
                                    fontSize: 13.5,
                                    color: _F.textMid)),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding:
                      const EdgeInsets.fromLTRB(20, 16, 20, 32),
                      itemCount: state.doctors.length,
                      itemBuilder: (context, index) {
                        final doctor = state.doctors[index];
                        return _FavCard(
                          doctor: doctor,
                          onRemove: () => context
                              .read<FavoriteCubit>()
                              .toggleFavorite(doctor.id!, true),
                        );
                      },
                    );
                  }

                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavCard extends StatelessWidget {
  final dynamic doctor;
  final VoidCallback onRemove;
  const _FavCard({required this.doctor, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
              color: _F.shadow, blurRadius: 10, offset: Offset(0, 3))
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 70, height: 70,
              decoration: BoxDecoration(
                color: _F.primaryLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.person_rounded,
                  color: _F.primary, size: 36),
            ),
            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(doctor.name ?? "",
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700,
                          color: _F.textDark)),
                  const SizedBox(height: 3),
                  Text(doctor.categoryName ?? "",
                      style: const TextStyle(
                          fontSize: 13, color: _F.primary,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 14, color: Colors.amber),
                      const SizedBox(width: 3),
                      const Text("5.0",
                          style: TextStyle(
                              fontSize: 12.5, fontWeight: FontWeight.w700,
                              color: _F.textDark)),
                      const SizedBox(width: 6),
                      Text(l10n.favReviews,
                          style: const TextStyle(
                              fontSize: 12, color: _F.textLight)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded,
                          size: 13, color: _F.textLight),
                      const SizedBox(width: 3),
                      Text(l10n.favClinicLocation,
                          style: const TextStyle(
                              fontSize: 12, color: _F.textLight)),
                    ],
                  ),
                ],
              ),
            ),

            GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE4EE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.favorite_rounded,
                    color: Colors.pink, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}