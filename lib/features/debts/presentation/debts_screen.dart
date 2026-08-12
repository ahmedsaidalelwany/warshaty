import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:warshaty/core/di/injection_container.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';
import 'package:warshaty/core/services/datetime_service.dart';
import 'package:warshaty/core/utils/responsive.dart';
import 'package:warshaty/core/widgets/app_card.dart';
import 'package:warshaty/core/widgets/snackbar_helper.dart';
import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';
import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';
import 'package:warshaty/features/debts/presentation/cubit/debts_cubit.dart';
import 'package:warshaty/features/debts/presentation/cubit/debts_state.dart';
import 'package:warshaty/features/debts/presentation/widgets/record_payment_dialog.dart';

class DebtsScreen extends StatefulWidget {
  const DebtsScreen({super.key});

  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen> {
  late final DebtsCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = sl<DebtsCubit>()..loadData();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final padding = Responsive.pagePadding(context);

    return BlocProvider.value(
      value: _cubit,
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: Text(l10n.debts),
            bottom: TabBar(
              tabs: [
                Tab(text: l10n.customerDebts),
                Tab(text: l10n.scheduled),
                Tab(text: l10n.paymentHistory),
              ],
            ),
          ),
          body: SafeArea(
            child: BlocBuilder<DebtsCubit, DebtsState>(
              builder: (context, state) {
                if (state is DebtsLoading || state is DebtsInitial) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is DebtsError) {
                  return Center(
                    child: Text(
                      context.l10n.errorMessage(state.message),
                      style: TextStyle(fontSize: 14.sp),
                    ),
                  );
                }

                if (state is DebtsLoaded) {
                  final debts = state.customerDebts;
                  final payments = state.paymentHistory;
                  final scheduled = state.scheduledPayments;

                  return TabBarView(
                    children: [
                      // Tab 1: Customer Debts (Pending & Paid Sections)
                      _buildDebtsTab(context, debts, padding),

                      // Tab 2: Scheduled Payments
                      _buildScheduledPaymentsTab(context, scheduled, padding),

                      // Tab 3: Payments History
                      _buildPaymentsTab(context, payments, padding),
                    ],
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDebtsTab(
    BuildContext context,
    List<CustomerDebtSummary> debts,
    EdgeInsets padding,
  ) {
    final l10n = context.l10n;
    final pendingDebts = debts.where((d) => d.remainingBalance > 0).toList();
    final paidDebts = debts.where((d) => d.remainingBalance == 0).toList();
    final totalDebtSum = pendingDebts.fold<double>(
      0,
      (sum, d) => sum + d.remainingBalance,
    );

    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary Header Card (Minimalist)
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.totalUnpaidDebt,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '${totalDebtSum.toStringAsFixed(0)} ${l10n.currency}',
                      style: TextStyle(
                        fontSize: 26.sp,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
                Icon(
                  Icons.account_balance_wallet,
                  size: 40.sp,
                  color: Theme.of(
                    context,
                  ).colorScheme.onPrimary.withValues(alpha: 0.8),
                ),
              ],
            ),
          ),

          SizedBox(height: 24.h),

          // Section 1: Pending Payments
          Text(
            '${l10n.pendingPayments} (${pendingDebts.length})',
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12.h),

          if (pendingDebts.isEmpty)
            AppCard(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Text(
                    l10n.noPendingDebts,
                    style: TextStyle(
                      color: Theme.of(context).disabledColor,
                      fontSize: 13.sp,
                    ),
                  ),
                ),
              ),
            )
          else
            ...pendingDebts.map(
              (d) => _buildCustomerDebtCard(context, d, isPending: true),
            ),

          SizedBox(height: 28.h),

          // Section 2: Settled / Paid Debts
          Text(
            '${l10n.paidDebts} (${paidDebts.length})',
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12.h),

          if (paidDebts.isEmpty)
            AppCard(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Text(
                    l10n.noSettledAccounts,
                    style: TextStyle(
                      color: Theme.of(context).disabledColor,
                      fontSize: 13.sp,
                    ),
                  ),
                ),
              ),
            )
          else
            ...paidDebts.map(
              (d) => _buildCustomerDebtCard(context, d, isPending: false),
            ),

          SizedBox(height: 16.h),
        ],
      ),
    );
  }

  Widget _buildPaymentsTab(
    BuildContext context,
    List<PaymentRecord> payments,
    EdgeInsets padding,
  ) {
    final l10n = context.l10n;
    final dateTimeService = sl<DateTimeService>();

    if (payments.isEmpty) {
      return Center(
        child: Text(
          l10n.noPaymentHistory,
          style: TextStyle(
            color: Theme.of(context).disabledColor,
            fontSize: 14.sp,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: padding,
      itemCount: payments.length,
      itemBuilder: (context, index) {
        final item = payments[index];
        final dateStr = dateTimeService.formatDateTime(
          item.payment.paymentDate,
        );

        return AppCard(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              '${item.customer.name} - ${item.payment.amount.toStringAsFixed(0)} ${l10n.currency}',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.sp),
            ),
            subtitle: Text(
              item.payment.notes ?? l10n.paymentReceived,
              style: TextStyle(fontSize: 13.sp),
            ),
            trailing: Text(
              dateStr,
              style: TextStyle(
                fontSize: 12.sp,
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildScheduledPaymentsTab(
    BuildContext context,
    List<ScheduledPaymentEntity> scheduled,
    EdgeInsets padding,
  ) {
    final l10n = context.l10n;
    final dateTimeService = sl<DateTimeService>();

    if (scheduled.isEmpty) {
      return Center(
        child: Text(
          l10n.noScheduledPayments,
          style: TextStyle(
            color: Theme.of(context).disabledColor,
            fontSize: 14.sp,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: padding,
      itemCount: scheduled.length,
      itemBuilder: (context, index) {
        final item = scheduled[index];
        final isOverdue =
            item.dueDate.isBefore(DateTime.now()) && item.status.name != 'paid';

        return AppCard(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Customer #${item.customerId} - ${item.amount.toStringAsFixed(0)} ${l10n.currency}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15.sp,
                color: isOverdue ? Theme.of(context).colorScheme.error : null,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item.notes != null)
                  Text(item.notes!, style: TextStyle(fontSize: 13.sp)),
                Text(
                  'Due: ${dateTimeService.formatDate(item.dueDate)}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: isOverdue
                        ? Theme.of(context).colorScheme.error
                        : null,
                    fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
            trailing: item.status.name == 'paid'
                ? Icon(Icons.check_circle, color: Colors.green, size: 24.sp)
                : ElevatedButton(
                    onPressed: () {
                      _cubit.confirmScheduledPayment(item.id);
                    },
                    child: Text(l10n.confirm),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildCustomerDebtCard(
    BuildContext context,
    CustomerDebtSummary d, {
    required bool isPending,
  }) {
    final l10n = context.l10n;

    return AppCard(
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          d.customer.name,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.sp),
        ),
        subtitle: Text(
          '${l10n.phone}: ${d.customer.phone} | Total: ${d.totalDebt.toStringAsFixed(0)} ${l10n.currency}',
          style: TextStyle(fontSize: 13.sp),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${d.remainingBalance.toStringAsFixed(0)} ${l10n.currency}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15.sp,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  isPending
                      ? 'Paid: ${d.totalPaid.toStringAsFixed(0)}'
                      : l10n.settled,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
            if (isPending) ...[
              SizedBox(width: 12.w),
              IconButton(
                icon: Icon(
                  Icons.payment,
                  size: 22.sp,
                  color: Theme.of(context).colorScheme.primary,
                ),
                onPressed: () => _showRecordPaymentDialog(context, d),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showRecordPaymentDialog(
    BuildContext context,
    CustomerDebtSummary d,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => RecordPaymentDialog(
        customerName: d.customer.name,
        remainingBalance: d.remainingBalance,
        onSave: (amount, notes) async {
          await _cubit.recordPayment(d.customer.id, amount, notes);
          if (ctx.mounted) {
            Navigator.pop(ctx);
            SnackbarHelper.showSuccess(context, context.l10n.paymentSuccess);
          }
        },
      ),
    );
  }
}
