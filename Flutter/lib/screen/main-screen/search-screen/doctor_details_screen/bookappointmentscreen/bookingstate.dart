import 'package:equatable/equatable.dart';
import '../../../../../data/booking_repo/booking_repo.dart';

abstract class BookingState extends Equatable {
  @override
  List<Object?> get props => [];
}

class BookingInitial extends BookingState {}

class BookingLoading extends BookingState {}

class BookingSuccess extends BookingState {}

class BookingError extends BookingState {
  final String message;
  BookingError(this.message);
  @override
  List<Object?> get props => [message];
}

/// Emitted after fetching non-available slots from the API
class BookingUnavailableLoaded extends BookingState {
  final List<UnavailableSlot> unavailableSlots;
  BookingUnavailableLoaded(this.unavailableSlots);
  @override
  List<Object?> get props => [unavailableSlots];
}