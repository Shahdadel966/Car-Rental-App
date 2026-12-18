import 'package:equatable/equatable.dart';

class Car extends Equatable {
  final String id;
  final String name;
  final double pricePerDay;

  final String imageUrl;

  const Car({
    required this.id,
    required this.name,
    required this.pricePerDay,
    this.imageUrl = '',
  });

  factory Car.fromHomeMap(Map<String, dynamic> m) => Car(
        id: m['id'].toString(),
        name: m['name']?.toString() ?? '',
        pricePerDay: (m['price'] as num?)?.toDouble() ?? 0,
        imageUrl: m['image']?.toString() ?? '',
      );

  @override
  List<Object?> get props => [id, name, pricePerDay, imageUrl];
}
