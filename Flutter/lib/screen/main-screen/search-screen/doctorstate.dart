import '../../../model/get_all_doctor_response.dart';

abstract class DoctorState {}

class DoctorInitial extends DoctorState {}

class DoctorLoading extends DoctorState {}

class DoctorSuccess extends DoctorState {
  final List<GetDoctorResponse> doctors;

  DoctorSuccess(this.doctors);
}

class DoctorError extends DoctorState {
  final String message;

  DoctorError(this.message);
}
