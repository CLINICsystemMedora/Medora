import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../data/main-repo/main-repo/main-repo.dart';
import 'doctorstate.dart';

@injectable
class DoctorCubit extends Cubit<DoctorState> {
  final DoctorRepo repo;

  DoctorCubit(this.repo) : super(DoctorInitial());

  Future<void> getAllDoctors() async {
    emit(DoctorLoading());

    try {
      final doctors = await repo.getAllDoctors();
      emit(DoctorSuccess(doctors));
    } catch (e) {
      emit(DoctorError(e.toString()));
    }
  }

  Future<void> getDoctorsByCategory(String category) async {
    emit(DoctorLoading());

    try {
      if (category == "All") {
        final doctors = await repo.getAllDoctors();
        emit(DoctorSuccess(doctors));
      } else {
        final doctors =
        await repo.getDoctorsByCategory(category.toLowerCase());

        emit(DoctorSuccess(doctors));
      }
    } catch (e) {
      emit(DoctorError(e.toString()));
    }
  }

}
