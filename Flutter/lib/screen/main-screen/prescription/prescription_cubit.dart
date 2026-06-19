// features/prescription/cubit/prescription_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../constant/sherd-perfrance/sherd-prefrance.dart';
import '../../../data/prescription_repository/prescription_repository.dart';
import '../../../model/prescription_model.dart';

enum PrescriptionStatus { initial, loading, success, failure }

class PrescriptionState {
  final PrescriptionStatus      status;
  final List<PrescriptionModel> prescriptions;
  final String?                 errorMessage;

  const PrescriptionState({
    this.status        = PrescriptionStatus.initial,
    this.prescriptions = const [],
    this.errorMessage,
  });

  PrescriptionState copyWith({
    PrescriptionStatus?      status,
    List<PrescriptionModel>? prescriptions,
    String?                  errorMessage,
  }) =>
      PrescriptionState(
        status:        status        ?? this.status,
        prescriptions: prescriptions ?? this.prescriptions,
        errorMessage:  errorMessage  ?? this.errorMessage,
      );
}

@injectable
class PrescriptionCubit extends Cubit<PrescriptionState> {
  final PrescriptionRepository _repo;
  final SharedPreference       _sharedPref;

  String? lastDoctorId;

  PrescriptionCubit(this._repo, this._sharedPref)
      : super(const PrescriptionState());

  Future<void> load({required String doctorId}) async {
    lastDoctorId = doctorId;
    emit(state.copyWith(status: PrescriptionStatus.loading));

    try {
      final token = await _sharedPref.getToken();

      if (token == null) {
        emit(state.copyWith(
          status:       PrescriptionStatus.failure,
          errorMessage: 'Session expired. Please log in again.',
        ));
        return;
      }

      final list = await _repo.getPrescriptions(
        doctorId: doctorId,
        token:    token,
      );

      emit(state.copyWith(
        status:        PrescriptionStatus.success,
        prescriptions: list,
      ));
    } catch (e) {
      emit(state.copyWith(
        status:       PrescriptionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }
}