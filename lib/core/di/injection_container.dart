import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/core/ports/notification_port.dart';
import 'package:warshaty/core/ports/widget_snapshot_port.dart';
import 'package:warshaty/core/services/backup_service.dart';
import 'package:warshaty/core/services/datetime_service.dart';
import 'package:warshaty/core/services/notification_gateway.dart';
import 'package:warshaty/core/services/notification_service.dart';
import 'package:warshaty/core/services/storage_service.dart';
import 'package:warshaty/core/services/widget_snapshot_service.dart';
import 'package:warshaty/core/services/widget_sync_service.dart';
import 'package:warshaty/features/analytics/data/datasources/analytics_local_data_source.dart';
import 'package:warshaty/features/analytics/data/repositories/analytics_repository_impl.dart';
import 'package:warshaty/features/analytics/domain/repositories/analytics_repository.dart';
import 'package:warshaty/features/analytics/domain/usecases/analytics_usecases.dart';
import 'package:warshaty/features/analytics/presentation/cubit/analytics_cubit.dart';
import 'package:warshaty/features/customers/data/datasources/customers_local_data_source.dart';
import 'package:warshaty/features/customers/data/repositories/customer_repository_impl.dart';
import 'package:warshaty/features/customers/domain/repositories/customer_repository.dart';
import 'package:warshaty/features/customers/domain/usecases/customer_usecases.dart';
import 'package:warshaty/features/customers/presentation/cubit/customer_details_cubit.dart';
import 'package:warshaty/features/customers/presentation/cubit/customers_cubit.dart';
import 'package:warshaty/features/dashboard/domain/usecases/dashboard_usecases.dart';
import 'package:warshaty/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:warshaty/features/debts/data/datasources/debts_local_data_source.dart';
import 'package:warshaty/features/debts/data/repositories/debt_repository_impl.dart';
import 'package:warshaty/features/debts/domain/repositories/debt_repository.dart';
import 'package:warshaty/features/debts/domain/usecases/debt_usecases.dart';
import 'package:warshaty/features/debts/presentation/cubit/debts_cubit.dart';
import 'package:warshaty/features/inventory/data/datasources/inventory_local_data_source.dart';
import 'package:warshaty/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:warshaty/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:warshaty/features/inventory/domain/usecases/inventory_usecases.dart';
import 'package:warshaty/features/inventory/presentation/cubit/inventory_cubit.dart';
import 'package:warshaty/features/notifications/data/datasources/notifications_local_data_source.dart';
import 'package:warshaty/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:warshaty/features/notifications/domain/repositories/notification_repository.dart';
import 'package:warshaty/features/notifications/domain/usecases/notification_usecases.dart';
import 'package:warshaty/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:warshaty/features/repairs/data/datasources/repairs_local_data_source.dart';
import 'package:warshaty/features/repairs/data/repositories/repair_repository_impl.dart';
import 'package:warshaty/features/repairs/domain/repositories/repair_repository.dart';
import 'package:warshaty/features/repairs/domain/usecases/repair_usecases.dart';
import 'package:warshaty/features/repairs/presentation/cubit/create_repair_cubit.dart';
import 'package:warshaty/features/repairs/presentation/cubit/repair_details_cubit.dart';
import 'package:warshaty/features/repairs/presentation/cubit/repairs_cubit.dart';
import 'package:warshaty/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:warshaty/features/settings/domain/repositories/settings_repository.dart';
import 'package:warshaty/features/settings/domain/usecases/delete_all_workshop_data.dart';
import 'package:warshaty/features/settings/domain/usecases/update_debt_notification_setting.dart';
import 'package:warshaty/features/settings/presentation/cubit/settings_cubit.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  sl.registerLazySingleton(AppDatabase.new);

  //! Core Services
  sl.registerLazySingleton<StorageService>(() => StorageServiceImpl(sl()));

  sl.registerLazySingleton<DateTimeService>(() {
    final storage = sl<StorageService>();
    return DateTimeServiceImpl(
      timeZone: storage.timeZone,
      isDstEnabled: storage.isDstEnabled,
      locale: storage.locale,
      hijriAdjustment: storage.hijriAdjustment,
    );
  });

  sl.registerLazySingleton<BackupService>(() => BackupServiceImpl(sl()));

  sl.registerLazySingleton<NotificationService>(
    () => NotificationServiceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<NotificationPort>(() => NotificationGateway(sl()));

  sl.registerLazySingleton<WidgetSnapshotPort>(WidgetSnapshotServiceImpl.new);
  sl.registerLazySingleton<WidgetSyncService>(
    () => WidgetSyncService(sl(), sl()),
  );

  //! Features
  initCustomersFeature();
  initInventoryFeature();
  initRepairsFeature();
  initDebtsFeature();
  initDashboardFeature();
  initSettingsFeature();
  initAnalyticsFeature();
  initNotificationsFeature();
}

void initNotificationsFeature() {
  sl.registerFactory(
    () => NotificationsCubit(
      getNotificationsUsecase: sl(),
      getUnreadCountUsecase: sl(),
      markAsReadUsecase: sl(),
      clearAllUsecase: sl(),
    ),
  );

  sl.registerLazySingleton(() => GetNotifications(sl()));
  sl.registerLazySingleton(() => GetUnreadCount(sl()));
  sl.registerLazySingleton(() => MarkNotificationAsRead(sl()));
  sl.registerLazySingleton(() => ClearAllNotifications(sl()));
  sl.registerLazySingleton(() => CreateNotification(sl()));

  sl.registerLazySingleton<NotificationsLocalDataSource>(
    () => NotificationsLocalDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(sl()),
  );
}

void initAnalyticsFeature() {
  sl.registerFactory(() => AnalyticsCubit(sl(), sl(), sl()));

  sl.registerLazySingleton(() => GetRevenueReport(sl()));
  sl.registerLazySingleton(() => GetInventoryPerformanceReport(sl()));
  sl.registerLazySingleton(() => GetCustomerActivityReport(sl()));

  sl.registerLazySingleton<AnalyticsLocalDataSource>(
    () => AnalyticsLocalDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<AnalyticsRepository>(
    () => AnalyticsRepositoryImpl(sl()),
  );
}

void initSettingsFeature() {
  sl.registerLazySingleton(
    () => UpdateDebtNotificationSetting(sl(), sl(), sl()),
  );
  sl.registerLazySingleton(() => DeleteAllWorkshopData(sl(), sl(), sl()));
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(sl()),
  );
  sl.registerFactory(() => SettingsCubit(sl(), sl(), sl()));
}

void initDashboardFeature() {
  sl.registerFactory(() => DashboardCubit(sl()));
  sl.registerLazySingleton(() => GetDashboardSummary(sl(), sl(), sl(), sl()));
}

void initCustomersFeature() {
  // Cubit
  sl.registerFactory(
    () => CustomersCubit(
      getCustomers: sl(),
      getCustomerDetails: sl(),
      searchCustomers: sl(),
      addCustomer: sl(),
      updateCustomer: sl(),
      deleteCustomer: sl(),
      getCustomerDebt: sl(),
    ),
  );

  sl.registerFactoryParam<CustomerDetailsCubit, int, void>(
    (customerId, _) => CustomerDetailsCubit(
      customerId: customerId,
      getCustomerFullProfile: sl(),
    ),
  );

  // UseCases
  sl.registerLazySingleton(() => GetCustomers(sl()));
  sl.registerLazySingleton(() => GetCustomerDetails(sl()));
  sl.registerLazySingleton(() => SearchCustomers(sl()));
  sl.registerLazySingleton(() => AddCustomer(sl()));
  sl.registerLazySingleton(() => UpdateCustomer(sl()));
  sl.registerLazySingleton(() => DeleteCustomer(sl(), sl()));
  sl.registerLazySingleton(() => GetCustomerDebt(sl()));
  sl.registerLazySingleton(() => GetCustomerRepairs(sl()));
  sl.registerLazySingleton(() => GetCustomerPayments(sl()));
  sl.registerLazySingleton(() => GetCustomerById(sl()));
  sl.registerLazySingleton(
    () => GetCustomerFullProfile(sl(), sl(), sl(), sl()),
  );

  sl.registerLazySingleton<CustomersLocalDataSource>(
    () => CustomersLocalDataSourceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<CustomerRepository>(
    () => CustomerRepositoryImpl(sl()),
  );
}

void initInventoryFeature() {
  // Feature: Inventory
  sl.registerFactory(
    () => InventoryCubit(
      getInventoryItems: sl(),
      searchInventory: sl(),
      addInventoryItem: sl(),
      updateInventoryItem: sl(),
      deleteInventoryItem: sl(),
    ),
  );

  sl.registerLazySingleton(() => GetInventoryItems(sl()));
  sl.registerLazySingleton(() => SearchInventory(sl()));
  sl.registerLazySingleton(() => AddInventoryItem(sl()));
  sl.registerLazySingleton(() => UpdateInventoryItem(sl(), sl(), sl()));
  sl.registerLazySingleton(() => DeleteInventoryItem(sl()));
  sl.registerLazySingleton(() => FindInventoryItemByBarcode(sl()));
  sl.registerLazySingleton(() => const GenerateBarcodeForItem());

  sl.registerLazySingleton<InventoryLocalDataSource>(
    () => InventoryLocalDataSourceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<InventoryRepository>(
    () => InventoryRepositoryImpl(sl()),
  );
}

void initRepairsFeature() {
  // Feature: Repairs
  sl.registerFactory(() => RepairsCubit(getRepairs: sl(), deleteRepair: sl()));
  sl.registerFactory(
    () => RepairDetailsCubit(
      getRepairDetails: sl(),
      deleteRepair: sl(),
      updateRepair: sl(),
      updateRepairStatus: sl(),
      removeRepairPart: sl(),
      addRepairPayment: sl(),
    ),
  );
  sl.registerFactory(() => CreateRepairCubit(createRepairWithDetails: sl()));

  // Repairs
  sl.registerLazySingleton(() => GetRepairs(sl()));
  sl.registerLazySingleton(() => GetRepairDetails(sl()));
  sl.registerLazySingleton(() => AddRepair(sl()));
  sl.registerLazySingleton(() => UpdateRepair(sl(), sl(), sl()));
  sl.registerLazySingleton(() => DeleteRepair(sl()));
  sl.registerLazySingleton(() => AddRepairPart(sl(), sl(), sl(), sl()));
  sl.registerLazySingleton(() => RemoveRepairPart(sl()));
  sl.registerLazySingleton(() => AddRepairPayment(sl(), sl()));
  sl.registerLazySingleton(
    () => CreateRepairWithDetails(sl(), sl(), sl(), sl()),
  );
  sl.registerLazySingleton(() => GetRepairsByCustomer(sl()));
  sl.registerLazySingleton(() => UpdateRepairStatus(sl(), sl(), sl()));

  sl.registerLazySingleton<RepairsLocalDataSource>(
    () => RepairsLocalDataSourceImpl(sl(), sl(), sl()),
  );
  sl.registerLazySingleton<RepairRepository>(() => RepairRepositoryImpl(sl()));
}

void initDebtsFeature() {
  // Cubit
  sl.registerFactory(
    () => DebtsCubit(
      getCustomerDebts: sl(),
      getPaymentsHistory: sl(),
      recordGeneralPayment: sl(),
      getScheduledPayments: sl(),
      deletePayment: sl(),
      schedulePayment: sl(),
      confirmScheduledPayment: sl(),
    ),
  );

  // UseCases
  sl.registerLazySingleton(() => GetCustomerDebts(sl()));
  sl.registerLazySingleton(() => GetPaymentsHistory(sl()));
  sl.registerLazySingleton(() => RecordGeneralPayment(sl(), sl(), sl()));
  sl.registerLazySingleton(() => GetPaymentsByCustomer(sl()));
  sl.registerLazySingleton(() => GetScheduledPayments(sl()));
  sl.registerLazySingleton(() => GetScheduledPaymentsByCustomer(sl()));
  sl.registerLazySingleton(() => SchedulePayment(sl(), sl()));
  sl.registerLazySingleton(() => ConfirmScheduledPayment(sl(), sl()));
  sl.registerLazySingleton(() => DeletePayment(sl()));

  // Data
  sl.registerLazySingleton<DebtsLocalDataSource>(
    () => DebtsLocalDataSourceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<DebtRepository>(() => DebtRepositoryImpl(sl()));
}
