import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:warshaty/app/route_paths.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';

/// The persistent bottom navigation shell that wraps all main screens.
///
/// Extracted from router.dart to separate routing config from UI rendering.
class AppShell extends StatelessWidget {
  const AppShell({required this.child, super.key});
  final Widget child;

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith(RoutePaths.repairs)) return 1;
    if (location.startsWith(RoutePaths.customers)) return 2;
    if (location.startsWith(RoutePaths.inventory)) return 3;
    if (location.startsWith(RoutePaths.more) ||
        location.startsWith(RoutePaths.settings) ||
        location.startsWith(RoutePaths.debts) ||
        location.startsWith(RoutePaths.analytics)) {
      return 4;
    }
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go(RoutePaths.dashboard);
      case 1:
        context.go(RoutePaths.repairs);
      case 2:
        context.go(RoutePaths.customers);
      case 3:
        context.go(RoutePaths.inventory);
      case 4:
        context.go(RoutePaths.more);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selectedIndex = _calculateSelectedIndex(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.15),
              blurRadius: 24.r,
              offset: Offset(0, -8.h),
              spreadRadius: 2.r,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
          child: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: (idx) => _onItemTapped(idx, context),
            height: 72.h,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined, size: 24.sp),
                selectedIcon: Icon(Icons.dashboard_rounded, size: 26.sp),
                label: l10n.dashboard,
              ),
              NavigationDestination(
                icon: Icon(Icons.build_outlined, size: 24.sp),
                selectedIcon: Icon(Icons.build_rounded, size: 26.sp),
                label: l10n.workOrders,
              ),
              NavigationDestination(
                icon: Icon(Icons.people_alt_outlined, size: 24.sp),
                selectedIcon: Icon(Icons.people_alt_rounded, size: 26.sp),
                label: l10n.customers,
              ),
              NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined, size: 24.sp),
                selectedIcon: Icon(Icons.inventory_2_rounded, size: 26.sp),
                label: l10n.inventory,
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_rounded, size: 24.sp),
                selectedIcon: Icon(Icons.menu_rounded, size: 26.sp),
                label: l10n.more,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
