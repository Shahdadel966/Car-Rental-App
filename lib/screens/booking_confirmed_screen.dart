import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../models/booking.dart';
import '../widgets/common.dart';
import 'my_bookings_screen.dart';

class BookingConfirmedScreen extends StatelessWidget {
  const BookingConfirmedScreen({super.key, required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: buildTheme(),
      child: Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 90,
                height: 90,
                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 54),
              ),
              const SizedBox(height: 20),
              const Text('Booking Confirmed!',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text('Your reservation has been\nsuccessfully confirmed.',
                  textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted)),
              const SizedBox(height: 24),
              SoftCard(
                child: Row(children: [
                  CarThumb(imageUrl: booking.carImage),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(booking.carName,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        const SizedBox(height: 4),
                        Text(fmtRange(booking.pickUpDate, booking.returnDate),
                            style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                        const SizedBox(height: 4),
                        Text('Total: ${fmtMoney(booking.totalPrice)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, color: AppColors.primary)),
                      ],
                    ),
                  ),
                ]),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const MyBookingsScreen())),
                child: const Text('View My Bookings'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                child: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
    ));
  }
}
