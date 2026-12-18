import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../models/booking.dart';

class CarThumb extends StatelessWidget {
  const CarThumb({super.key, required this.imageUrl, this.width = 90, this.height = 64});
  final String imageUrl;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: width,
      height: height,
      color: AppColors.soft,
      child: const Icon(Icons.directions_car_filled, color: AppColors.primary, size: 32),
    );
    Widget image;
    if (imageUrl.isEmpty) {
      image = fallback;
    } else if (imageUrl.startsWith('http')) {
      image = Image.network(imageUrl,
          width: width, height: height, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback);
    } else {
      image = Image.asset(imageUrl,
          width: width, height: height, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback);
    }
    return ClipRRect(borderRadius: BorderRadius.circular(12), child: image);
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});
  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      BookingStatus.confirmed => ('Confirmed', AppColors.green),
      BookingStatus.pending => ('Pending', AppColors.orange),
      BookingStatus.cancelled => ('Cancelled', AppColors.red),
      BookingStatus.completed => ('Completed', AppColors.muted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child, this.color = Colors.white});
  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: Color(0x143A2A8C), blurRadius: 10, offset: Offset(0, 3)),
          ],
        ),
        child: child,
      );
}
