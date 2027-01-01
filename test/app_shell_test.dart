import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nomonai/app/theme/app_colors.dart';

import 'test_app.dart';

void main() {
  testWidgets('local greeting changes while the Home tab keeps its label', (
    tester,
  ) async {
    var now = DateTime(2027, 1, 1, 11, 59, 59);
    await withClock(Clock(() => now), () async {
      await pumpNoMonai(tester);
      expect(find.widgetWithText(AppBar, 'Good morning'), findsOneWidget);
      now = DateTime(2027, 1, 1, 12);
      await tester.pump(const Duration(seconds: 1));
      expect(find.widgetWithText(AppBar, 'Good afternoon'), findsOneWidget);
      now = DateTime(2027, 1, 1, 18);
      await tester.pump(const Duration(hours: 6));
      expect(find.widgetWithText(AppBar, 'Good evening'), findsOneWidget);
      now = DateTime(2027, 1, 2);
      await tester.pump(const Duration(hours: 6));
      expect(find.widgetWithText(AppBar, 'Good morning'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
    });
  });

  testWidgets('starts on Home in light theme with four tabs and center FAB', (
    tester,
  ) async {
    await pumpNoMonai(tester);

    expect(find.byKey(homeKey), findsOneWidget);
    expect(find.text('No transactions this month'), findsOneWidget);
    expect(find.byKey(const ValueKey('nav-home')), findsOneWidget);
    expect(find.byKey(const ValueKey('nav-transactions')), findsOneWidget);
    expect(find.byKey(const ValueKey('nav-accounts')), findsOneWidget);
    expect(find.byKey(const ValueKey('nav-debts')), findsOneWidget);
    expect(find.byKey(const ValueKey('center-fab')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-settings-button')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switches tabs and preserves each branch state', (tester) async {
    await pumpNoMonai(tester);

    final homeElementBefore = tester.element(
      find.byKey(homeKey, skipOffstage: false),
    );

    await tester.tap(find.byKey(const ValueKey('nav-transactions')));
    await tester.pumpAndSettle();
    expect(find.byKey(transactionsKey), findsOneWidget);
    expect(find.byKey(homeKey), findsNothing);
    expect(
      tester.element(find.byKey(homeKey, skipOffstage: false)),
      same(homeElementBefore),
    );

    final transactionsElementBefore = tester.element(
      find.byKey(transactionsKey, skipOffstage: false),
    );
    await tester.tap(find.byKey(const ValueKey('nav-accounts')));
    await tester.pumpAndSettle();
    expect(find.byKey(accountsKey), findsOneWidget);
    expect(
      tester.element(find.byKey(transactionsKey, skipOffstage: false)),
      same(transactionsElementBefore),
    );

    await tester.tap(find.byKey(const ValueKey('nav-debts')));
    await tester.pumpAndSettle();
    expect(find.byKey(debtsKey), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nav-home')));
    await tester.pumpAndSettle();
    expect(find.byKey(homeKey), findsOneWidget);
    expect(
      tester.element(find.byKey(homeKey, skipOffstage: false)),
      same(homeElementBefore),
    );
  });

  testWidgets('Android Back returns non-Home roots to Home', (tester) async {
    await pumpNoMonai(tester);

    for (final key in const [
      ValueKey('nav-transactions'),
      ValueKey('nav-accounts'),
      ValueKey('nav-debts'),
    ]) {
      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
      expect(find.byKey(homeKey), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(homeKey), findsOneWidget);
    }
  });

  testWidgets('tapping outside quick actions keeps the original tab', (
    tester,
  ) async {
    await pumpNoMonai(tester);
    await tester.tap(find.byKey(const ValueKey('nav-accounts')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('center-fab')));
    await tester.pumpAndSettle();
    await tester.tapAt(
      tester.getCenter(find.byKey(const ValueKey('nav-debts'))),
    );
    await tester.pumpAndSettle();
    expect(find.text('Expense'), findsNothing);
    expect(find.byKey(accountsKey), findsOneWidget);
  });

  testWidgets('quick actions open, dismiss and route by type', (tester) async {
    final semantics = tester.ensureSemantics();

    await pumpNoMonai(tester);

    expect(find.bySemanticsLabel('Add transaction'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('center-fab')));
    await tester.pumpAndSettle();
    expect(find.text('Expense'), findsOneWidget);
    expect(find.text('Income'), findsOneWidget);
    expect(find.text('Transfer'), findsOneWidget);
    expect(find.text('Debt'), findsOneWidget);
    expect(find.bySemanticsLabel('Close quick actions'), findsOneWidget);

    await tester.tapAt(const Offset(20, 120));
    await tester.pumpAndSettle();
    expect(find.text('Expense'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('center-fab')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('center-fab')));
    await tester.pumpAndSettle();
    expect(find.text('Expense'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('center-fab')));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Expense'), findsNothing);
    expect(find.byKey(homeKey), findsOneWidget);

    for (final (label, body) in const [
      ('Expense', 'Expense'),
      ('Income', 'Income'),
      ('Transfer', 'Transfer'),
      ('Debt', 'Debt'),
    ]) {
      await tester.tap(find.byKey(const ValueKey('center-fab')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.byKey(addTransactionKey), findsOneWidget);
      expect(find.text(body), findsOneWidget);
      expect(find.byKey(const ValueKey('nav-home')), findsNothing);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byKey(homeKey), findsOneWidget);
    }

    semantics.dispose();
  });

  testWidgets('pushed placeholders cover the shell and handle Back first', (
    tester,
  ) async {
    await pumpNoMonai(tester);
    final router = routerOf(tester);

    await tester.tap(find.byKey(const ValueKey('nav-transactions')));
    await tester.pumpAndSettle();
    expect(find.byKey(transactionsKey), findsOneWidget);

    router.push('/settings');
    await tester.pumpAndSettle();
    expect(find.byKey(settingsKey), findsOneWidget);
    expect(find.byKey(const ValueKey('nav-home')), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(settingsKey), findsNothing);
    expect(find.byKey(transactionsKey), findsOneWidget);
    expect(find.byKey(homeKey), findsNothing);

    router.push('/transactions/tx-42');
    await tester.pumpAndSettle();
    expect(find.byKey(detailsKey), findsOneWidget);
    expect(find.byKey(const ValueKey('nav-home')), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(detailsKey), findsNothing);
    expect(find.byKey(transactionsKey), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nav-home')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('home-settings-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(settingsKey), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(settingsKey), findsNothing);
    expect(find.byKey(homeKey), findsOneWidget);
  });

  testWidgets('add transaction parses query parameters defensively', (
    tester,
  ) async {
    await pumpNoMonai(tester);
    final router = routerOf(tester);

    router.push('/add-transaction?edit=tx-1&type=transfer&direction=payable');
    await tester.pumpAndSettle();
    expect(find.byKey(addTransactionKey), findsOneWidget);
    expect(find.text('Edit transaction'), findsOneWidget);
    expect(find.text('Transfer'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byKey(homeKey), findsOneWidget);

    router.push('/add-transaction?type=unknown');
    await tester.pumpAndSettle();
    expect(find.text('Add transaction'), findsOneWidget);
    expect(find.text('Expense'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byKey(homeKey), findsOneWidget);
  });

  testWidgets('renders light theme even when the system is dark', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await pumpNoMonai(tester);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.light);
    expect(app.darkTheme, isNull);

    final context = tester.element(find.byKey(homeKey));
    final theme = Theme.of(context);
    expect(theme.brightness, Brightness.light);
    expect(theme.scaffoldBackgroundColor, AppColors.canvas);
    expect(theme.colorScheme.primary, AppColors.forest);
  });

  testWidgets('controls meet tap target and semantic label requirements', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await pumpNoMonai(tester);

    for (final key in const [
      ValueKey('nav-home'),
      ValueKey('nav-transactions'),
      ValueKey('nav-accounts'),
      ValueKey('nav-debts'),
      ValueKey('home-settings-button'),
      ValueKey('center-fab'),
    ]) {
      final size = tester.getSize(find.byKey(key));
      expect(size.width, greaterThanOrEqualTo(44), reason: '$key width');
      expect(size.height, greaterThanOrEqualTo(44), reason: '$key height');
    }

    expect(find.bySemanticsLabel('Settings'), findsOneWidget);
    expect(find.bySemanticsLabel('Add transaction'), findsOneWidget);
    expect(find.bySemanticsLabel('Home'), findsWidgets);

    semantics.dispose();
  });
}
