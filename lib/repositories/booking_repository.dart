import '../models/booking.dart';

abstract class BookingRepository {
  Future<List<Booking>> getUserBookings(String userId);
  Future<Booking> createBooking(Booking booking);
  Future<void> updateStatus(String bookingId, BookingStatus status);
  Future<bool> isCarAvailable(String carId, DateTime start, DateTime end);
}
