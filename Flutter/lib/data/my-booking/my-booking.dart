import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../model/booking_model.dart';

class MyBookingRepo {
  final String baseUrl = "https://clinic4.runasp.net";

  Future<List<BookingModel>> getBookings({
    required String token,
    required String status,
  }) async {
    final url = Uri.parse('$baseUrl/api/Appointment/MyBooking?status=$status');

    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final List decoded = json.decode(response.body);
      return decoded.map((e) => BookingModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch bookings');
    }
  }

  /// cancel booking
  Future<void> cancelBooking({
    required String token,
    required String bookingId,
  }) async {

    final url = Uri.parse('$baseUrl/api/Appointment/cancel/$bookingId');

    final response = await http.put(
      url,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    print("Status Code: ${response.statusCode}");
    print("Response Body: ${response.body}");

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception("Failed to cancel booking");
    }
  }

  /// reschedule booking
  Future<void> rescheduleBooking({
    required String token,
    required String bookingId,
    required String date,
    required String hour,
  }) async {
    final url = Uri.parse('$baseUrl/api/Appointment/$bookingId');

    final response = await http.put(
      url,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "date": date,
        "hour": hour,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to reschedule booking");
    }
  }
}