import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import '../../cubit/my_bookings_cubit.dart';
import '../../models/booking.dart';
import '../../repositories/firestore_booking_repository.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MyBookingsCubit(
        FirestoreBookingRepository(),
      )..load(),
      child: const _MyBookingsView(),
    );
  }
}

class _MyBookingsView extends StatefulWidget {
  const _MyBookingsView();

  @override
  State<_MyBookingsView> createState() => _MyBookingsViewState();
}

class _MyBookingsViewState extends State<_MyBookingsView> {
  final Color purple = const Color(0xFF5420A8);
  final Color background = const Color(0xFFF8F5FF);

  int selectedTab = 0;

  // Format Date
  String formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  // Convert enum status to readable text
  String getStatusText(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.cancelled:
        return 'Cancelled';
      case BookingStatus.completed:
        return 'Completed';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      // App Bar
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Color(0xFF5420A8),
            size: 20,
          ),
        ),
        title: Text(
          'My Bookings',
          style: TextStyle(
            color: purple,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // Body
      body: BlocBuilder<MyBookingsCubit, MyBookingsState>(
        builder: (context, state) {
          // Loading
          if (state.status == LoadStatus.loading ||
              state.status == LoadStatus.initial) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Error
          if (state.status == LoadStatus.failure) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.red,
                    size: 45,
                  ),
                  const SizedBox(height: 12),
                  const Text('Could not load bookings'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      context.read<MyBookingsCubit>().load();
                    },
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            );
          }

          // Get bookings based on selected tab
          final filteredBookings = selectedTab == 0
              ? state.upcoming
              : state.past;

          return Column(
            children: [
              const SizedBox(height: 18),

              // Upcoming and Past Tabs
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDE6F8),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      buildTab('Upcoming', 0),
                      buildTab('Past', 1),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Booking count
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Text(
                      '${filteredBookings.length} Bookings',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF29213D),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Booking List
              Expanded(
                child: filteredBookings.isEmpty
                    ? buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 5,
                        ),
                        itemCount: filteredBookings.length,
                        itemBuilder: (context, index) {
                          return buildBookingCard(
                            filteredBookings[index],
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),

      // Bottom Navigation
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        selectedItemColor: purple,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
        onTap: (index) {
          if (index == 0) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => const HomeScreen(),
              ),
                  (route) => false,
            );
          } else if (index == 2) {
            Navigator.pop(context);
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ProfileScreen(),
              ),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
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
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // Tab Widget
  Widget buildTab(String title, int index) {
    bool isSelected = selectedTab == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedTab = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? purple : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black54,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Booking Card
  Widget buildBookingCard(Booking booking) {
    final status = getStatusText(booking.displayStatus);

    Color statusColor;
    Color statusBackground;

    if (status == 'Confirmed') {
      statusColor = Colors.green.shade700;
      statusBackground = Colors.green.shade50;
    } else if (status == 'Pending') {
      statusColor = Colors.orange.shade800;
      statusBackground = Colors.orange.shade50;
    } else if (status == 'Cancelled') {
      statusColor = Colors.red;
      statusBackground = Colors.red.shade50;
    } else {
      statusColor = Colors.blue.shade700;
      statusBackground = Colors.blue.shade50;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Car Information
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  booking.carImage,
                  width: 105,
                  height: 85,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 105,
                      height: 85,
                      color: const Color(0xFFEDE6F8),
                      child: Icon(
                        Icons.directions_car,
                        color: purple,
                        size: 40,
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.carName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF29213D),
                      ),
                    ),

                    const SizedBox(height: 7),

                    Row(
                      children: [
                        Icon(
                          Icons.calendar_month,
                          size: 14,
                          color: purple,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            '${formatDate(booking.pickUpDate)} - '
                            '${formatDate(booking.returnDate)}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 7),

                    Text(
                      '\$${booking.totalPrice.toStringAsFixed(0)}',
                      style: TextStyle(
                        color: purple,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 5),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusBackground,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    showBookingDetails(booking);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: purple,
                    side: BorderSide(color: purple),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: const Text(
                    'View Details',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              if (booking.isActive && booking.isUpcoming)
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      confirmCancellation(booking);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    child: const Text(
                      'Cancel Booking',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // Empty State
  Widget buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_month,
              size: 90,
              color: purple.withOpacity(0.5),
            ),

            const SizedBox(height: 20),

            const Text(
              'No Bookings Yet',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Color(0xFF29213D),
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Start exploring cars and make\nyour first booking!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black54,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 22),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 35,
                  vertical: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: const Text('Browse Cars'),
            ),
          ],
        ),
      ),
    );
  }

  // Booking Details Dialog
  void showBookingDetails(Booking booking) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Booking Details'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Car: ${booking.carName}'),
              const SizedBox(height: 10),
              Text('Pickup: ${formatDate(booking.pickUpDate)}'),
              const SizedBox(height: 10),
              Text('Return: ${formatDate(booking.returnDate)}'),
              const SizedBox(height: 10),
              Text(
                'Price per day: \$${booking.pricePerDay.toStringAsFixed(0)}',
              ),
              const SizedBox(height: 10),
              Text(
                'Total Price: \$${booking.totalPrice.toStringAsFixed(0)}',
              ),
              const SizedBox(height: 10),
              Text('Status: ${getStatusText(booking.displayStatus)}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Close',
                style: TextStyle(color: purple),
              ),
            ),
          ],
        );
      },
    );
  }

  // Cancel Booking Confirmation
  void confirmCancellation(Booking booking) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Cancel Booking?'),
          content: const Text(
            'Are you sure you want to cancel this booking?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);

                final success = await context
                    .read<MyBookingsCubit>()
                    .cancel(booking);

                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Booking cancelled successfully'
                          : 'Could not cancel booking. Please try again.',
                    ),
                  ),
                );
              },
              child: const Text(
                'Yes, Cancel',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }
}