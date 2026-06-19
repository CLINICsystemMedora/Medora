import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../data/booking_repo/booking_repo.dart';
import 'bookingstate.dart';

class BookingCubit extends Cubit<BookingState> {
  final BookingRepo bookingRepo = BookingRepoImpl();

  BookingCubit() : super(BookingInitial());

  /// Load unavailable slots for this doctor so the UI can disable them
  Future<void> loadUnavailableSlots({
    required String doctorId,
    required String token,
  }) async {
    try {
      final slots = await bookingRepo.getNonAvailableSlots(
        doctorId: doctorId,
        token: token,
      );
      emit(BookingUnavailableLoaded(slots));
    } catch (e) {
      // Non-fatal: just emit empty list so UI still works
      emit(BookingUnavailableLoaded([]));
    }
  }

  /// Book appointment
  Future<void> book(
      String doctorId,
      String token, {
        required String date,
        required String hour,
      }) async {
    emit(BookingLoading());
    try {
      await bookingRepo.bookAppointment(
        doctorId: doctorId,
        token: token,
        date: date,
        hour: hour,
      );
      emit(BookingSuccess());
    } catch (e) {
      emit(BookingError(e.toString()));
    }
  }
}