import 'package:flutter/material.dart';

class StressIndicator extends StatelessWidget {
  const StressIndicator({required this.percentage, super.key});

  final int percentage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = (percentage.clamp(0, 100)) / 100;

    return Semantics(
      label: 'Nivel de estres $percentage por ciento',
      child: CircularProgressIndicator(
        value: progress,
        strokeWidth: 8,
        backgroundColor: theme.colorScheme.surface,
      ),
    );
  }
}
