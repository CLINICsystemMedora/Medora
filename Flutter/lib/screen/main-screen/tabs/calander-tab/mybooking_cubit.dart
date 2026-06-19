// mybooking_cubit.dart (full file)
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../data/my-booking/my-booking.dart';
import 'mybooking_state.dart';

class MyBookingCubit extends Cubit<MyBookingState> {
  final MyBookingRepo repo;
  String? _lastToken;
  String? _lastStatus;

  MyBookingCubit(this.repo) : super(MyBookingInitial());

  Future<void> fetchBookings({
    required String token,
    required String status,
  }) async {
    // ✅ cache token + status for internal refreshes
    _lastToken  = token;
    _lastStatus = status;
    try {
      emit(MyBookingLoading());
      final bookings = await repo.getBookings(token: token, status: status);
      emit(MyBookingLoaded(bookings));
    } catch (e) {
      emit(MyBookingError(e.toString()));
    }
  }

  Future<void> _refresh() async {
    if (_lastToken == null || _lastStatus == null) return;
    await fetchBookings(token: _lastToken!, status: _lastStatus!);
  }

  Future<void> cancelBooking({
    required String token,
    required String bookingId,
    required String status,
  }) async {
    try {
      await repo.cancelBooking(token: token, bookingId: bookingId);
      await _refresh();
    } catch (e) {
      emit(MyBookingError(e.toString()));
    }
  }

  Future<void> rescheduleBooking({
    required String token,
    required String bookingId,
    required String date,
    required String hour,
    required String status,
  }) async {
    try {
      await repo.rescheduleBooking(
        token:     token,
        bookingId: bookingId,
        date:      date,
        hour:      hour,
      );
      await _refresh();
    } catch (e) {
      emit(MyBookingError(e.toString()));
    }
  }
}