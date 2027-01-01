import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_body.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: const PlaceholderBody(label: 'No transactions yet'),
    );
  }
}
