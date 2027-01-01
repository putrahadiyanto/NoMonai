import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/placeholder_body.dart';

class TransactionDetailsScreen extends StatelessWidget {
  const TransactionDetailsScreen({super.key, required this.transactionId});

  final String transactionId;

  @override
  Widget build(BuildContext context) {
    final hasId = transactionId.trim().isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Transaction details')),
      body: hasId
          ? const PlaceholderBody(label: 'Transaction details')
          : Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.pagePadding),
                    child: Text('Transaction not found'),
                  ),
                  TextButton(
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/');
                      }
                    },
                    child: const Text('Back'),
                  ),
                ],
              ),
            ),
    );
  }
}
