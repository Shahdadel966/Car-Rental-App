import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../cubit/booking_cubit.dart';
import '../widgets/common.dart';
import 'booking_confirmed_screen.dart';

class BookingScreen extends StatelessWidget {
  const BookingScreen({super.key});

  Future<void> _pickDate(BuildContext context, {required bool isPickUp}) async {
    final cubit = context.read<BookingCubit>();
    final s = cubit.state;
    final first = isPickUp
        ? dateOnly(DateTime.now())
        : DateTime(s.pickUpDate!.year, s.pickUpDate!.month, s.pickUpDate!.day + 1);
    var initial = isPickUp ? s.pickUpDate! : s.returnDate!;
    if (initial.isBefore(first)) initial = first;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;
    if (isPickUp) {
      cubit.setPickUpDate(picked);
    } else {
      cubit.setReturnDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: buildTheme(),
      child: BlocConsumer<BookingCubit, BookingState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, s) {
        if (s.status == SubmitStatus.success) {
          Navigator.of(context).pushReplacement(MaterialPageRoute(
              builder: (_) => BookingConfirmedScreen(booking: s.confirmed!)));
        } else if (s.status == SubmitStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(s.error ?? 'Something went wrong')));
        }
      },
      builder: (context, p) {
      final car = p.car!;
      return Scaffold(
        appBar: AppBar(title: const Text('Booking')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SoftCard(
                          child: Row(children: [
                            CarThumb(imageUrl: car.imageUrl),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(car.name,
                                      style: const TextStyle(
                                          fontSize: 16, fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 6),
                                  Text('${fmtMoney(car.pricePerDay)} / day',
                                      style: const TextStyle(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w700)),
                                ],
                              ),
                            ),
                          ]),
                        ),
                        const SizedBox(height: 22),
                        const Text('Select Dates',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        Row(children: [
                          Expanded(
                            child: _DateBox(
                              label: 'Pick-up Date',
                              date: p.pickUpDate!,
                              onTap: () => _pickDate(context, isPickUp: true),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _DateBox(
                              label: 'Return Date',
                              date: p.returnDate!,
                              onTap: () => _pickDate(context, isPickUp: false),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 14),
                        SoftCard(
                          color: AppColors.soft,
                          child: Center(
                            child: Text(
                              'Rental Duration: ${p.days} ${p.days == 1 ? 'day' : 'days'}',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        SoftCard(
                          color: AppColors.soft,
                          child: Column(children: [
                            const Text('Total Price',
                                style: TextStyle(fontSize: 18, color: AppColors.muted)),
                            const SizedBox(height: 6),
                            Text(fmtMoney(p.total),
                                style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary)),
                          ]),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: (p.canConfirm && p.status != SubmitStatus.submitting)
                      ? () => context.read<BookingCubit>().confirm()
                      : null,
                  child: p.status == SubmitStatus.submitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                      : const Text('Confirm Booking'),
                ),
              ],
            ),
          ),
        ),
      );
      },
    ),
    );
  }
}

class _DateBox extends StatelessWidget {
  const _DateBox({required this.label, required this.date, required this.onTap});
  final String label;
  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.soft),
          ),
          child: Row(children: [
            const Icon(Icons.calendar_month, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                  const SizedBox(height: 2),
                  Text(fmtDate(date),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ]),
        ),
      );
}
