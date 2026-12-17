import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  final Color purple = const Color(0xFF5420A8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4EFFD),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4EFFD),
        elevation: 0,
        title: const Text('About the App'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 10),
          Icon(Icons.directions_car, size: 80, color: purple),
          const SizedBox(height: 10),
          Center(
            child: Text(
              'DriveEasy',
              style: TextStyle(
                  fontSize: 26, fontWeight: FontWeight.bold, color: purple),
            ),
          ),
          const Center(child: Text('Rent • Drive • Enjoy')),
          const SizedBox(height: 4),
          const Center(child: Text('Version 1.0.0')),
          const SizedBox(height: 20),

          Card(
            color: Colors.white,
            elevation: 0,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'DriveEasy lets you browse the cars of our rental company, '
                'choose the right car, book it, and follow your bookings, '
                'all from one app instead of visiting the rental office.',
              ),
            ),
          ),
          const SizedBox(height: 10),

          Card(
            color: Colors.white,
            elevation: 0,
            child: Column(
              children: [
                feature(Icons.directions_car, 'Browse available cars'),
                feature(Icons.search, 'Search and filter by price or type'),
                feature(Icons.calendar_month, 'Book with automatic total price'),
                feature(Icons.list_alt, 'Track your bookings'),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget feature(IconData icon, String text) {
    return ListTile(
      leading: Icon(icon, color: purple),
      title: Text(text),
    );
  }
}
