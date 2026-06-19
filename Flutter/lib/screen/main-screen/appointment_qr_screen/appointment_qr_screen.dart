import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../prescription/prescription_list_screen.dart';


class _Q {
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

class AppointmentQrScreen extends StatelessWidget {
  static const routeName = "appointment_qr";
final String doctorid;
  final String bookingId;
  final String doctorName;
  final String specialty;
  final String date;
  final String time;

  const AppointmentQrScreen({
    super.key,
    required this.bookingId,
    required this.doctorName,
    required this.specialty,
    required this.date,
    required this.time,
    required this.doctorid
  });

  String get _qrData =>
      'BOOKING:$bookingId|DR:$doctorName|DATE:$date|TIME:$time|DoctorId:$doctorid';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: _Q.surface,
      body: Column(children: [
        // ── Teal header ──────────────────────────────────────────────────
        Container(
          color: _Q.primary,
          padding: EdgeInsets.fromLTRB(
              20, MediaQuery.of(context).padding.top + 12, 20, 24),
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
              child: Text(l10n.appointmentQr,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 20,
                      fontWeight: FontWeight.w800, letterSpacing: -0.3)),
            ),
          ]),
        ),

        // ── Body ─────────────────────────────────────────────────────────
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              const SizedBox(height: 8),

              // Instruction banner
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: _Q.primaryLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _Q.primary.withOpacity(0.2))),
                child: Row(children: [
                  const Icon(Icons.info_outline_rounded,
                      color: _Q.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(l10n.qrInstruction,
                        style: const TextStyle(
                            fontSize: 13.5, color: _Q.primary,
                            fontWeight: FontWeight.w500, height: 1.4)),
                  ),
                ]),
              ),

              const SizedBox(height: 28),

              // ── QR card ───────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                        color: _Q.shadow, blurRadius: 20,
                        offset: Offset(0, 8))
                  ],
                ),
                child: Column(children: [
                  Text(doctorName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800,
                          color: _Q.textDark, letterSpacing: -0.3)),
                  const SizedBox(height: 4),
                  Text(specialty,
                      style: const TextStyle(
                          fontSize: 13.5, color: _Q.primary,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 20),

                  QrImageView(
                    data:    _qrData,
                    version: QrVersions.auto,
                    size:    220,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color:    Color(0xFF0A6E6E),
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color:           Color(0xFF0A6E6E),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                        color: _Q.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _Q.divider)),
                    child: Text(
                        "${l10n.qrBookingId}: $bookingId",
                        style: const TextStyle(
                            fontSize: 12, color: _Q.textLight,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5)),
                  ),
                ]),
              ),

              const SizedBox(height: 24),

              // ── Booking details card ───────────────────────────────────
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                        color: _Q.shadow, blurRadius: 12,
                        offset: Offset(0, 4))
                  ],
                ),
                child: Column(children: [
                  _detailRow(Icons.calendar_today_rounded,
                      l10n.qrDate, date),
                  const Divider(height: 1, color: _Q.divider,
                      indent: 16, endIndent: 16),
                  _detailRow(Icons.access_time_rounded,
                      l10n.qrTime, time),
                  const Divider(height: 1, color: _Q.divider,
                      indent: 16, endIndent: 16),
                  _detailRow(Icons.check_circle_outline_rounded,
                      l10n.qrStatus, l10n.qrConfirmed,
                      valueColor: Colors.green),
                ]),
              ),

              const SizedBox(height: 16),

              // ── Prescription button ────────────────────────────────────

              const SizedBox(height: 16),

              // ── Share button ───────────────────────────────────────────
              SizedBox(
                width: double.infinity, height: 52,
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.qrShareComingSoon),
                        backgroundColor: _Q.primary,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        margin: const EdgeInsets.all(16),
                      ),
                    );
                  },
                  icon: const Icon(Icons.share_rounded,
                      color: _Q.primary, size: 20),
                  label: Text(l10n.qrShareButton,
                      style: const TextStyle(
                          color: _Q.primary, fontSize: 15,
                          fontWeight: FontWeight.w700)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: _Q.primary, width: 1.5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _detailRow(IconData icon, String label, String value,
      {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(children: [
        Container(
          width: 38, height: 38,
          decoration: BoxDecoration(
              color: _Q.primaryLight,
              borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: _Q.primary, size: 18),
        ),
        const SizedBox(width: 12),
        Text(label,
            style: const TextStyle(
                fontSize: 14, color: _Q.textMid,
                fontWeight: FontWeight.w500)),
        const Spacer(),
        Text(value,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.w700,
                color: valueColor ?? _Q.textDark)),
      ]),
    );
  }
}

// ── Prescription Entry Button ─────────────────────────────────────────────────

