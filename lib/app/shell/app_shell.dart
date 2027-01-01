import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_radii.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  bool _quickActionsOpen = false;

  void _toggleQuickActions() {
    setState(() => _quickActionsOpen = !_quickActionsOpen);
  }

  void _closeQuickActions() {
    if (!_quickActionsOpen) return;
    setState(() => _quickActionsOpen = false);
  }

  void _selectTab(int index) {
    if (_quickActionsOpen) {
      setState(() => _quickActionsOpen = false);
    }
    widget.navigationShell.goBranch(index);
  }

  void _handleBack() {
    if (_quickActionsOpen) {
      _closeQuickActions();
      return;
    }
    if (widget.navigationShell.currentIndex != 0) {
      widget.navigationShell.goBranch(0);
    }
  }

  void _openQuickAction(String type) {
    setState(() => _quickActionsOpen = false);
    context.push('/add-transaction?type=$type');
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final navBottom = bottomInset + AppSpacing.md;
    final navTop = navBottom + AppSpacing.bottomNavHeight;
    final fabBottom = navTop - (AppSpacing.fabSize / 2);
    final contentBottom = navTop + AppSpacing.lg;
    final panelBottom = navTop + (AppSpacing.fabSize / 2) + AppSpacing.sm;
    final quickActionDuration = AppMotion.resolve(
      context,
      AppMotion.quickActions,
    );
    final currentIndex = widget.navigationShell.currentIndex;

    return PopScope(
      canPop: !_quickActionsOpen && currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack();
      },
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.contentMaxWidth,
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: contentBottom),
                      child: widget.navigationShell,
                    ),
                  ),
                  Positioned(
                    left: AppSpacing.pagePadding,
                    right: AppSpacing.pagePadding,
                    bottom: navBottom,
                    child: _BottomNav(
                      currentIndex: currentIndex,
                      onSelected: _selectTab,
                    ),
                  ),
                  Positioned.fill(
                    child: BlockSemantics(
                      blocking: _quickActionsOpen,
                      child: IgnorePointer(
                        ignoring: !_quickActionsOpen,
                        child: AnimatedOpacity(
                          opacity: _quickActionsOpen ? 1 : 0,
                          duration: quickActionDuration,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _closeQuickActions,
                            child: const ColoredBox(color: AppColors.scrim),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: AppSpacing.pagePadding,
                    right: AppSpacing.pagePadding,
                    bottom: panelBottom,
                    child: AnimatedSwitcher(
                      duration: quickActionDuration,
                      switchInCurve: AppMotion.standardCurve,
                      switchOutCurve: AppMotion.standardCurve,
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            alignment: Alignment.bottomCenter,
                            scale: Tween<double>(
                              begin: 0.96,
                              end: 1,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: _quickActionsOpen
                          ? _QuickActionsPanel(
                              key: const ValueKey('quick-actions'),
                              onSelected: _openQuickAction,
                            )
                          : const SizedBox.shrink(
                              key: ValueKey('quick-actions-closed'),
                            ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: fabBottom,
                    child: Center(
                      child: _CenterActionButton(
                        key: const ValueKey('center-fab'),
                        isOpen: _quickActionsOpen,
                        onPressed: _toggleQuickActions,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.currentIndex, required this.onSelected});

  final int currentIndex;
  final ValueChanged<int> onSelected;

  static const _items = <_NavDestination>[
    _NavDestination(label: 'Home', icon: Symbols.home),
    _NavDestination(label: 'Transactions', icon: Symbols.receipt_long),
    _NavDestination(label: 'Accounts', icon: Symbols.account_balance_wallet),
    _NavDestination(label: 'Debts', icon: Symbols.handshake),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSpacing.bottomNavHeight,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.mist),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          for (var i = 0; i < 2; i++)
            Expanded(
              child: _BottomNavItem(
                key: ValueKey('nav-${_items[i].label.toLowerCase()}'),
                destination: _items[i],
                selected: currentIndex == i,
                onTap: () => onSelected(i),
              ),
            ),
          const SizedBox(width: AppSpacing.fabSize + AppSpacing.sm),
          for (var i = 2; i < 4; i++)
            Expanded(
              child: _BottomNavItem(
                key: ValueKey('nav-${_items[i].label.toLowerCase()}'),
                destination: _items[i],
                selected: currentIndex == i,
                onTap: () => onSelected(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _NavDestination {
  const _NavDestination({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    super.key,
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.forest : AppColors.slate;
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: AppSpacing.bottomNavHeight,
            child: ExcludeSemantics(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(destination.icon, size: 24, color: color),
                  const SizedBox(height: 2),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        destination.label,
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: 12,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: color,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CenterActionButton extends StatelessWidget {
  const _CenterActionButton({
    super.key,
    required this.isOpen,
    required this.onPressed,
  });

  final bool isOpen;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final label = isOpen ? 'Close quick actions' : 'Add transaction';
    return Semantics(
      button: true,
      label: label,
      child: SizedBox(
        width: AppSpacing.fabSize,
        height: AppSpacing.fabSize,
        child: Material(
          color: AppColors.forest,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: ExcludeSemantics(
              child: Icon(
                isOpen ? Symbols.close : Symbols.add,
                size: 28,
                color: AppColors.surface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickActionsPanel extends StatelessWidget {
  const _QuickActionsPanel({super.key, required this.onSelected});

  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.sheet),
        border: Border.all(color: AppColors.mist),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Add transaction',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _QuickActionTile(
                  label: 'Expense',
                  icon: Symbols.payments,
                  onTap: () => onSelected('expense'),
                ),
              ),
              const SizedBox(width: AppSpacing.cardGap),
              Expanded(
                child: _QuickActionTile(
                  label: 'Income',
                  icon: Symbols.savings,
                  onTap: () => onSelected('income'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.cardGap),
          Row(
            children: [
              Expanded(
                child: _QuickActionTile(
                  label: 'Transfer',
                  icon: Symbols.swap_horiz,
                  onTap: () => onSelected('transfer'),
                ),
              ),
              const SizedBox(width: AppSpacing.cardGap),
              Expanded(
                child: _QuickActionTile(
                  label: 'Debt',
                  icon: Symbols.handshake,
                  onTap: () => onSelected('debt'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.canvas,
      borderRadius: BorderRadius.circular(AppRadii.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: 64,
            minWidth: AppSpacing.minTapTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.sm,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 22, color: AppColors.forest),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  label,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
