import 'package:flutter/material.dart';

class SpecItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const SpecItem({
    super.key,
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF5420A8)),
        const SizedBox(width: 8),
        Flexible(child: Text(text)),
      ],
    );
  }
}