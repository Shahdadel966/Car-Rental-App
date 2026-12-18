import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/profile_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/car_cubit.dart';
import '../widgets/car_card.dart';
import 'all_cars_screen.dart';
import 'car_details_screen.dart';
import 'my_bookings_screen.dart';
import 'notifications_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Color purple = const Color(0xFF5420A8);

  int selectedIndex = 0;

  final TextEditingController searchController =
      TextEditingController();

  final FocusNode searchFocusNode = FocusNode();

  @override
  void dispose() {
    searchController.dispose();
    searchFocusNode.dispose();
    super.dispose();
  }

  void openCarDetails(Map<String, dynamic> car) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CarDetailsScreen(car: car),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Car Rental',
          style: TextStyle(
            color: Color(0xFF5420A8),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationsScreen(),
                ),
              );
            },
            icon: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseAuth.instance.currentUser == null
                  ? null
                  : FirebaseFirestore.instance
                  .collection('users')
                  .doc(FirebaseAuth.instance.currentUser!.uid)
                  .collection('notifications')
                  .where('read', isEqualTo: false)
                  .snapshots(),
              builder: (context, snapshot) {
                final count = snapshot.data?.docs.length ?? 0;

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(
                      Icons.notifications_none,
                      color: Color(0xFF5420A8),
                      size: 28,
                    ),
                    if (count > 0)
                      Positioned(
                        right: -7,
                        top: -7,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            count > 99 ? '99+' : '$count',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: searchController,
                focusNode: searchFocusNode,
                onChanged: (value) {
                  context.read<CarCubit>().searchCars(value);
                },
                decoration: InputDecoration(
                  hintText: 'Search cars...',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF5420A8),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF5420A8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Drive Your Next Adventure',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Rent the perfect car today!',
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 15),

                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AllCarsScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF5420A8),
                      ),
                      child: const Text('Book Now'),
                    ),

                  ],
                ),
              ),

              const SizedBox(height: 25),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Popular Cars',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AllCarsScreen(),
                        ),
                      );
                    },
                    child: Text(
                      'See All →',
                      style: TextStyle(color: purple),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              BlocBuilder<CarCubit, CarState>(
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (state.errorMessage.isNotEmpty) {
                    return Text(
                      'Error: ${state.errorMessage}',
                      style: const TextStyle(color: Colors.red),
                    );
                  }

                  if (state.cars.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: Text('No cars found'),
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: state.cars.map((car) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 15),
                          child: CarCard(
                            name: car['name'].toString(),
                            price: '${car['price']} EGP / day',
                            image: car['image'].toString(),
                            rating: car['rating'].toString(),
                            onTap: () {
                              openCarDetails(
                                Map<String, dynamic>.from(car),
                              );
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 25),

              const Text(
                'Categories',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              BlocBuilder<CarCubit, CarState>(
                builder: (context, state) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      categoryItem(
                        Icons.directions_car,
                        'Sedan',
                        state.selectedCategory,
                      ),
                      categoryItem(
                        Icons.car_rental,
                        'SUV',
                        state.selectedCategory,
                      ),
                      categoryItem(
                        Icons.directions_car_filled,
                        'Luxury',
                        state.selectedCategory,
                      ),
                      categoryItem(
                        Icons.electric_car,
                        'Economy',
                        state.selectedCategory,
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        selectedItemColor: const Color(0xFF5420A8),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,

          onTap: (index) {
            if (index == 0) {
              setState(() {
                selectedIndex = 0;
              });
            } else if (index == 1) {
              setState(() {
                selectedIndex = 1;
              });

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MyBookingsScreen(),
                ),
              ).then((_) {
                if (mounted) {
                  setState(() {
                    selectedIndex = 0;
                  });
                }
              });
            } else if (index == 2) {
              setState(() {
                selectedIndex = 0;
              });

              FocusScope.of(context).requestFocus(searchFocusNode);
            } else if (index == 3) {
              setState(() {
                selectedIndex = 3;
              });

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              ).then((_) {
                if (mounted) {
                  setState(() {
                    selectedIndex = 0;
                  });
                }
              });
            }
          },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget categoryItem(
    IconData icon,
    String name,
    String selectedCategory,
  ) {
    final bool isSelected = selectedCategory == name;

    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () {
        context.read<CarCubit>().selectCategory(name);
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFF5420A8)
                  : const Color(0xFFE9DDFB),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              icon,
              color: isSelected
                  ? Colors.white
                  : const Color(0xFF5420A8),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            name,
            style: TextStyle(
              color: isSelected
                  ? const Color(0xFF5420A8)
                  : Colors.black,
              fontWeight:
                  isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
