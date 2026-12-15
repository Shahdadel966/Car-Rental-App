import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CarDetailsCubit extends Cubit<CarDetailsState> {
  CarDetailsCubit(Map<String, dynamic> car) : super(CarDetailsState(car: car)) {
    getCarDetails();
  }

  Future<void> getCarDetails() async {
    final id = state.car['id'].toString();

    emit(state.copyWith(isLoading: true, errorMessage: ''));

    try {
      final doc = await FirebaseFirestore.instance
          .collection('cars')
          .doc(id)
          .get();

      final data = doc.data() ?? {};

      final car = Map<String, dynamic>.from(state.car);
      car['seats'] = data['seats'];
      car['fuel'] = data['fuel'];
      car['ac'] = data['ac'];
      car['description'] = data['description'] ?? '';
      car['images'] = data['images'] ?? [];

      emit(state.copyWith(car: car, isLoading: false));
    } catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: error.toString()));
    }
  }
}

class CarDetailsState {
  final Map<String, dynamic> car;
  final bool isLoading;
  final String errorMessage;

  CarDetailsState({
    required this.car,
    this.isLoading = false,
    this.errorMessage = '',
  });

  CarDetailsState copyWith({
    Map<String, dynamic>? car,
    bool? isLoading,
    String? errorMessage,
  }) {
    return CarDetailsState(
      car: car ?? this.car,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
