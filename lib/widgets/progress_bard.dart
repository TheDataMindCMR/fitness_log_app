import 'package:flutter/material.dart';

class ProgressBar extends StatelessWidget {
  final double progress;

  const ProgressBar({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final color = progress >= 0.7 ? Colors.green : Colors.indigo;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${(progress * 100).toStringAsFixed(0)} %'),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress.clamp(0, 1),
          minHeight: 10,
          color: color,
          backgroundColor: Colors.grey.shade300,
        ),
      ],
    );
  }
}