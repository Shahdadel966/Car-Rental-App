import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking.dart';
import 'booking_repository.dart';

class FirestoreBookingRepository implements BookingRepository {
  final CollectionReference<Map<String, dynamic>> _col =
      FirebaseFirestore.instance.collection('bookings');

  @override
  Future<List<Booking>> getUserBookings(String userId) async {
    final snap = await _col.where('userId', isEqualTo: userId).get();
    final list = snap.docs.map((d) => Booking.fromMap(d.data(), d.id)).toList();
    list.sort((a, b) => b.pickUpDate.compareTo(a.pickUpDate));
    return list;
  }

  @override
  Future<Booking> createBooking(Booking booking) async {
    final ref = await _col.add(booking.toMap());
    return booking.copyWith(id: ref.id);
  }

  @override
  Future<void> updateStatus(String bookingId, BookingStatus status) =>
      _col.doc(bookingId).update({'status': status.name});

  @override
  Future<bool> isCarAvailable(String carId, DateTime start, DateTime end) async {
    final snap = await _col.where('carId', isEqualTo: carId).get();
    return !snap.docs
        .map((d) => Booking.fromMap(d.data(), d.id))
        .any((b) => b.overlaps(start, end));
  }
}
