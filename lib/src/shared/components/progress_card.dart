import 'package:flutter/material.dart';

import 'app_card.dart';

class ProgressCard extends StatelessWidget {
  const ProgressCard({
    required this.title,
    required this.progress,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final normalizedProgress = progress.clamp(0, 1).toDouble();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!, style: theme.textTheme.bodyMedium),
          ],
          const SizedBox(height: 12),
          LinearProgressIndicator(value: normalizedProgress),
        ],
      ),
    );
  }
}
