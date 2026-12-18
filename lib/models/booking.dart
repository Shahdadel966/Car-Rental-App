import 'package:equatable/equatable.dart';
import '../core/formatters.dart';

enum BookingStatus { pending, confirmed, cancelled, completed }

class Booking extends Equatable {
  final String? id;
  final String userId;
  final String carId;
  final String carName;
  final String carImage;
  final double pricePerDay;
  final DateTime pickUpDate;
  final DateTime returnDate;
  final double totalPrice;
  final BookingStatus status;

  const Booking({
    this.id,
    required this.userId,
    required this.carId,
    required this.carName,
    required this.carImage,
    required this.pricePerDay,
    required this.pickUpDate,
    required this.returnDate,
    required this.totalPrice,
    required this.status,
  });

  @override
  List<Object?> get props => [id, userId, carId, carName, carImage, pricePerDay, pickUpDate, returnDate, totalPrice, status];

  static int daysBetween(DateTime a, DateTime b) =>
      DateTime.utc(b.year, b.month, b.day)
          .difference(DateTime.utc(a.year, a.month, a.day))
          .inDays;

  static double calculateTotal(double pricePerDay, DateTime a, DateTime b) {
    final days = daysBetween(a, b);
    return days <= 0 ? 0 : pricePerDay * days;
  }

  int get days => daysBetween(pickUpDate, returnDate);

  bool get isActive =>
      status == BookingStatus.pending || status == BookingStatus.confirmed;

  /// قادم = لسه نشط وتاريخ الإرجاع ما عداش.
  bool get isUpcoming => isActive && !returnDate.isBefore(dateOnly(DateTime.now()));

  /// الحالة اللي بتتعرض للمستخدم (حجز مؤكد وعدّى تاريخه = Completed).
  BookingStatus get displayStatus =>
      (isActive && !isUpcoming) ? BookingStatus.completed : status;

  /// هل الحجز ده بيتعارض مع الفترة دي؟ (يوم الإرجاع بيتحسب فاضي)
  bool overlaps(DateTime start, DateTime end) =>
      isActive && pickUpDate.isBefore(end) && start.isBefore(returnDate);

  Booking copyWith({String? id, BookingStatus? status}) => Booking(
    id: id ?? this.id,
    userId: userId,
    carId: carId,
    carName: carName,
    carImage: carImage,
    pricePerDay: pricePerDay,
    pickUpDate: pickUpDate,
    returnDate: returnDate,
    totalPrice: totalPrice,
    status: status ?? this.status,
  );

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'carId': carId,
    'carName': carName,
    'carImage': carImage,
    'pricePerDay': pricePerDay,
    'pickUpDate': pickUpDate.millisecondsSinceEpoch,
    'returnDate': returnDate.millisecondsSinceEpoch,
    'totalPrice': totalPrice,
    'status': status.name,
  };

  factory Booking.fromMap(Map<String, dynamic> m, String id) => Booking(
    id: id,
    userId: m['userId'] ?? '',
    carId: m['carId'] ?? '',
    carName: m['carName'] ?? '',
    carImage: m['carImage'] ?? '',
    pricePerDay: (m['pricePerDay'] ?? 0).toDouble(),
    pickUpDate: DateTime.fromMillisecondsSinceEpoch(m['pickUpDate']),
    returnDate: DateTime.fromMillisecondsSinceEpoch(m['returnDate']),
    totalPrice: (m['totalPrice'] ?? 0).toDouble(),
    // نفس فكرة تمرين الـ enum: لو النص غلط نرجّع pending
    status: BookingStatus.values.firstWhere(
          (s) => s.name == m['status'],
      orElse: () => BookingStatus.pending,
    ),
  );
}