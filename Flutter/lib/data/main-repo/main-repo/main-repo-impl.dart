import 'package:injectable/injectable.dart';

import '../../../model/doctor_details_response.dart';
import '../../../model/get_all_doctor_response.dart';
import '../../../model/notification_response.dart';
import 'main-remot-data-source/main-remot-data-source.dart';
import 'main-repo.dart';

@LazySingleton(as: DoctorRepo)
class DoctorRepoImpl implements DoctorRepo {
  final DoctorRemoteDataSource remoteDataSource;

  DoctorRepoImpl(this.remoteDataSource);

  @override
  Future<List<GetDoctorResponse>> getAllDoctors() {
    return remoteDataSource.getAllDoctors();
  }
  @override
  Future<List<GetDoctorResponse>> getDoctorsByCategory(String category) {
    return remoteDataSource.getDoctorsByCategory(category);
  }
  Future<List<DoctorDetailsResponse>> getDoctorDetails(String doctorId) {
    return remoteDataSource.getDoctorDetails(doctorId);
  }
  @override
  Future<List<GetDoctorResponse>> getFavorites() {
    return remoteDataSource.getFavorites();
  }

  @override
  Future<void> addToFavorite(String doctorId) {
    return remoteDataSource.addToFavorite(doctorId);
  }

  @override
  Future<void> removeFavorite(String doctorId) {
    return remoteDataSource.removeFavorite(doctorId);
  }
  @override

  Future<List<NotificationResponse>> getNotifications() {
    return remoteDataSource.getNotifications();
  }

  @override
  Future<void> markNotification(String notificationId) {
    return remoteDataSource.markNotification(notificationId);
  }
  @override
  Future<void> rateDoctor(String doctorId, int rate) {
    return remoteDataSource.rateDoctor(doctorId, rate);
  }

}
