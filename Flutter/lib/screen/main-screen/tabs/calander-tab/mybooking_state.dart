
import '../../../../model/booking_model.dart';

abstract class MyBookingState {}

class MyBookingInitial extends MyBookingState {}

class MyBookingLoading extends MyBookingState {}

class MyBookingLoaded extends MyBookingState {
  final List<BookingModel> bookings;
  MyBookingLoaded(this.bookings);
}

class MyBookingError extends MyBookingState {
  final String message;
  MyBookingError(this.message);
}