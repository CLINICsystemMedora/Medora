// features/prescription/screens/prescription_viewmodel.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../data/prescription_repository/prescription_repository.dart';
import '../../../model/prescription_model.dart';

// ── State ─────────────────────────────────────────────────────────────────────

class PrescriptionDetailState {
  final bool    isDownloading;
  final String? downloadedFilePath;
  final String? errorMessage;

  const PrescriptionDetailState({
    this.isDownloading      = false,
    this.downloadedFilePath,
    this.errorMessage,
  });

  PrescriptionDetailState copyWith({
    bool?   isDownloading,
    String? downloadedFilePath,
    String? errorMessage,
  }) =>
      PrescriptionDetailState(
        isDownloading:      isDownloading      ?? this.isDownloading,
        downloadedFilePath: downloadedFilePath ?? this.downloadedFilePath,
        errorMessage:       errorMessage       ?? this.errorMessage,
      );
}

// ── ViewModel ─────────────────────────────────────────────────────────────────

@injectable
class PrescriptionViewModel extends Cubit<PrescriptionDetailState> {
  final PrescriptionRepository repo;

  PrescriptionViewModel(this.repo) : super(const PrescriptionDetailState());

  Future<void> downloadPrescription(PrescriptionModel prescription) async {
    if (state.isDownloading) return;

    emit(state.copyWith(
      isDownloading:      true,
      downloadedFilePath: null,
      errorMessage:       null,
    ));

    try {
      final path = await repo.downloadPrescription(prescription);
      emit(state.copyWith(
        isDownloading:      false,
        downloadedFilePath: path,
      ));
    } catch (e) {
      emit(state.copyWith(
        isDownloading: false,
        errorMessage:  e.toString(),
      ));
    }
  }
}