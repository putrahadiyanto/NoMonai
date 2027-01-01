import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_body.dart';

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Accounts')),
      body: const PlaceholderBody(label: 'No accounts yet'),
    );
  }
}
