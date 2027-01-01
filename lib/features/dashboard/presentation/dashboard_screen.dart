import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/placeholder_body.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            key: const ValueKey('home-settings-button'),
            tooltip: 'Settings',
            icon: const Icon(Symbols.settings, semanticLabel: 'Settings'),
            onPressed: () => context.push('/settings'),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: const PlaceholderBody(label: 'No transactions this month'),
    );
  }
}
