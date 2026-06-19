import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../constant/end_points.dart';
import '../../../../di.dart';
import '../../favorites/favorite_cubit.dart';
import '../../favorites/favorite_state.dart';
import 'bookappointmentscreen/bookappointmentscreen.dart';
import 'doctor_details_cubit.dart';
import 'doctor_details_state.dart';

class _D {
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

class DoctorDetailsScreen extends StatelessWidget {
  static String routeName = "dr.detals";
  final String doctorId;

  const DoctorDetailsScreen({super.key, required this.doctorId});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
          getIt<DoctorDetailsCubit>()..getDoctorDetails(doctorId),
        ),
        BlocProvider(
          create: (_) => getIt<FavoriteCubit>()..getFavorites(),
        ),
      ],
      child: Scaffold(
        backgroundColor: _D.surface,
        body: BlocConsumer<DoctorDetailsCubit, DoctorDetailsState>(
          listener: (context, state) {
            if (state is RatingSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Row(
                    children: [
                      Icon(Icons.check_circle_rounded,
                          color: Colors.white, size: 20),
                      SizedBox(width: 10),
                      Text(
                        "Rating submitted successfully!",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  backgroundColor: _D.primary,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  margin: const EdgeInsets.all(16),
                ),
              );
            } else if (state is RatingError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.redAccent,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  margin: const EdgeInsets.all(16),
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is DoctorDetailsLoading) {
              return const Center(
                  child: CircularProgressIndicator(color: _D.primary));
            }
            if (state is DoctorDetailsError) {
              return Center(
                child: Text(state.message,
                    style: const TextStyle(color: _D.textMid)),
              );
            }
            if (state is DoctorDetailsSuccess) {
              return _DetailsBody(doctor: state.doctor, doctorId: doctorId);
            }
            return const Center(
                child: CircularProgressIndicator(color: _D.primary));
          },
        ),
      ),
    );
  }
}

// ── Rating Dialog ─────────────────────────────────────────────────────────────

void _showRatingDialog(
    BuildContext context, String doctorId, String doctorName) {
  showDialog(
    context: context,
    builder: (dialogContext) => _RatingDialog(
      doctorId: doctorId,
      doctorName: doctorName,
      cubit: context.read<DoctorDetailsCubit>(),
    ),
  );
}

class _RatingDialog extends StatefulWidget {
  final String doctorId;
  final String doctorName;
  final DoctorDetailsCubit cubit;

  const _RatingDialog({
    required this.doctorId,
    required this.doctorName,
    required this.cubit,
  });

  @override
  State<_RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<_RatingDialog> {
  int _selectedRating = 0;
  bool _isSubmitting  = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon header
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: _D.primaryLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.star_rounded,
                  color: _D.primary, size: 34),
            ),
            const SizedBox(height: 16),

            // Title
            const Text(
              "Rate Doctor",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: _D.textDark,
              ),
            ),
            const SizedBox(height: 6),

            // Subtitle
            Text(
              widget.doctorName,
              style: const TextStyle(
                fontSize: 13.5,
                color: _D.textMid,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // ── Stars row — FittedBox fixes the RenderFlex overflow ──────
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final starValue = index + 1;
                  return GestureDetector(
                    onTap: () =>
                        setState(() => _selectedRating = starValue),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        _selectedRating >= starValue
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        color: _selectedRating >= starValue
                            ? Colors.amber
                            : _D.textLight,
                        size: _selectedRating >= starValue ? 40 : 34,
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 10),

            // Rating label
            Text(
              _ratingLabel(_selectedRating),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _selectedRating > 0 ? _D.primary : _D.textLight,
              ),
            ),
            const SizedBox(height: 24),

            // Buttons
            Row(
              children: [
                // Cancel
                Expanded(
                  child: TextButton(
                    onPressed:
                    _isSubmitting ? null : () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: _D.divider),
                      ),
                    ),
                    child: const Text(
                      "Cancel",
                      style: TextStyle(
                          color: _D.textMid, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Submit
                Expanded(
                  child: ElevatedButton(
                    onPressed: (_selectedRating == 0 || _isSubmitting)
                        ? null
                        : () async {
                      setState(() => _isSubmitting = true);
                      await widget.cubit.rateDoctor(
                          widget.doctorId, _selectedRating);
                      if (mounted) Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _D.primary,
                      disabledBackgroundColor: _D.primaryLight,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                        : const Text(
                      "Submit",
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 15),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _ratingLabel(int rating) {
    switch (rating) {
      case 1:  return "Poor";
      case 2:  return "Fair";
      case 3:  return "Good";
      case 4:  return "Very Good";
      case 5:  return "Excellent!";
      default: return "Tap a star to rate";
    }
  }
}

// ── _DetailsBody ──────────────────────────────────────────────────────────────

class _DetailsBody extends StatelessWidget {
  final dynamic doctor;
  final String  doctorId;

  const _DetailsBody({required this.doctor, required this.doctorId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              // ── SliverAppBar ──────────────────────────────────────────────
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                backgroundColor: _D.primary,
                leading: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white, size: 18),
                  ),
                ),
                actions: [
                  // ── Rate button ───────────────────────────────────────────
                  GestureDetector(
                    onTap: () => _showRatingDialog(
                        context, doctorId, doctor.doctorName ?? ''),
                    child: Container(
                      margin: const EdgeInsets.only(
                          right: 8, top: 8, bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star_rounded,
                              color: Colors.amber, size: 16),
                          SizedBox(width: 4),
                          Text(
                            "Rate",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── Favorite button ───────────────────────────────────────
                  BlocBuilder<FavoriteCubit, FavoriteState>(
                    builder: (context, favState) {
                      bool isFav = false;
                      if (favState is FavoriteSuccess) {
                        isFav =
                            favState.doctors.any((e) => e.id == doctorId);
                      }
                      return GestureDetector(
                        onTap: () => context
                            .read<FavoriteCubit>()
                            .toggleFavorite(doctorId, isFav),
                        child: Container(
                          margin: const EdgeInsets.all(8),
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color:
                            isFav ? Colors.pinkAccent : Colors.white,
                            size: 20,
                          ),
                        ),
                      );
                    },
                  ),
                ],
                title: Text(
                  l10n.doctorDetails,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 17),
                ),
                centerTitle: true,
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.parallax,
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [_D.primary, Color(0xFF065555)],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            width: 120,
                            height: 130,
                            decoration: BoxDecoration(
                              color: _D.primaryLight,
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(24)),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 16,
                                  offset: const Offset(0, -4),
                                )
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(24)),
                              child: Image.network(
                                "${EndPoints.baseUrl}/${doctor.photoUrl ?? ""}",
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                    Icons.person_rounded,
                                    size: 60,
                                    color: _D.primary),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Content ───────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Column(children: [
                          Text(
                            doctor.doctorName ?? "",
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: _D.textDark,
                                letterSpacing: -0.3),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 5),
                            decoration: BoxDecoration(
                              color: _D.primaryLight,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              doctor.doctorCategoryName ?? "",
                              style: const TextStyle(
                                  color: _D.primary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13),
                            ),
                          ),
                        ]),
                      ),

                      const SizedBox(height: 24),

                      // Stats row
                      Container(
                        padding:
                        const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                                color: _D.shadow,
                                blurRadius: 12,
                                offset: Offset(0, 4))
                          ],
                        ),
                        child: Row(children: [
                          _StatCell(
                            icon: Icons.people_alt_rounded,
                            value: "${doctor.patientsCount ?? 0}+",
                            label: l10n.statPatients,
                            color: _D.primary,
                          ),
                          _divider(),
                          _StatCell(
                            icon: Icons.workspace_premium_rounded,
                            value:
                            "${doctor.yearsOfExperience ?? 0}yr",
                            label: l10n.statExperience,
                            color: const Color(0xFF5C6BC0),
                          ),
                          _divider(),
                          _StatCell(
                            icon: Icons.star_rounded,
                            value: "${(doctor.rating ?? 0).toStringAsFixed(1)}",
                            label: l10n.statRating,
                            color: Colors.amber,
                          ),
                          _divider(),
                          _StatCell(
                            icon: Icons.rate_review_rounded,
                            value: "${doctor.reviewsCount ?? 0}",
                            label: l10n.statReviews,
                            color: Colors.pink,
                          ),
                        ]),
                      ),

                      const SizedBox(height: 24),

                      // Consultation fee
                      if (doctor.fees != null) ...[
                        _sectionTitle(l10n.consultationFee),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [
                              BoxShadow(
                                  color: _D.shadow,
                                  blurRadius: 8,
                                  offset: Offset(0, 3))
                            ],
                          ),
                          child: Row(children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                  color: _D.primaryLight,
                                  borderRadius:
                                  BorderRadius.circular(12)),
                              child: const Icon(
                                  Icons.payments_rounded,
                                  color: _D.primary,
                                  size: 20),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              "EGP 200",
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: _D.primary),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                  color: _D.primaryLight,
                                  borderRadius:
                                  BorderRadius.circular(20)),
                              child: Text(l10n.perSession,
                                  style: const TextStyle(
                                      color: _D.primary,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600)),
                            ),
                          ]),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // About
                      _sectionTitle(l10n.aboutDoctor),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: const [
                            BoxShadow(
                                color: _D.shadow,
                                blurRadius: 8,
                                offset: Offset(0, 3))
                          ],
                        ),
                        child: Text(
                          doctor.aboutMe ?? l10n.noDescription,
                          style: const TextStyle(
                              color: _D.textMid,
                              fontSize: 14,
                              height: 1.65),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Working hours
                      _sectionTitle(l10n.workingHours),
                      const SizedBox(height: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: const [
                            BoxShadow(
                                color: _D.shadow,
                                blurRadius: 8,
                                offset: Offset(0, 3))
                          ],
                        ),
                        child: Column(
                          children: List.generate(
                            doctor.workingTimes?.length ?? 0,
                                (i) {
                              final e      = doctor.workingTimes![i];
                              final isLast = i ==
                                  (doctor.workingTimes!.length - 1);
                              return Column(children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 12),
                                  child: Row(children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                          color: _D.primaryLight,
                                          borderRadius:
                                          BorderRadius.circular(10)),
                                      child: const Icon(
                                          Icons.calendar_today_rounded,
                                          color: _D.primary,
                                          size: 16),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(e.day ?? "",
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: _D.textDark,
                                            fontSize: 14)),
                                    const Spacer(),
                                    Text("${e.from} – ${e.to}",
                                        style: const TextStyle(
                                            color: _D.textMid,
                                            fontSize: 13.5)),
                                  ]),
                                ),
                                if (!isLast)
                                  const Divider(
                                      height: 1,
                                      color: _D.divider,
                                      indent: 16,
                                      endIndent: 16),
                              ]);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // ── Book button ────────────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                  color: _D.shadow,
                  blurRadius: 12,
                  offset: const Offset(0, -4))
            ],
          ),
          child: SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pushNamed(
                context,
                BookAppointmentScreen.routeName,
                arguments: [
                  doctorId,
                  doctor.doctorName         ?? '',
                  doctor.doctorCategoryName ?? '',
                  doctor.fees ?? 0.0,
                ],
              ),
              icon: const Icon(Icons.payment_rounded,
                  color: Colors.white, size: 20),
              label: Text(
                doctor.fees != null
                    ? l10n.bookWithFee(doctor.fees!.toStringAsFixed(0))
                    : l10n.bookAppointment,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _D.primary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Row(children: [
      Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
              color: _D.accent,
              borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 8),
      Text(title,
          style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _D.textDark)),
    ]);
  }

  Widget _divider() =>
      Container(width: 1, height: 40, color: _D.divider);
}

class _StatCell extends StatelessWidget {
  final IconData icon;
  final String   value;
  final String   label;
  final Color    color;

  const _StatCell({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 6),
        Text(value,
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: _D.textDark)),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(
                fontSize: 11,
                color: _D.textLight,
                fontWeight: FontWeight.w500)),
      ]),
    );
  }
}