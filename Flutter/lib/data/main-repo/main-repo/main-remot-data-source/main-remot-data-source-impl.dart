import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

import '../../../../constant/constants.dart';
import '../../../../constant/end_points.dart';
import '../../../../constant/sherd-perfrance/sherd-prefrance.dart';
import '../../../../model/doctor_details_response.dart';
import '../../../../model/get_all_doctor_response.dart';
import '../../../../model/notification_response.dart';
import 'main-remot-data-source.dart';

@LazySingleton(as: DoctorRemoteDataSource)
class DoctorRemoteDataSourceImpl implements DoctorRemoteDataSource {
  final http.Client client;
  final InternetConnectionChecker internetConnectionChecker;
  final SharedPreference sharedPreference;

  DoctorRemoteDataSourceImpl(
      this.client,
      this.internetConnectionChecker,
      this.sharedPreference,
      );

  @override
  Future<List<GetDoctorResponse>> getAllDoctors() async {
    Uri uri = Uri.parse(EndPoints.doctor);

    if (await internetConnectionChecker.hasConnection) {
      final response = await client.get(uri);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final List decoded = jsonDecode(response.body);
        return decoded.map((e) => GetDoctorResponse.fromJson(e)).toList();
      } else {
        throw Exception(Constants.defaultErrorMessage);
      }
    } else {
      throw Exception(Constants.internetErrorMessage);
    }
  }

  @override
  Future<List<GetDoctorResponse>> getDoctorsByCategory(String category) async {
    Uri uri = Uri.parse(
        "${EndPoints.baseUrl}/api/Doctor/by-CategoryName/$category");

    if (await internetConnectionChecker.hasConnection) {
      final response = await client.get(uri);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final List decoded = jsonDecode(response.body);
        return decoded.map((e) => GetDoctorResponse.fromJson(e)).toList();
      } else {
        throw Exception("Server Error ${response.statusCode}");
      }
    } else {
      throw Exception(Constants.internetErrorMessage);
    }
  }

  @override
  Future<List<DoctorDetailsResponse>> getDoctorDetails(String doctorId) async {
    Uri uri = Uri.parse("${EndPoints.baseUrl}/api/DoctorDetails/$doctorId");

    if (await internetConnectionChecker.hasConnection) {
      final response = await client.get(uri);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final List decoded = jsonDecode(response.body);
        return decoded.map((e) => DoctorDetailsResponse.fromJson(e)).toList();
      } else {
        throw Exception("Server Error ${response.statusCode}");
      }
    } else {
      throw Exception(Constants.internetErrorMessage);
    }
  }

  @override
  Future<List<GetDoctorResponse>> getFavorites() async {
    final token = await sharedPreference.getToken();
    Uri uri = Uri.parse("${EndPoints.baseUrl}/api/Favourite/GetFavourites");

    if (await internetConnectionChecker.hasConnection) {
      final response = await client.get(
        uri,
        headers: {"Authorization": "Bearer $token"},
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final List decoded = jsonDecode(response.body);
        return decoded.map((e) => GetDoctorResponse.fromJson(e)).toList();
      } else {
        throw Exception("Failed to load favorites");
      }
    } else {
      throw Exception(Constants.internetErrorMessage);
    }
  }

  @override
  Future<void> addToFavorite(String doctorId) async {
    final token = await sharedPreference.getToken();
    Uri uri = Uri.parse("${EndPoints.baseUrl}/api/Favourite/AddToFav");

    final response = await client.post(
      uri,
      body: jsonEncode({"doctorId": doctorId}),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception("Failed to add favorite");
    }
  }

  @override
  Future<void> removeFavorite(String doctorId) async {
    final token = await sharedPreference.getToken();
    Uri uri = Uri.parse("${EndPoints.baseUrl}/api/Favourite/$doctorId");

    final response = await client.delete(
      uri,
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception("Failed to remove favorite");
    }
  }

  @override
  Future<List<NotificationResponse>> getNotifications() async {
    final token = await sharedPreference.getToken();
    Uri uri = Uri.parse("${EndPoints.baseUrl}/api/Notification");

    if (await internetConnectionChecker.hasConnection) {
      final response = await client.get(
        uri,
        headers: {"Authorization": "Bearer $token"},
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final List decoded = jsonDecode(response.body);
        return decoded.map((e) => NotificationResponse.fromJson(e)).toList();
      } else {
        throw Exception("Failed to load notifications");
      }
    } else {
      throw Exception(Constants.internetErrorMessage);
    }
  }

  @override
  Future<void> markNotification(String notificationId) async {
    final token = await sharedPreference.getToken();
    Uri uri = Uri.parse(
        "${EndPoints.baseUrl}/api/Notification/mark-as-read/$notificationId");

    final response = await client.post(
      uri,
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception("Failed to mark notification");
    }
  }

  // ✅ NEW — بيبعت الـ FCM Token للـ Backend
  @override
  Future<void> saveFcmToken(String fcmToken) async {
    final token = await sharedPreference.getToken();
    Uri uri = Uri.parse("${EndPoints.baseUrl}/api/Notification/save-token");

    final response = await client.post(
      uri,
      body: jsonEncode({"fcmToken": fcmToken}),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception("Failed to save FCM token");
    }
  }
  @override
  Future<void> rateDoctor(String doctorId, int rate) async {
    final token = await sharedPreference.getToken();
    Uri uri = Uri.parse("${EndPoints.baseUrl}/api/DoctorDetails/rate");

    final response = await client.post(
      uri,
      body: jsonEncode({"doctorId": doctorId, "rate": rate}),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception("Failed to rate doctor");
    }
  }
}