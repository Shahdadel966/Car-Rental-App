import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/app_config.dart';
import '../core/formatters.dart';
import '../models/booking.dart';
import '../models/car.dart';
import '../repositories/booking_repository.dart';
import '../services/notification_service.dart';

enum SubmitStatus { idle, submitting, success, failure }

class BookingState extends Equatable {
  final Car? car;
  final DateTime? pickUpDate;
  final DateTime? returnDate;
  final SubmitStatus status;
  final String? error;
  final Booking? confirmed;

  const BookingState({
    this.car,
    this.pickUpDate,
    this.returnDate,
    this.status = SubmitStatus.idle,
    this.error,
    this.confirmed,
  });

  int get days => (pickUpDate == null || returnDate == null)
      ? 0
      : Booking.daysBetween(pickUpDate!, returnDate!);

  double get total => (car == null || days <= 0)
      ? 0
      : Booking.calculateTotal(car!.pricePerDay, pickUpDate!, returnDate!);

  bool get canConfirm => car != null && days > 0;

  /// error بيتصفّر تلقائيًا مع كل copyWith إلا لو اتبعت صراحةً.
  BookingState copyWith({
    DateTime? pickUpDate,
    DateTime? returnDate,
    SubmitStatus? status,
    String? error,
    Booking? confirmed,
  }) =>
      BookingState(
        car: car,
        pickUpDate: pickUpDate ?? this.pickUpDate,
        returnDate: returnDate ?? this.returnDate,
        status: status ?? this.status,
        error: error,
        confirmed: confirmed ?? this.confirmed,
      );

  @override
  List<Object?> get props => [car, pickUpDate, returnDate, status, error, confirmed];
}

class BookingCubit extends Cubit<BookingState> {
  BookingCubit(this._repo, {NotificationService? notifications})
      : _notifications = notifications ?? NotificationService.instance,
        super(const BookingState());
  final BookingRepository _repo;
  final NotificationService _notifications;

  DateTime _nextDay(DateTime d) => DateTime(d.year, d.month, d.day + 1);

  void start(Car car) {
    final today = dateOnly(DateTime.now());
    emit(BookingState(car: car, pickUpDate: today, returnDate: _nextDay(today)));
  }

  void setPickUpDate(DateTime d) {
    final pick = dateOnly(d);
    var ret = state.returnDate;
    if (ret == null || !ret.isAfter(pick)) ret = _nextDay(pick);
    emit(state.copyWith(pickUpDate: pick, returnDate: ret, status: SubmitStatus.idle));
  }

  void setReturnDate(DateTime d) {
    emit(state.copyWith(returnDate: dateOnly(d), status: SubmitStatus.idle));
  }

  Future<void> confirm() async {
    if (!state.canConfirm ||
        state.status == SubmitStatus.submitting) return;

    emit(state.copyWith(status: SubmitStatus.submitting));

    try {
      final car = state.car!;

      final free = await _repo.isCarAvailable(
        car.id,
        state.pickUpDate!,
        state.returnDate!,
      );

      if (!free) {
        emit(state.copyWith(
          status: SubmitStatus.failure,
          error: 'This car is already booked for the selected dates.',
        ));
        return;
      }

      final created = await _repo.createBooking(Booking(
        userId: AppConfig.currentUserId,
        carId: car.id,
        carName: car.name,
        carImage: car.imageUrl,
        pricePerDay: car.pricePerDay,
        pickUpDate: state.pickUpDate!,
        returnDate: state.returnDate!,
        totalPrice: state.total,
        status: BookingStatus.confirmed,
      ));

      emit(state.copyWith(
        status: SubmitStatus.success,
        confirmed: created,
      ));

      await _notifications.saveBookingNotification(created);

      await _notifications.showBookingConfirmed(created);

    } catch (e) {
      emit(state.copyWith(
        status: SubmitStatus.failure,
        error: 'Could not complete the booking. Please try again.',
      ));
    }
  }

}
