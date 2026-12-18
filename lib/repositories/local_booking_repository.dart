import '../models/booking.dart';
import 'booking_repository.dart';

class LocalBookingRepository implements BookingRepository {
  final List<Booking> _items = [];
  int _counter = 0;

  @override
  Future<List<Booking>> getUserBookings(String userId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _items.where((b) => b.userId == userId).toList();
  }

  @override
  Future<Booking> createBooking(Booking booking) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final saved = booking.copyWith(id: 'local_${++_counter}');
    _items.add(saved);
    return saved;
  }

  @override
  Future<void> updateStatus(String bookingId, BookingStatus status) async {
    final i = _items.indexWhere((b) => b.id == bookingId);
    if (i != -1) _items[i] = _items[i].copyWith(status: status);
  }

  @override
  Future<bool> isCarAvailable(String carId, DateTime start, DateTime end) async {
    return !_items.any((b) => b.carId == carId && b.overlaps(start, end));
  }
}
