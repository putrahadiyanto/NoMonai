import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';

/// Minimal centered body used by M0 route placeholders.
class PlaceholderBody extends StatelessWidget {
  const PlaceholderBody({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}
