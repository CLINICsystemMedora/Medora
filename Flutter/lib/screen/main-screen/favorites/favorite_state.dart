import '../../../model/get_all_doctor_response.dart';

abstract class FavoriteState {}

class FavoriteInitial extends FavoriteState {}

class FavoriteLoading extends FavoriteState {}

class FavoriteSuccess extends FavoriteState {
  final List<GetDoctorResponse> doctors;
  FavoriteSuccess(this.doctors);
}

class FavoriteError extends FavoriteState {
  final String message;
  FavoriteError(this.message);
}