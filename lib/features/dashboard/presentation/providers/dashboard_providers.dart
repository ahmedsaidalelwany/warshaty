import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../legacy/legacy_providers.dart';
import '../../domain/entities/dashboard_entity.dart';

final dashboardSummaryProvider = Provider<AsyncValue<DashboardSummaryEntity>>((ref) {
  final repairsAsync = ref.watch(repairsStreamProvider);
  final paymentsAsync = ref.watch(paymentsStreamProvider);
  final debtsAsync = ref.watch(customerDebtsStreamProvider);
  final inventoryAsync = ref.watch(inventoryStreamProvider);

  if (repairsAsync.isLoading || paymentsAsync.isLoading || debtsAsync.isLoading || inventoryAsync.isLoading) {
    return const AsyncValue.loading();
  }

  if (repairsAsync.hasError) return AsyncValue.error(repairsAsync.error!, repairsAsync.stackTrace ?? StackTrace.current);
  if (paymentsAsync.hasError) return AsyncValue.error(paymentsAsync.error!, paymentsAsync.stackTrace ?? StackTrace.current);
  if (debtsAsync.hasError) return AsyncValue.error(debtsAsync.error!, debtsAsync.stackTrace ?? StackTrace.current);
  if (inventoryAsync.hasError) return AsyncValue.error(inventoryAsync.error!, inventoryAsync.stackTrace ?? StackTrace.current);

  final repairs = repairsAsync.value ?? [];
  final payments = paymentsAsync.value ?? [];
  final debts = debtsAsync.value ?? [];
  final inventory = inventoryAsync.value ?? [];

  final activeRepairs = repairs.where((r) => r.status.name != 'completed' && r.status.name != 'delivered').toList();

  final now = DateTime.now();
  final todayRevenue = payments.where((p) {
    return p.payment.paymentDate.year == now.year &&
        p.payment.paymentDate.month == now.month &&
        p.payment.paymentDate.day == now.day;
  }).fold(0.0, (sum, p) => sum + p.payment.amount);

  final totalUnpaidDebt = debts
      .where((d) => d.remainingBalance > 0)
      .fold(0.0, (sum, d) => sum + d.remainingBalance);

  final lowStockAlerts = inventory.where((i) => i.quantity <= i.minQuantity).length;

  return AsyncValue.data(DashboardSummaryEntity(
    activeRepairs: activeRepairs,
    todayRevenue: todayRevenue,
    totalUnpaidDebt: totalUnpaidDebt,
    lowStockAlerts: lowStockAlerts,
  ));
});
