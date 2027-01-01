import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/placeholder_body.dart';

class AddTransactionScreen extends StatelessWidget {
  const AddTransactionScreen({
    super.key,
    this.type,
    this.editId,
    this.direction,
  });

  final String? type;
  final String? editId;
  final String? direction;

  static const Set<String> _validTypes = <String>{
    'expense',
    'income',
    'transfer',
    'debt',
  };

  static const Set<String> _validDirections = <String>{'receivable', 'payable'};

  String get _resolvedType {
    final raw = type?.trim().toLowerCase();
    if (raw != null && _validTypes.contains(raw)) {
      return raw;
    }
    return 'expense';
  }

  String get _typeLabel {
    return switch (_resolvedType) {
      'expense' => 'Expense',
      'income' => 'Income',
      'transfer' => 'Transfer',
      'debt' => 'Debt',
      _ => 'Expense',
    };
  }

  String? get _resolvedDirection {
    final raw = direction?.trim().toLowerCase();
    if (_resolvedType == 'debt' &&
        raw != null &&
        _validDirections.contains(raw)) {
      return raw;
    }
    return null;
  }

  bool get _isEditing => editId?.trim().isNotEmpty ?? false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leadingWidth: 88,
        leading: TextButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
          child: const Text('Cancel'),
        ),
        title: Text(_isEditing ? 'Edit transaction' : 'Add transaction'),
      ),
      body: PlaceholderBody(
        label: _resolvedDirection == null
            ? _typeLabel
            : '$_typeLabel · ${_resolvedDirection == 'receivable' ? 'Owed to Me' : 'I Owe'}',
      ),
    );
  }
}
