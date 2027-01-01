import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nomonai/app/app.dart';
import 'package:nomonai/app/router/app_router.dart';

Future<void> pumpNoMonai(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double textScale = 1.0,
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(const ProviderScope(child: NoMonaiApp()));
  await tester.pumpAndSettle();
}

GoRouter routerOf(WidgetTester tester) {
  final context = tester.element(find.byType(NoMonaiApp));
  return ProviderScope.containerOf(context, listen: false).read(routerProvider);
}

const homeKey = ValueKey('home-screen');
const transactionsKey = ValueKey('transactions-screen');
const accountsKey = ValueKey('accounts-screen');
const debtsKey = ValueKey('debts-screen');
const detailsKey = ValueKey('transaction-details-screen');
const addTransactionKey = ValueKey('add-transaction-screen');
const settingsKey = ValueKey('settings-screen');
