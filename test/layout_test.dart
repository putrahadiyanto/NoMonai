import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

void main() {
  for (final config in const [
    (Size(320, 568), 1.0, 'compact 320'),
    (Size(320, 568), 1.3, 'compact 320 at 1.3x'),
    (Size(360, 640), 1.3, 'phone 360 at 1.3x'),
    (Size(390, 844), 1.3, 'reference 390 at 1.3x'),
  ]) {
    final (size, textScale, label) = config;
    testWidgets('shell and placeholders do not overflow on $label', (
      tester,
    ) async {
      await pumpNoMonai(tester, size: size, textScale: textScale);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const ValueKey('center-fab')));
      await tester.pumpAndSettle();
      expect(find.text('Expense'), findsOneWidget);
      expect(find.text('Income'), findsOneWidget);
      expect(find.text('Transfer'), findsOneWidget);
      expect(find.text('Debt'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tapAt(const Offset(12, 90));
      await tester.pumpAndSettle();

      final router = routerOf(tester);
      router.push('/add-transaction?type=debt&direction=receivable');
      await tester.pumpAndSettle();
      expect(find.byKey(addTransactionKey), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
