import 'package:flutter/material.dart';
import 'package:flutter_application_1/cubit/car_details_cubit.dart';
import 'package:flutter_application_1/widgets/spec_item.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/car.dart';
import '../cubit/booking_cubit.dart';
import '../repositories/firestore_booking_repository.dart';
import 'booking_screen.dart';
class CarDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> car;

  const CarDetailsScreen({super.key, required this.car});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CarDetailsCubit(car),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F5FF),
        body: BlocBuilder<CarDetailsCubit, CarDetailsState>(
          builder: (context, state) {
            final car = state.car;
            final List images = car['images'] ?? [];
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(24),
                          ),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.vertical(
                                bottom: Radius.circular(24),
                              ),
                            ),
                            child: SafeArea(
                              bottom: false,
                              child: Stack(
                                children: [
                                  Image.asset(
                                    car['image'].toString(),
                                    width: double.infinity,
                                    height: 240,
                                    fit: BoxFit.contain,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            const SizedBox(
                                              height: 240,
                                              child: Center(
                                                child: Icon(
                                                  Icons.directions_car,
                                                  size: 80,
                                                ),
                                              ),
                                            ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.arrow_back),
                                    onPressed: () => Navigator.pop(context),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (state.isLoading)
                                const Center(
                                  child: CircularProgressIndicator(
                                    color: Color(0xFF5420A8),
                                  ),
                                ),
                              if (state.errorMessage.isNotEmpty)
                                Text(
                                  'Could not load more details',
                                  style: const TextStyle(color: Colors.red),
                                ),
                              Text(
                                car['name'].toString(),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 10),

                              Row(
                                children: [
                                  const Icon(
                                    Icons.star,
                                    color: Colors.amber,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    car['rating'].toString(),
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${car['price']} EGP / day',
                                style: const TextStyle(
                                  fontSize: 22,
                                  color: Color(0xFF5420A8),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 25),

                              const Text(
                                'Specifications',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 15),

                              Row(
                                children: [
                                  Expanded(
                                    child: SpecItem(
                                      icon: Icons.directions_car,
                                      text: car['category'].toString(),
                                    ),
                                  ),
                                  Expanded(
                                    child: SpecItem(
                                      icon: Icons.event_seat,
                                      text: car['seats'] != null
                                          ? '${car['seats']} Seats'
                                          : '-',
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 15),

                              Row(
                                children: [
                                  Expanded(
                                    child: SpecItem(
                                      icon: Icons.local_gas_station,
                                      text: car['fuel'] != null
                                          ? 'Fuel: ${car['fuel']}'
                                          : '-',
                                    ),
                                  ),
                                  Expanded(
                                    child: SpecItem(
                                      icon: Icons.ac_unit,
                                      text: car['ac'] == true
                                          ? 'AC'
                                          : car['ac'] == false
                                          ? 'No AC'
                                          : '-',
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 25),

                              const Text(
                                'Description',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 10),

                              Text(
                                (car['description'] ?? '').toString(),
                                style: const TextStyle(fontSize: 15),
                              ),

                              if (images.isNotEmpty)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 20),

                                    SizedBox(
                                      height: 180,
                                      child: ListView.builder(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: images.length,
                                        itemBuilder: (context, index) {
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              right: 10,
                                            ),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              child: Image.asset(
                                                images[index]
                                                    .toString()
                                                    .replaceAll('"', ''),
                                                width: 260,
                                                height: 180,
                                                fit: BoxFit.cover,
                                                errorBuilder:
                                                    (
                                                      context,
                                                      error,
                                                      stackTrace,
                                                    ) => Container(
                                                      width: 260,
                                                      height: 180,
                                                      color:
                                                          Colors.grey.shade200,
                                                      child: const Icon(
                                                        Icons.directions_car,
                                                        color: Colors.grey,
                                                        size: 50,
                                                      ),
                                                    ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5420A8),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: car['available'] == true
                            ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BlocProvider(
                                create: (context) => BookingCubit(
                                  FirestoreBookingRepository(),
                                )..start(Car.fromHomeMap(car)),
                                child: const BookingScreen(),
                              ),
                            ),
                          );
                        }
                            : null,
                        child: const Text(
                          'Book Now',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
