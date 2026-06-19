import '../../../model/doctor_details_response.dart';
import '../../../model/get_all_doctor_response.dart';
import '../../../model/notification_response.dart';

abstract class DoctorRepo {
  Future<List<GetDoctorResponse>> getAllDoctors();
  Future<List<GetDoctorResponse>> getDoctorsByCategory(String category);
  Future<List<DoctorDetailsResponse>> getDoctorDetails(String doctorId);
  Future<List<GetDoctorResponse>> getFavorites();
  Future<void> addToFavorite(String doctorId);
  Future<void> removeFavorite(String doctorId);
  Future<void> markNotification(String notificationId);
  Future<List<NotificationResponse>> getNotifications();
  Future<void> rateDoctor(String doctorId, int rate);



}

