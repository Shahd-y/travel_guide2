import 'package:flutter/material.dart';

class TicketCounter extends StatelessWidget {
  final int count;
  final int max;
  final Color color;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const TicketCounter({
    super.key,
    required this.count,
    required this.max,
    required this.color,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.remove_circle_outline),
          color: color,
          onPressed: count > 1 ? onDecrement : null,
        ),
        Text(
          count.toString(),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          color: color,
          onPressed: count < max ? onIncrement : null,
        ),
      ],
    );
  }
}