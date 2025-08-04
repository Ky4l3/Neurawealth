import 'package:flutter/material.dart';

class ProgressBar extends StatelessWidget {
  final int step;
  final int total;
  const ProgressBar({required this.step, required this.total, super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: LinearProgressIndicator(
          value: (step + 1) / total,
          backgroundColor: Colors.white.withValues(alpha: 0.2),
          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0F766E)),
          minHeight: 8,
        ),
      ),
    );
  }
}