
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CarCubit extends Cubit<CarState> {
  CarCubit() : super(CarState()) {
    getCars();
  }

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? carsSubscription;

  void getCars() {
    emit(state.copyWith(isLoading: true, errorMessage: ''));

    carsSubscription = FirebaseFirestore.instance
        .collection('cars')
        .snapshots()
        .listen(
      (snapshot) {
        final cars = snapshot.docs.map((doc) {
          final data = doc.data();

          return {
            'id': doc.id,
            'name': data['name']?.toString() ?? '',
            'price': data['price'] ?? 0,
            'category': data['category']?.toString() ?? '',
            'image': data['image']?.toString() ?? '',
            'rating': data['rating'] ?? 0.0,
            'available': data['available'] ?? false,
          };
        }).toList();

        emit(state.copyWith(
          allCars: cars,
          cars: _filterCars(
            cars,
            state.searchText,
            state.selectedCategory,
          ),
          isLoading: false,
          errorMessage: '',
        ));
      },
      onError: (error) {
        emit(state.copyWith(
          isLoading: false,
          errorMessage: error.toString(),
        ));
      },
    );
  }

  void searchCars(String query) {
    emit(state.copyWith(
      searchText: query,
      cars: _filterCars(
        state.allCars,
        query,
        state.selectedCategory,
      ),
    ));
  }

  void selectCategory(String category) {
    final newCategory =
        state.selectedCategory == category ? '' : category;

    emit(state.copyWith(
      selectedCategory: newCategory,
      cars: _filterCars(
        state.allCars,
        state.searchText,
        newCategory,
      ),
    ));
  }

  List<Map<String, dynamic>> _filterCars(
    List<Map<String, dynamic>> allCars,
    String query,
    String category,
  ) {
    final searchQuery = query.trim();
    final maxPrice = int.tryParse(searchQuery);

    return allCars.where((car) {
      final matchesCategory =
          category.isEmpty || car['category'] == category;

      if (!matchesCategory) return false;

      if (maxPrice != null) {
        final price = (car['price'] as num).toDouble();
        return price <= maxPrice;
      }

      return car['name']
          .toString()
          .toLowerCase()
          .contains(searchQuery.toLowerCase());
    }).toList();
  }

  @override
  Future<void> close() {
    carsSubscription?.cancel();
    return super.close();
  }
}

class CarState {
  final List<Map<String, dynamic>> allCars;
  final List<Map<String, dynamic>> cars;
  final String searchText;
  final String selectedCategory;
  final bool isLoading;
  final String errorMessage;

  CarState({
    this.allCars = const [],
    this.cars = const [],
    this.searchText = '',
    this.selectedCategory = '',
    this.isLoading = false,
    this.errorMessage = '',
  });

  CarState copyWith({
    List<Map<String, dynamic>>? allCars,
    List<Map<String, dynamic>>? cars,
    String? searchText,
    String? selectedCategory,
    bool? isLoading,
    String? errorMessage,
  }) {
    return CarState(
      allCars: allCars ?? this.allCars,
      cars: cars ?? this.cars,
      searchText: searchText ?? this.searchText,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
