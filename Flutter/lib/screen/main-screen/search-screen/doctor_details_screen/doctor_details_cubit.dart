import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../data/main-repo/main-repo/main-repo.dart';
import 'doctor_details_state.dart';

@injectable
class DoctorDetailsCubit extends Cubit<DoctorDetailsState> {
  final DoctorRepo doctorRepo;

  DoctorDetailsCubit(this.doctorRepo)
      : super(DoctorDetailsInitial());

  Future<void> getDoctorDetails(String doctorId) async {
    emit(DoctorDetailsLoading());

    try {
      final response = await doctorRepo.getDoctorDetails(doctorId);

      if (response.isNotEmpty) {
        emit(DoctorDetailsSuccess(response.first));
      } else {
        emit(DoctorDetailsError("No doctor data found"));
      }

    } catch (e) {
      emit(DoctorDetailsError(e.toString()));
    }
  }
  Future<void> rateDoctor(String doctorId, int rate) async {
    emit(RatingLoading());
    try {
      await doctorRepo.rateDoctor(doctorId, rate);
      emit(RatingSuccess());
      // أعد تحميل بيانات الدكتور عشان الـ rating يتحدث
      await getDoctorDetails(doctorId);
    } catch (e) {
      emit(RatingError(e.toString()));
    }
  }
}