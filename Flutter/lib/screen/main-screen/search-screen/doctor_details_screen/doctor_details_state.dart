import '../../../../model/doctor_details_response.dart';

abstract class DoctorDetailsState {}

class DoctorDetailsInitial extends DoctorDetailsState {}

class DoctorDetailsLoading extends DoctorDetailsState {}

class DoctorDetailsSuccess extends DoctorDetailsState {
  final DoctorDetailsResponse doctor;

  DoctorDetailsSuccess(this.doctor);
}
class RatingLoading extends DoctorDetailsState {}

class RatingSuccess extends DoctorDetailsState {}

class RatingError extends DoctorDetailsState {
  final String message;
  RatingError(this.message);
}

class DoctorDetailsError extends DoctorDetailsState {
  final String message;

  DoctorDetailsError(this.message);
}