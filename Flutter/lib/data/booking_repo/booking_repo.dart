import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:internet_connection_checker/internet_connection_checker.dart';
import '../../../constant/constants.dart';
import '../../../constant/end_points.dart';

// ── Model for a non-available slot ───────────────────────────────────────────
class UnavailableSlot {
  final String date;
  final String hour; // "HH:mm:ss" format from API

  UnavailableSlot({required this.date, required this.hour});

  factory UnavailableSlot.fromJson(Map<String, dynamic> json) {
    return UnavailableSlot(
      date: json['date'] ?? '',
      hour: json['hour'] ?? '',
    );
  }

  /// Normalize to "HH:mm" for easy comparison with time-slot strings
  String get hourShort {
    final parts = hour.split(':');
    if (parts.length < 2) return hour;
    return '${parts[0]}:${parts[1]}';
  }
}

// ── Abstract repo ─────────────────────────────────────────────────────────────
abstract class BookingRepo {
  Future<void> bookAppointment({
    required String doctorId,
    required String token,
    required String date,
    required String hour,
  });

  /// Returns list of unavailable slots for the given doctor
  Future<List<UnavailableSlot>> getNonAvailableSlots({
    required String doctorId,
    required String token,
  });
}

// ── Implementation ────────────────────────────────────────────────────────────
class BookingRepoImpl implements BookingRepo {
  final http.Client client = http.Client();
  final InternetConnectionChecker connectionChecker =
  InternetConnectionChecker();

  @override
  Future<void> bookAppointment({
    required String doctorId,
    required String token,
    required String date,
    required String hour,
  }) async {
    if (!await connectionChecker.hasConnection) {
      throw Exception("No internet connection");
    }

    final uri =
    Uri.parse("${EndPoints.baseUrl}/api/Appointment/$doctorId");

    final response = await client.post(
      uri,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({"date": date, "hour": hour}),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception("Failed to book appointment: ${response.body}");
    }
  }

  @override
  Future<List<UnavailableSlot>> getNonAvailableSlots({
    required String doctorId,
    required String token,
  }) async {
    if (!await connectionChecker.hasConnection) {
      throw Exception("No internet connection");
    }

    final uri = Uri.parse(
        "${EndPoints.baseUrl}/api/Appointment/non-available/$doctorId");

    final response = await client.get(
      uri,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final List<dynamic> json = jsonDecode(response.body);
      return json.map((e) => UnavailableSlot.fromJson(e)).toList();
    } else {
      throw Exception(
          "Failed to fetch unavailable slots: ${response.body}");
    }
  }
}