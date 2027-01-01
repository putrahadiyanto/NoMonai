import 'dart:async';

import 'package:clock/clock.dart';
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
        title: const _LocalGreeting(),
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

class _LocalGreeting extends StatefulWidget {
  const _LocalGreeting();

  @override
  State<_LocalGreeting> createState() => _LocalGreetingState();
}

class _LocalGreetingState extends State<_LocalGreeting> {
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  late String _greeting;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    _updateGreeting();
  }

  void _refresh() => setState(_updateGreeting);

  void _updateGreeting() {
    final now = clock.now().toLocal();
    final (greeting, nextHour) = switch (now.hour) {
      < 12 => ('Good morning', 12),
      < 18 => ('Good afternoon', 18),
      _ => ('Good evening', 24),
    };
    final next = DateTime(now.year, now.month, now.day, nextHour);
    _timer?.cancel();
    _timer = Timer(next.difference(now), _refresh);
    _greeting = greeting;
  }

  @override
  Widget build(BuildContext context) => Text(_greeting);

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }
}
