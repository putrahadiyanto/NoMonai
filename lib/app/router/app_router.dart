import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/accounts/presentation/accounts_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/debts/presentation/debts_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/transactions/presentation/add_transaction_screen.dart';
import '../../features/transactions/presentation/transaction_details_screen.dart';
import '../../features/transactions/presentation/transactions_screen.dart';
import '../shell/app_shell.dart';
import '../theme/app_motion.dart';

GoRouter createRouter() {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                name: 'home',
                builder: (context, state) =>
                    const DashboardScreen(key: ValueKey('home-screen')),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/transactions',
                name: 'transactions',
                builder: (context, state) => const TransactionsScreen(
                  key: ValueKey('transactions-screen'),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/accounts',
                name: 'accounts',
                builder: (context, state) =>
                    const AccountsScreen(key: ValueKey('accounts-screen')),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/debts',
                name: 'debts',
                builder: (context, state) =>
                    const DebtsScreen(key: ValueKey('debts-screen')),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/transactions/:id',
        name: 'transactionDetails',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => TransactionDetailsScreen(
          key: const ValueKey('transaction-details-screen'),
          transactionId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/add-transaction',
        name: 'addTransaction',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final query = state.uri.queryParameters;
          return CustomTransitionPage<void>(
            key: state.pageKey,
            fullscreenDialog: true,
            transitionDuration: AppMotion.sheet,
            reverseTransitionDuration: AppMotion.sheet,
            child: AddTransactionScreen(
              key: const ValueKey('add-transaction-screen'),
              type: query['type'],
              editId: query['edit'],
              direction: query['direction'],
            ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  if (MediaQuery.disableAnimationsOf(context)) return child;
                  final curved = CurvedAnimation(
                    parent: animation,
                    curve: AppMotion.standardCurve,
                  );
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 1),
                      end: Offset.zero,
                    ).animate(curved),
                    child: child,
                  );
                },
          );
        },
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            const SettingsScreen(key: ValueKey('settings-screen')),
      ),
    ],
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = createRouter();
  ref.onDispose(router.dispose);
  return router;
});
