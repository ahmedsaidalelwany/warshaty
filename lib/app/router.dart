import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warshaty/app/app_shell.dart';
import 'package:warshaty/app/route_paths.dart';
import 'package:warshaty/core/di/injection_container.dart';
import 'package:warshaty/features/analytics/presentation/analytics_screen.dart';
import 'package:warshaty/features/customers/presentation/cubit/customer_details_cubit.dart';
import 'package:warshaty/features/customers/presentation/cubit/customers_cubit.dart';
import 'package:warshaty/features/customers/presentation/customer_details_screen.dart';
import 'package:warshaty/features/customers/presentation/customers_screen.dart';
import 'package:warshaty/features/dashboard/presentation/dashboard_screen.dart';
import 'package:warshaty/features/dashboard/presentation/more_screen.dart';
import 'package:warshaty/features/debts/presentation/debts_screen.dart';
import 'package:warshaty/features/inventory/presentation/cubit/inventory_cubit.dart';
import 'package:warshaty/features/inventory/presentation/inventory_screen.dart';
import 'package:warshaty/features/inventory/presentation/screens/barcode_scanner_screen.dart';
import 'package:warshaty/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:warshaty/features/notifications/presentation/notifications_screen.dart';
import 'package:warshaty/features/repairs/presentation/create_repair_screen.dart';
import 'package:warshaty/features/repairs/presentation/cubit/create_repair_cubit.dart';
import 'package:warshaty/features/repairs/presentation/cubit/repair_details_cubit.dart';
import 'package:warshaty/features/repairs/presentation/cubit/repairs_cubit.dart';
import 'package:warshaty/features/repairs/presentation/repair_details_screen.dart';
import 'package:warshaty/features/repairs/presentation/repairs_screen.dart';
import 'package:warshaty/features/settings/presentation/settings_screen.dart';
import 'package:warshaty/features/splash/presentation/splash_screen.dart';

final appRouter = GoRouter(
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
          builder: (context, state) => BlocProvider<CustomersCubit>(
            create: (context) => sl<CustomersCubit>(),
            child: const CustomersScreen(),
          ),
          routes: [
            GoRoute(
              path: RoutePaths.customerDetails,
              builder: (context, state) {
                final id = int.parse(state.pathParameters['id']!);
                return BlocProvider<CustomerDetailsCubit>(
                  create: (context) => sl<CustomerDetailsCubit>(param1: id),
                  child: CustomerDetailsScreen(customerId: id),
                );
              },
            ),
          ],
        ),
        GoRoute(
          path: RoutePaths.repairs,
          builder: (context, state) => BlocProvider<RepairsCubit>(
            create: (context) => sl<RepairsCubit>(),
            child: const RepairsScreen(),
          ),
          routes: [
            GoRoute(
              path: RoutePaths.repairCreate,
              builder: (context, state) {
                final tab =
                    int.tryParse(state.uri.queryParameters['tab'] ?? '0') ?? 0;
                final customerId = int.tryParse(
                  state.uri.queryParameters['customerId'] ?? '',
                );
                return MultiBlocProvider(
                  providers: [
                    BlocProvider<CreateRepairCubit>(
                      create: (context) => sl<CreateRepairCubit>(),
                    ),
                    BlocProvider<CustomersCubit>(
                      create: (context) => sl<CustomersCubit>(),
                    ),
                    BlocProvider<InventoryCubit>(
                      create: (context) => sl<InventoryCubit>(),
                    ),
                  ],
                  child: CreateRepairScreen(
                    initialTab: tab,
                    initialCustomerId: customerId,
                  ),
                );
              },
            ),
            GoRoute(
              path: RoutePaths.repairDetails,
              builder: (context, state) {
                final id = int.parse(state.pathParameters['id']!);
                return MultiBlocProvider(
                  providers: [
                    BlocProvider<RepairDetailsCubit>(
                      create: (context) =>
                          sl<RepairDetailsCubit>()..loadDetails(id),
                    ),
                    BlocProvider<InventoryCubit>(
                      create: (context) => sl<InventoryCubit>(),
                    ),
                  ],
                  child: RepairDetailsScreen(repairId: id),
                );
              },
            ),
          ],
        ),
        GoRoute(
          path: RoutePaths.inventory,
          builder: (context, state) => BlocProvider(
            create: (context) => sl<InventoryCubit>(),
            child: const InventoryScreen(),
          ),
          routes: [
            GoRoute(
              path: RoutePaths.barcodeScanner,
              builder: (context, state) => const BarcodeScannerScreen(),
            ),
          ],
        ),
        GoRoute(
          path: RoutePaths.debts,
          builder: (context, state) => const DebtsScreen(),
        ),
        GoRoute(
          path: RoutePaths.settings,
          builder: (context, state) => const SettingsScreen(),
        ),
        GoRoute(
          path: RoutePaths.analytics,
          builder: (context, state) => const AnalyticsScreen(),
        ),
        GoRoute(
          path: RoutePaths.more,
          builder: (context, state) => const MoreScreen(),
        ),
        GoRoute(
          path: RoutePaths.notifications,
          builder: (context, state) => BlocProvider<NotificationsCubit>(
            create: (context) => sl<NotificationsCubit>(),
            child: const NotificationsScreen(),
          ),
        ),
      ],
    ),
  ],
);
