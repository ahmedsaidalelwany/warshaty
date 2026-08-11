import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/di/injection_container.dart';
import '../core/services/storage_service.dart';
import '../core/services/backup_service.dart';
import '../core/services/datetime_service.dart';

import '../core/usecases/usecase.dart';
import '../features/inventory/domain/usecases/inventory_usecases.dart';
import '../features/inventory/domain/entities/inventory_item.dart';
import '../features/repairs/domain/usecases/repair_usecases.dart';
import '../features/repairs/domain/entities/repair_entity.dart';
import '../features/debts/domain/usecases/debt_usecases.dart';
import '../features/debts/domain/entities/debt_entity.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) => sl<SharedPreferences>());
final storageServiceProvider = Provider<StorageService>((ref) => sl<StorageService>());
final backupServiceProvider = Provider<BackupService>((ref) => sl<BackupService>());
final dateTimeServiceProvider = Provider<DateTimeService>((ref) => sl<DateTimeService>());

final timeZoneProvider = StateProvider<String>((ref) => sl<StorageService>().timeZone);
final dstEnabledProvider = StateProvider<bool>((ref) => sl<StorageService>().isDstEnabled);
final hijriAdjustmentProvider = StateProvider<int>((ref) => sl<StorageService>().hijriAdjustment);

final appLocaleProvider = StateProvider<Locale>((ref) => Locale(sl<StorageService>().locale));
final appThemeProvider = StateProvider<ThemeMode>((ref) => sl<StorageService>().themeMode);

// Legacy Bridge for Dashboard (Until Phase 6)

final inventoryStreamProvider = StreamProvider<List<InventoryItemEntity>>((ref) {
  final getInventoryItems = sl<GetInventoryItems>();
  return getInventoryItems(NoParams()).map((either) {
    return either.fold((l) => throw Exception(l.message), (r) => r);
  });
});

final repairsStreamProvider = StreamProvider<List<RepairEntity>>((ref) {
  final getRepairs = sl<GetRepairs>();
  return getRepairs(NoParams()).map((either) {
    return either.fold((l) => throw Exception(l.message), (r) => r);
  });
});

final customerDebtsStreamProvider = StreamProvider<List<CustomerDebtSummary>>((ref) {
  final getCustomerDebts = sl<GetCustomerDebts>();
  return getCustomerDebts(NoParams()).map((either) {
    return either.fold((l) => throw Exception(l.message), (r) => r);
  });
});

final paymentsStreamProvider = StreamProvider<List<PaymentRecord>>((ref) {
  final getPaymentsHistory = sl<GetPaymentsHistory>();
  return getPaymentsHistory(NoParams()).map((either) {
    return either.fold((l) => throw Exception(l.message), (r) => r);
  });
});
