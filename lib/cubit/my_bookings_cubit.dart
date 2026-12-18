
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/notification_service.dart';
import '../core/app_config.dart';
import '../models/booking.dart';
import '../repositories/booking_repository.dart';

enum LoadStatus {
  initial,
  loading,
  loaded,
  failure,
}

class MyBookingsState extends Equatable {
  final LoadStatus status;
  final List<Booking> bookings;

  const MyBookingsState({
    this.status = LoadStatus.initial,
    this.bookings = const [],
  });

  List<Booking> get upcoming =>
      bookings.where((b) => b.isUpcoming).toList()
        ..sort((a, b) => a.pickUpDate.compareTo(b.pickUpDate));

   
  List<Booking> get past =>
      bookings.where((b) => !b.isUpcoming).toList()
        ..sort((a, b) => b.pickUpDate.compareTo(a.pickUpDate));

  MyBookingsState copyWith({
    LoadStatus? status,
    List<Booking>? bookings,
  }) {
    return MyBookingsState(
      status: status ?? this.status,
      bookings: bookings ?? this.bookings,
    );
  }

  @override
  List<Object?> get props => [status, bookings];
}

class MyBookingsCubit extends Cubit<MyBookingsState> {
  MyBookingsCubit(this._repo)
      : super(const MyBookingsState());

  final BookingRepository _repo;

    
  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));

    try {
      final list = await _repo.getUserBookings(
        AppConfig.currentUserId,
      );

      emit(state.copyWith(
        status: LoadStatus.loaded,
        bookings: list,
      ));
    } catch (e) {
      emit(state.copyWith(status: LoadStatus.failure));
    }
  }

  Future<bool> cancel(Booking booking) async {
    try {
      await _repo.updateStatus(
        booking.id!,
        BookingStatus.cancelled,
      );

      emit(state.copyWith(
        bookings: state.bookings.map((b) {
          return b.id == booking.id
              ? b.copyWith(status: BookingStatus.cancelled)
              : b;
        }).toList(),
      ));

      await NotificationService.instance
          .saveBookingCancelledNotification(booking);

      await NotificationService.instance
          .showBookingCancelled(booking);

      return true;
    } catch (e) {
      return false;
    }
  }}
