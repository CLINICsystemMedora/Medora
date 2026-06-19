import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../constant/sherd-perfrance/sherd-prefrance.dart';
import '../../../../../data/booking_repo/booking_repo.dart';
import '../../../appointment_qr_screen/appointment_qr_screen.dart';
import 'bookingcubit.dart';
import 'bookingstate.dart';

class _B {
  static const primary       = Color(0xFF0A6E6E);
  static const primaryLight  = Color(0xFFE6F4F4);
  static const accent        = Color(0xFF00C2B2);
  static const surface       = Color(0xFFF7FAFA);
  static const textDark      = Color(0xFF0D1F22);
  static const textMid       = Color(0xFF4A6572);
  static const textLight     = Color(0xFF8FA9B2);
  static const divider       = Color(0xFFE3ECEE);
  static const shadow        = Color(0x14006060);
  static const unavailBg     = Color(0xFFFFF0F0);
  static const unavailText   = Color(0xFFE57373);
  static const unavailBorder = Color(0xFFFFCDD2);
}

class BookAppointmentScreen extends StatelessWidget {
  static String routeName = "BookAppointmentScreen";

  final String? doctorName;
  final String? specialty;
  final double? fees;

  const BookAppointmentScreen({
    super.key,
    this.doctorName,
    this.specialty,
    this.fees,
  });

  @override
  Widget build(BuildContext context) {
    final args     = ModalRoute.of(context)?.settings.arguments;
    final doctorId = (args != null && args is List && args.isNotEmpty)
        ? args[0].toString()
        : '';
    final drName   = (args is List && args.length > 1)
        ? args[1].toString()
        : (doctorName ?? 'Your Doctor');
    final spec     = (args is List && args.length > 2)
        ? args[2].toString()
        : (specialty ?? '');
    final amount   = (args is List && args.length > 3)
        ? (args[3] as num?)?.toDouble() ?? 0.0
        : (fees ?? 0.0);

    return BlocProvider(
      create: (_) => BookingCubit(),
      child: BookAppointmentView(
        doctorId:   doctorId,
        doctorName: drName,
        specialty:  spec,
        fees:       amount,
      ),
    );
  }
}

class BookAppointmentView extends StatefulWidget {
  final String doctorId;
  final String doctorName;
  final String specialty;
  final double fees;

  const BookAppointmentView({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.specialty,
    required this.fees,
  });

  @override
  State<BookAppointmentView> createState() => _BookAppointmentViewState();
}

class _BookAppointmentViewState extends State<BookAppointmentView> {
  DateTime              selectedDate = DateTime.now();
  String                selectedTime = "10:00 AM";
  bool                  showSuccess  = false;
  List<UnavailableSlot> _unavailable = [];

  final List<String> times = [
    "09:00 AM", "09:30 AM", "10:00 AM", "10:30 AM",
    "11:00 AM", "11:30 AM", "12:00 PM", "12:30 PM",
    "01:00 PM", "01:30 PM", "02:00 PM", "02:30 PM",
    "03:00 PM", "03:30 PM", "04:00 PM", "04:30 PM",
    "05:00 PM", "05:30 PM",
  ];

  String convertTo24Hour(String time) {
    final parts  = time.split(RegExp(r'[: ]'));
    int    hour  = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    final period = parts[2];

    if (period == "AM" && hour == 12) hour = 0;
    if (period == "PM" && hour != 12) hour += 12;

    return "${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}:00";
  }

  String get _formattedDate =>
      "${selectedDate.year}-"
          "${selectedDate.month.toString().padLeft(2, '0')}-"
          "${selectedDate.day.toString().padLeft(2, '0')}";

  String get _appointmentLabel =>
      "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}"
          "  ·  $selectedTime";

  bool _isUnavailable(String slot) {
    final h24       = convertTo24Hour(slot);
    final slotShort = h24.substring(0, 5);
    return _unavailable.any(
            (u) => u.date == _formattedDate && u.hourShort == slotShort);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _fetchUnavailable());
  }

  Future<void> _fetchUnavailable() async {
    final token = await SharedPreference().getToken();
    if (token == null || !mounted) return;
    context.read<BookingCubit>().loadUnavailableSlots(
      doctorId: widget.doctorId,
      token:    token,
    );
  }

  Future<void> _confirmAppointment(BuildContext context) async {
    final token = await SharedPreference().getToken();
    if (token != null && mounted) {
      context.read<BookingCubit>().book(
        widget.doctorId,
        token,
        date: _formattedDate,
        hour: convertTo24Hour(selectedTime),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n       = AppLocalizations.of(context)!;
    final sharedPref = SharedPreference();

    return BlocListener<BookingCubit, BookingState>(
      listener: (context, state) {
        if (state is BookingUnavailableLoaded) {
          setState(() => _unavailable = state.unavailableSlots);
          return;
        }
        if (state is BookingLoading) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => const Center(
                child: CircularProgressIndicator(color: _B.primary)),
          );
        }
        if (state is BookingSuccess) {
          if (Navigator.canPop(context)) Navigator.pop(context);
          setState(() => showSuccess = true);
        }
        if (state is BookingError) {
          if (Navigator.canPop(context)) Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content:         Text(state.message),
            backgroundColor: Colors.redAccent,
            behavior:        SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
          ));
        }
      },
      child: Scaffold(
        backgroundColor: _B.surface,
        body: Stack(children: [
          Column(children: [
            _buildHeader(context, l10n),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle(l10n.selectDate),
                    const SizedBox(height: 12),
                    _buildCalendar(),
                    const SizedBox(height: 24),
                    _sectionTitle(l10n.selectTime),
                    const SizedBox(height: 6),
                    _buildLegend(l10n),
                    const SizedBox(height: 10),
                    _buildTimeGrid(),
                    const SizedBox(height: 24),
                    _buildSummaryCard(l10n),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ]),

          Positioned(
            bottom: 0, left: 0, right: 0,
            child: _buildConfirmButton(context, sharedPref, l10n),
          ),

          if (showSuccess) _buildSuccessOverlay(context, l10n),
        ]),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n) {
    return Container(
      color: _B.primary,
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 12, 20, 20),
      child: Row(children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white, size: 18),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(l10n.bookAppointment,
              style: const TextStyle(
                  color: Colors.white, fontSize: 20,
                  fontWeight: FontWeight.w800, letterSpacing: -0.3)),
        ),
        Container(
          width: 38, height: 38,
          decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.calendar_month_rounded,
              color: Colors.white, size: 18),
        ),
      ]),
    );
  }

  Widget _sectionTitle(String title) {
    return Row(children: [
      Container(
          width: 4, height: 18,
          decoration: BoxDecoration(
              color: _B.accent, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 8),
      Text(title,
          style: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.w700,
              color: _B.textDark)),
    ]);
  }

  Widget _buildLegend(AppLocalizations l10n) {
    return Row(children: [
      _dot(_B.primary, l10n.legendAvailable),
      const SizedBox(width: 14),
      _dot(Colors.white, l10n.legendSelected, border: _B.primary),
      const SizedBox(width: 14),
      _dot(_B.unavailBg, l10n.legendUnavailable,
          border: _B.unavailBorder, textColor: _B.unavailText),
    ]);
  }

  Widget _dot(Color bg, String label,
      {Color? border, Color textColor = _B.textLight}) {
    return Row(children: [
      Container(
        width: 12, height: 12,
        decoration: BoxDecoration(
            color: bg, shape: BoxShape.circle,
            border: Border.all(
                color: border ?? bg.withOpacity(0.5), width: 1.5)),
      ),
      const SizedBox(width: 5),
      Text(label,
          style: TextStyle(
              fontSize: 11.5,
              color: textColor,
              fontWeight: FontWeight.w500)),
    ]);
  }

  Widget _buildCalendar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
              color: _B.shadow, blurRadius: 12, offset: Offset(0, 4))
        ],
      ),
      child: Theme(
        data: ThemeData(
            colorScheme: const ColorScheme.light(
                primary: _B.primary,
                onPrimary: Colors.white,
                surface: Colors.white)),
        child: CalendarDatePicker(
          initialDate:   selectedDate,
          firstDate:     DateTime.now(),
          lastDate:      DateTime(2030),
          onDateChanged: (date) {
            setState(() {
              selectedDate = date;
              if (_isUnavailable(selectedTime)) {
                selectedTime = times.firstWhere(
                      (t) => !_isUnavailable(t),
                  orElse: () => times.first,
                );
              }
            });
            _fetchUnavailable();
          },
        ),
      ),
    );
  }

  Widget _buildTimeGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: times.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, mainAxisSpacing: 10,
        crossAxisSpacing: 10, childAspectRatio: 2.5,
      ),
      itemBuilder: (_, i) {
        final time       = times[i];
        final isSelected = time == selectedTime;
        final isUnavail  = _isUnavailable(time);

        final Color bg = isUnavail
            ? _B.unavailBg
            : isSelected ? _B.primary : Colors.white;
        final Color borderColor = isUnavail
            ? _B.unavailBorder
            : isSelected ? _B.primary : _B.divider;
        final Color textColor = isUnavail
            ? _B.unavailText
            : isSelected ? Colors.white : _B.textMid;

        return GestureDetector(
          onTap: isUnavail
              ? null
              : () => setState(() => selectedTime = time),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: 1),
              boxShadow: isSelected && !isUnavail
                  ? [BoxShadow(
                  color: _B.primary.withOpacity(0.3),
                  blurRadius: 8, offset: const Offset(0, 3))]
                  : [const BoxShadow(
                  color: _B.shadow,
                  blurRadius: 4, offset: Offset(0, 2))],
            ),
            child: Stack(alignment: Alignment.center, children: [
              Text(time,
                  style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      decoration: isUnavail
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      decorationColor: _B.unavailText)),
              if (isUnavail)
                Positioned(
                  top: 4, right: 6,
                  child: Icon(Icons.lock_outline_rounded,
                      size: 10,
                      color: _B.unavailText.withOpacity(0.7)),
                ),
            ]),
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _B.primaryLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _B.primary.withOpacity(0.2)),
      ),
      child: Row(children: [
        const Icon(Icons.event_available_rounded,
            color: _B.primary, size: 22),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l10n.appointmentSummary,
              style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: _B.primary, fontSize: 13)),
          const SizedBox(height: 3),
          Text(_appointmentLabel,
              style: const TextStyle(
                  color: _B.textMid, fontSize: 13.5)),
        ]),
      ]),
    );
  }

  Widget _buildConfirmButton(BuildContext context,
      SharedPreference sharedPref, AppLocalizations l10n) {
    final bool blocked = _isUnavailable(selectedTime);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(
            color: _B.shadow, blurRadius: 12,
            offset: Offset(0, -4))],
      ),
      child: SizedBox(
        height: 54,
        child: ElevatedButton.icon(
          onPressed: blocked ? null : () => _confirmAppointment(context),
          icon: const Icon(Icons.check_circle_outline_rounded,
              color: Colors.white, size: 20),
          label: Text(
            l10n.confirmAppointment,
            style: const TextStyle(
                color: Colors.white, fontSize: 16,
                fontWeight: FontWeight.w700, letterSpacing: 0.3),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: _B.primary,
            disabledBackgroundColor: _B.divider,
            disabledForegroundColor: _B.textLight,
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessOverlay(BuildContext context, AppLocalizations l10n) {
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 28),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 30, offset: const Offset(0, 10))],
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 80, height: 80,
              decoration: const BoxDecoration(
                  color: Color(0xFFE4F9EF), shape: BoxShape.circle),
              child: const Icon(Icons.check_circle_rounded,
                  size: 46, color: Colors.green),
            ),
            const SizedBox(height: 20),
            Text(l10n.bookingConfirmed,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800,
                    color: _B.textDark, letterSpacing: -0.3)),
            const SizedBox(height: 8),
            Text(
              l10n.bookingConfirmedDetail(
                "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}",
                selectedTime,
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: _B.textMid, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 24),

            // Done → go to QR
            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  setState(() => showSuccess = false);
                  Navigator.pushNamed(
                    context,
                    AppointmentQrScreen.routeName,
                    arguments: {
                      'doctorid': widget.doctorId,
                      'bookingId': 'NEW',
                      'doctorName': widget.doctorName,
                      'specialty': widget.specialty,
                      'date': _formattedDate,
                      'time': selectedTime,
                    },
                  );
                },
                icon: const Icon(Icons.qr_code_rounded,
                    color: Colors.white, size: 20),
                label: Text(l10n.viewQrCode,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _B.primary, elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Edit
            GestureDetector(
              onTap: () => setState(() => showSuccess = false),
              child: Text(l10n.editAppointment,
                  style: const TextStyle(
                      color: _B.primary, fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline)),
            ),
          ]),
        ),
      ),
    );
  }
}