import 'package:flutter/material.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  final Color purple = const Color(0xFF5420A8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4EFFD),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4EFFD),
        elevation: 0,
        title: const Text('Help & Support'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Frequently Asked Questions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          // كل سؤال بيتفتح ويتقفل (ExpansionTile)
          question('How do I book a car?',
              'Choose a car from the home screen, open its details, pick the pick-up and return dates, then confirm your booking.'),
          question('How is the total price calculated?',
              'The total price is the daily price multiplied by the number of rental days.'),
          question('Can I cancel my booking?',
              'Yes. Open My Bookings and cancel any booking that is still pending.'),
          question('How can I search for a car?',
              'Use the search bar on the home screen, or use the filters to choose a price range or a car type.'),

          const SizedBox(height: 20),
          const Text(
            'Contact Us',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          Card(
            color: Colors.white,
            elevation: 0,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.email_outlined, color: purple),
                  title: const Text('support@driveeasy.com'),
                ),
                ListTile(
                  leading: Icon(Icons.phone_outlined, color: purple),
                  title: const Text('+20 100 000 0000'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget question(String title, String answer) {
    return Card(
      color: Colors.white,
      elevation: 0,
      child: ExpansionTile(
        title: Text(title),
        shape: const Border(),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedAlignment: Alignment.centerLeft,
        children: [Text(answer)],
      ),
    );
  }
}
