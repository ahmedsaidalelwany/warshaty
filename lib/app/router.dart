import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/splash/presentation/splash_screen.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/customers/presentation/customers_screen.dart';
import '../features/customers/presentation/customer_details_screen.dart';
import '../features/repairs/presentation/repairs_screen.dart';
import '../features/repairs/presentation/create_repair_screen.dart';
import '../features/repairs/presentation/repair_details_screen.dart';
import '../features/inventory/presentation/inventory_screen.dart';
import '../features/debts/presentation/debts_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import 'app_shell.dart';
import 'route_paths.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: RoutePaths.splash,
    routes: [
      GoRoute(
        path: RoutePaths.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(child: child);
        },
        routes: [
          GoRoute(
            path: RoutePaths.dashboard,
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: RoutePaths.customers,
            builder: (context, state) => const CustomersScreen(),
            routes: [
              GoRoute(
                path: RoutePaths.customerDetails,
                builder: (context, state) {
                  final id = int.parse(state.pathParameters['id']!);
                  return CustomerDetailsScreen(customerId: id);
                },
              ),
            ],
          ),
          GoRoute(
            path: RoutePaths.repairs,
            builder: (context, state) => const RepairsScreen(),
            routes: [
              GoRoute(
                path: RoutePaths.repairCreate,
                builder: (context, state) {
                  final tab = int.tryParse(state.uri.queryParameters['tab'] ?? '0') ?? 0;
                  return CreateRepairScreen(initialTab: tab);
                },
              ),
              GoRoute(
                path: RoutePaths.repairDetails,
                builder: (context, state) {
                  final id = int.parse(state.pathParameters['id']!);
                  return RepairDetailsScreen(repairId: id);
                },
              ),
            ],
          ),
          GoRoute(
            path: RoutePaths.inventory,
            builder: (context, state) => const InventoryScreen(),
          ),
          GoRoute(
            path: RoutePaths.debts,
            builder: (context, state) => const DebtsScreen(),
          ),
          GoRoute(
            path: RoutePaths.settings,
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );
});
