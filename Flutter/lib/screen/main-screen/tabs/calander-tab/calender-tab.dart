// calender_tab.dart (full file)
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../constant/sherd-perfrance/sherd-prefrance.dart';
import '../../../../data/my-booking/my-booking.dart';
import '../../appointment_qr_screen/appointment_qr_screen.dart';
import '../../prescription/prescription_list_screen.dart';
import 'mybooking_cubit.dart';
import 'mybooking_state.dart';

class _C {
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

bool _isBookingPast(dynamic booking) {
  try {
    final dateStr = (booking.date ?? '').toString().trim();
    final hourStr = (booking.hour ?? '00:00:00').toString().trim();
    if (dateStr.isEmpty) return false;
    final dateParts = dateStr.split('-');
    if (dateParts.length < 3) return false;
    final year   = int.parse(dateParts[0]);
    final month  = int.parse(dateParts[1]);
    final day    = int.parse(dateParts[2]);
    final timeParts = hourStr.split(':');
    final hour   = int.parse(timeParts[0]);
    final minute = timeParts.length > 1 ? int.parse(timeParts[1]) : 0;
    return DateTime(year, month, day, hour, minute).isBefore(DateTime.now());
  } catch (_) {
    return false;
  }
}

class CalenderTab extends StatelessWidget {
  const CalenderTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: _C.surface,
        body: NestedScrollView(
          headerSliverBuilder: (_, __) => [
            SliverAppBar(
              pinned: true,
              backgroundColor: _C.primary,
              automaticallyImplyLeading: false,
              expandedHeight: 120,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  color: _C.primary,
                  padding: const EdgeInsets.fromLTRB(24, 52, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.myBookings,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.trackAppointments,
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(52),
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  height: 42,
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12)),
                  child: TabBar(
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10)),
                    labelColor: _C.primary,
                    unselectedLabelColor: Colors.white,
                    labelStyle: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13),
                    unselectedLabelStyle: const TextStyle(
                        fontWeight: FontWeight.w500, fontSize: 13),
                    tabs: [
                      Tab(text: l10n.tabUpcoming),
                      Tab(text: l10n.tabCompleted),
                      Tab(text: l10n.tabCanceled),
                    ],
                  ),
                ),
              ),
            ),
          ],
          body: TabBarView(
            children: [
              BlocProvider(
                create: (_) => MyBookingCubit(MyBookingRepo()),
                child: const BookingList(status: "UpComming"),
              ),
              BlocProvider(
                create: (_) => MyBookingCubit(MyBookingRepo()),
                child: const BookingList(status: "Completed"),
              ),
              BlocProvider(
                create: (_) => MyBookingCubit(MyBookingRepo()),
                child: const BookingList(status: "Cancelled"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BookingList extends StatefulWidget {
  final String status;
  const BookingList({super.key, required this.status});

  @override
  State<BookingList> createState() => _BookingListState();
}

class _BookingListState extends State<BookingList>
    with AutomaticKeepAliveClientMixin {
  final SharedPreference _sharedPref = SharedPreference();
  final Set<String> _autoCancellingIds = {};

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final token = await _sharedPref.getToken();
    if (token == null || !mounted) return;
    context.read<MyBookingCubit>().fetchBookings(
      token:  token,
      status: widget.status,
    );
  }

  Future<void> _autoCancelPast(dynamic booking, MyBookingCubit cubit) async {
    final id = (booking.id ?? '').toString();
    if (id.isEmpty || _autoCancellingIds.contains(id)) return;
    _autoCancellingIds.add(id);
    final token = await _sharedPref.getToken();
    if (token != null && mounted) {
      await cubit.cancelBooking(
        token:     token,
        bookingId: booking.id,
        status:    widget.status,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<MyBookingCubit, MyBookingState>(
      builder: (context, state) {
        if (state is MyBookingInitial || state is MyBookingLoading) {
          return const Center(
              child: CircularProgressIndicator(color: _C.primary));
        }

        if (state is MyBookingLoaded) {
          final cubit = context.read<MyBookingCubit>();
          final List visibleBookings;

          if (widget.status == "UpComming") {
            visibleBookings = [];
            for (final b in state.bookings) {
              if (_isBookingPast(b)) {
                _autoCancelPast(b, cubit);
              } else {
                visibleBookings.add(b);
              }
            }
          } else {
            visibleBookings = state.bookings;
          }

          if (visibleBookings.isEmpty) {
            return _buildEmptyState(widget.status, l10n);
          }

          return RefreshIndicator(
            color: _C.primary,
            onRefresh: _load,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              itemCount: visibleBookings.length,
              itemBuilder: (context, index) {
                final booking = visibleBookings[index];
                return _BookingCard(
                  booking:    booking,
                  status:     widget.status,
                  sharedPref: _sharedPref,
                  cubit:      cubit,
                );
              },
            ),
          );
        }

        if (state is MyBookingError) {
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.error_outline, color: _C.textLight, size: 48),
              const SizedBox(height: 12),
              Text(state.message,
                  style: const TextStyle(color: _C.textMid)),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh_rounded, color: _C.primary),
                label: Text(l10n.retry,
                    style: const TextStyle(
                        color: _C.primary, fontWeight: FontWeight.w700)),
              ),
            ]),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildEmptyState(String status, AppLocalizations l10n) {
    final configs = {
      "UpComming": {
        "icon":      Icons.calendar_today_rounded,
        "color":     _C.primaryLight,
        "iconColor": _C.primary,
        "title":     l10n.noUpcomingTitle,
        "subtitle":  l10n.noUpcomingSubtitle,
      },
      "Completed": {
        "icon":      Icons.check_circle_outline_rounded,
        "color":     const Color(0xFFE4F9EF),
        "iconColor": Colors.green,
        "title":     l10n.noCompletedTitle,
        "subtitle":  l10n.noCompletedSubtitle,
      },
      "Cancelled": {
        "icon":      Icons.cancel_outlined,
        "color":     const Color(0xFFFFE4E4),
        "iconColor": Colors.redAccent,
        "title":     l10n.noCancelledTitle,
        "subtitle":  l10n.noCancelledSubtitle,
      },
    };
    final cfg = configs[status] ?? configs["UpComming"]!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
                color: cfg["color"] as Color, shape: BoxShape.circle),
            child: Icon(cfg["icon"] as IconData,
                color: cfg["iconColor"] as Color, size: 36),
          ),
          const SizedBox(height: 20),
          Text(cfg["title"] as String,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _C.textDark)),
          const SizedBox(height: 8),
          Text(cfg["subtitle"] as String,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 13.5, color: _C.textMid, height: 1.5)),
        ]),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final dynamic booking;
  final String status;
  final SharedPreference sharedPref;
  final MyBookingCubit cubit;

  const _BookingCard({
    required this.booking,
    required this.status,
    required this.sharedPref,
    required this.cubit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final bool isUpcoming  = status == "UpComming";
    final bool isCompleted = status == "Completed";
    final bool isCancelled = status == "Cancelled";

    Color  badgeBg;
    Color  badgeText;
    String badgeLabel;

    if (isUpcoming) {
      badgeBg    = _C.primaryLight;
      badgeText  = _C.primary;
      badgeLabel = l10n.badgeUpcoming;
    } else if (isCancelled) {
      badgeBg    = const Color(0xFFFFE4E4);
      badgeText  = Colors.redAccent;
      badgeLabel = l10n.badgeCancelled;
    } else {
      badgeBg    = const Color(0xFFE4F9EF);
      badgeText  = Colors.green;
      badgeLabel = l10n.badgeCompleted;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: _C.shadow, blurRadius: 12, offset: Offset(0, 4))
        ],
      ),
      child: Column(children: [

        // ── Doctor info ──────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Container(
              width: 56, height: 56,
              decoration: BoxDecoration(
                  color: _C.primaryLight,
                  borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.person_rounded,
                  color: _C.primary, size: 30),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    booking.doctorName ?? l10n.defaultDoctor,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _C.textDark),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    booking.categoryName ?? l10n.defaultSpecialist,
                    style: const TextStyle(fontSize: 13, color: _C.textMid),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                  color: badgeBg, borderRadius: BorderRadius.circular(20)),
              child: Text(badgeLabel,
                  style: TextStyle(
                      color: badgeText,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700)),
            ),
          ]),
        ),

        const Divider(height: 1, color: _C.divider, indent: 16, endIndent: 16),

        // ── Date / time chips ────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [
            _chip(Icons.calendar_today_rounded, booking.date ?? ""),
            const SizedBox(width: 10),
            _chip(Icons.access_time_rounded, booking.hour ?? ""),
          ]),
        ),

        // ── Actions (upcoming only) ──────────────────────────────────────
        if (isUpcoming) ...[
          const Divider(height: 1, color: _C.divider, indent: 16, endIndent: 16),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(children: [

              // View QR button
              GestureDetector(
                onTap: () => Navigator.pushNamed(
                  context,
                  AppointmentQrScreen.routeName,
                  arguments: {
                    'bookingId':  (booking.id ?? '').toString(),
                    'doctorName': booking.doctorName   ?? l10n.defaultDoctor,
                    'specialty':  booking.categoryName ?? l10n.defaultSpecialist,
                    'date':       booking.date         ?? '',
                    'time':       booking.hour         ?? '',
                  },
                ),
                child: Container(
                  width: double.infinity,
                  height: 42,
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0A6E6E), Color(0xFF00C2B2)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0A6E6E).withOpacity(0.3),
                        blurRadius: 8, offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.qr_code_rounded,
                          color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text(l10n.viewQrCode,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5)),
                    ],
                  ),
                ),
              ),

              // Cancel + Reschedule row
              Row(children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      final token = await sharedPref.getToken();
                      if (token != null) {
                        cubit.cancelBooking(
                          token:     token,
                          bookingId: booking.id,
                          status:    status,
                        );
                      }
                    },
                    child: Container(
                      height: 42,
                      decoration: BoxDecoration(
                          color: const Color(0xFFFFF0F0),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: Colors.redAccent.withOpacity(0.3))),
                      child: Center(
                        child: Text(l10n.cancelBooking,
                            style: const TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.white,
                      shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                              top: Radius.circular(28))),
                      builder: (_) => _RescheduleSheet(
                        bookingId:  booking.id,
                        status:     status,
                        sharedPref: sharedPref,
                        cubit:      cubit,
                      ),
                    ),
                    child: Container(
                      height: 42,
                      decoration: BoxDecoration(
                          color: _C.primary,
                          borderRadius: BorderRadius.circular(12)),
                      child: Center(
                        child: Text(l10n.reschedule,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5)),
                      ),
                    ),
                  ),
                ),
              ]),
            ]),
          ),
        ],

        // ── View Prescription (completed only) ───────────────────────────
        if (isCompleted) ...[
          const Divider(height: 1, color: _C.divider, indent: 16, endIndent: 16),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: GestureDetector(
              onTap: () => Navigator.pushNamed(
                context,
                UserPrescriptionsScreen.routeName,
                arguments: (booking.doctorId ?? '').toString(),
              ),
              child: Container(
                width: double.infinity,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFE4F9EF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: Colors.green.withOpacity(0.3)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.description_rounded,
                        color: Colors.green, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'View Prescription',
                      style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],

      ]),
    );
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
          color: _C.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _C.divider)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: _C.primary),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(
                fontSize: 12.5,
                color: _C.textMid,
                fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

class _RescheduleSheet extends StatefulWidget {
  final String bookingId;
  final String status;
  final SharedPreference sharedPref;
  final MyBookingCubit cubit;

  const _RescheduleSheet({
    required this.bookingId,
    required this.status,
    required this.sharedPref,
    required this.cubit,
  });

  @override
  State<_RescheduleSheet> createState() => _RescheduleSheetState();
}

class _RescheduleSheetState extends State<_RescheduleSheet> {
  DateTime _selectedDate = DateTime.now();
  String   _selectedTime = "10:00 AM";
  bool     _loading      = false;

  final List<String> _times = [
    "09:00 AM","09:30 AM","10:00 AM","10:30 AM","11:00 AM","11:30 AM",
    "03:00 PM","03:30 PM","04:00 PM","04:30 PM","05:00 PM","05:30 PM",
  ];

  String _to24Hour(String time) {
    final parts  = time.split(RegExp(r'[: ]'));
    int    hour  = int.parse(parts[0]);
    final minute = parts[1];
    final period = parts[2];
    if (period == "PM" && hour != 12) hour += 12;
    if (period == "AM" && hour == 12) hour = 0;
    return "${hour.toString().padLeft(2, '0')}:$minute:00";
  }

  String get _formattedDate =>
      "${_selectedDate.year}-"
          "${_selectedDate.month.toString().padLeft(2, '0')}-"
          "${_selectedDate.day.toString().padLeft(2, '0')}";

  Future<void> _confirm() async {
    setState(() => _loading = true);
    final token = await widget.sharedPref.getToken();
    if (token == null || !mounted) {
      setState(() => _loading = false);
      return;
    }
    await widget.cubit.rescheduleBooking(
      token:     token,
      bookingId: widget.bookingId,
      date:      _formattedDate,
      hour:      _to24Hour(_selectedTime),
      status:    widget.status,
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding:
      EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color: _C.divider, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 20),

            Row(children: [
              Container(
                width: 4, height: 20,
                decoration: BoxDecoration(
                    color: _C.accent, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(width: 10),
              Text(l10n.rescheduleAppointment,
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: _C.textDark,
                      letterSpacing: -0.3)),
            ]),
            const SizedBox(height: 20),

            Container(
              decoration: BoxDecoration(
                  color: _C.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _C.divider)),
              child: Theme(
                data: ThemeData(
                    colorScheme: const ColorScheme.light(
                        primary: _C.primary,
                        onPrimary: Colors.white,
                        surface: Colors.white)),
                child: CalendarDatePicker(
                  initialDate:   _selectedDate,
                  firstDate:     DateTime.now(),
                  lastDate:      DateTime(2030),
                  onDateChanged: (d) => setState(() => _selectedDate = d),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Row(children: [
              Container(
                width: 4, height: 16,
                decoration: BoxDecoration(
                    color: _C.accent, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(width: 8),
              Text(l10n.selectTime,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _C.textDark)),
            ]),
            const SizedBox(height: 12),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _times.length,
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount:   3,
                mainAxisSpacing:  8,
                crossAxisSpacing: 8,
                childAspectRatio: 2.6,
              ),
              itemBuilder: (_, i) {
                final t          = _times[i];
                final isSelected = t == _selectedTime;
                return GestureDetector(
                  onTap: () => setState(() => _selectedTime = t),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    decoration: BoxDecoration(
                      color: isSelected ? _C.primary : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: isSelected ? _C.primary : _C.divider),
                      boxShadow: isSelected
                          ? [
                        BoxShadow(
                            color: _C.primary.withOpacity(0.25),
                            blurRadius: 6,
                            offset: const Offset(0, 2))
                      ]
                          : [
                        const BoxShadow(
                            color: _C.shadow,
                            blurRadius: 4,
                            offset: Offset(0, 1))
                      ],
                    ),
                    child: Center(
                      child: Text(t,
                          style: TextStyle(
                              color:
                              isSelected ? Colors.white : _C.textMid,
                              fontWeight: FontWeight.w600,
                              fontSize: 12)),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: _C.primaryLight,
                  borderRadius: BorderRadius.circular(14),
                  border:
                  Border.all(color: _C.primary.withOpacity(0.2))),
              child: Row(children: [
                const Icon(Icons.event_available_rounded,
                    color: _C.primary, size: 20),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.newAppointment,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: _C.primary,
                            fontSize: 12.5)),
                    const SizedBox(height: 2),
                    Text(
                      "${_selectedDate.day}/${_selectedDate.month}/"
                          "${_selectedDate.year}  ·  $_selectedTime",
                      style: const TextStyle(
                          color: _C.textMid, fontSize: 13),
                    ),
                  ],
                ),
              ]),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _confirm,
                icon: _loading
                    ? const SizedBox(
                    width: 18, height: 18,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2.5))
                    : const Icon(Icons.check_circle_outline_rounded,
                    color: Colors.white, size: 20),
                label: Text(
                    _loading ? l10n.saving : l10n.confirmReschedule,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _C.primary,
                  disabledBackgroundColor: _C.divider,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}