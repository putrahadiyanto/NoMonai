import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_body.dart';

class DebtsScreen extends StatelessWidget {
  const DebtsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Debts')),
      body: const PlaceholderBody(label: 'No one owes you'),
    );
  }
}
