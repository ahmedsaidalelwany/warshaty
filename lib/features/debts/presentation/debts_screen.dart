import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/services/datetime_service.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/snackbar_helper.dart';
import 'providers/debt_providers.dart';
import '../domain/entities/debt_entity.dart';

class DebtsScreen extends ConsumerWidget {
  const DebtsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dateTimeService = ref.watch(dateTimeServiceProvider);
    final debtsAsync = ref.watch(customerDebtsStreamProvider);
    final paymentsAsync = ref.watch(paymentsStreamProvider);
    final padding = Responsive.pagePadding(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.debts),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.customerDebts),
              Tab(text: l10n.paymentHistory),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              // Tab 1: Customer Debts (Pending & Paid Sections)
              debtsAsync.when(
                data: (debts) {
                  final pendingDebts = debts.where((d) => d.remainingBalance > 0).toList();
                  final paidDebts = debts.where((d) => d.remainingBalance == 0).toList();
                  final totalDebtSum = pendingDebts.fold(0.0, (sum, d) => sum + d.remainingBalance);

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
                                color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.8),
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
                                  style: TextStyle(color: Theme.of(context).disabledColor, fontSize: 13.sp),
                                ),
                              ),
                            ),
                          )
                        else
                          ...pendingDebts.map((d) => _buildCustomerDebtCard(context, ref, d, isPending: true)),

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
                                  style: TextStyle(color: Theme.of(context).disabledColor, fontSize: 13.sp),
                                ),
                              ),
                            ),
                          )
                        else
                          ...paidDebts.map((d) => _buildCustomerDebtCard(context, ref, d, isPending: false)),

                        SizedBox(height: 16.h),
                      ],
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Center(child: Text('Error: $err', style: TextStyle(fontSize: 14.sp))),
              ),

              // Tab 2: Payments History
              paymentsAsync.when(
                data: (payments) {
                  if (payments.isEmpty) {
                    return Center(
                      child: Text(
                        l10n.noPaymentHistory,
                        style: TextStyle(color: Theme.of(context).disabledColor, fontSize: 14.sp),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: padding,
                    itemCount: payments.length,
                    itemBuilder: (context, index) {
                      final item = payments[index];
                      final dateStr = dateTimeService.formatDateTime(item.payment.paymentDate);

                      return AppCard(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            '${item.customer.name} - ${item.payment.amount.toStringAsFixed(0)} ${l10n.currency}',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.sp),
                          ),
                          subtitle: Text(item.payment.notes ?? l10n.paymentReceived, style: TextStyle(fontSize: 13.sp)),
                          trailing: Text(
                            dateStr,
                            style: TextStyle(fontSize: 12.sp, color: Theme.of(context).textTheme.bodySmall?.color),
                          ),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Center(child: Text('Error: $err', style: TextStyle(fontSize: 14.sp))),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomerDebtCard(BuildContext context, WidgetRef ref, CustomerDebtSummary d, {required bool isPending}) {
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
                  isPending ? 'Paid: ${d.totalPaid.toStringAsFixed(0)}' : l10n.settled,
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
                icon: Icon(Icons.payment, size: 22.sp, color: Theme.of(context).colorScheme.primary),
                onPressed: () => _showRecordPaymentDialog(context, ref, d),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showRecordPaymentDialog(BuildContext context, WidgetRef ref, CustomerDebtSummary d) {
    final l10n = context.l10n;
    bool isPaidInFull = false;
    final amountController = TextEditingController(text: d.remainingBalance.toStringAsFixed(0));
    final notesController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final remainingAfter = isPaidInFull
                ? 0.0
                : (d.remainingBalance - (double.tryParse(amountController.text.trim()) ?? 0.0)).clamp(0.0, 999999.0);

            return AlertDialog(
              title: Text('${l10n.recordPayment} - ${d.customer.name}', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.paymentStatus,
                        style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 6.h),
                      SegmentedButton<bool>(
                        segments: [
                          ButtonSegment<bool>(
                            value: false,
                            label: Text(l10n.partialPayment, style: TextStyle(fontSize: 13.sp)),
                          ),
                          ButtonSegment<bool>(
                            value: true,
                            label: Text(l10n.paidInFull, style: TextStyle(fontSize: 13.sp)),
                          ),
                        ],
                        selected: {isPaidInFull},
                        onSelectionChanged: (Set<bool> selected) {
                          setDialogState(() {
                            isPaidInFull = selected.first;
                            if (isPaidInFull) {
                              amountController.text = d.remainingBalance.toStringAsFixed(0);
                            }
                          });
                        },
                      ),
                      SizedBox(height: 14.h),
                      AppTextField(
                        label: l10n.paymentAmount,
                        controller: amountController,
                        readOnly: isPaidInFull,
                        keyboardType: TextInputType.number,
                        onChanged: (val) {
                          setDialogState(() {});
                        },
                        validator: (val) {
                          if (val == null || double.tryParse(val) == null) return l10n.invalidNumber;
                          final amt = double.parse(val);
                          if (amt <= 0) return l10n.invalidNumber;
                          return null;
                        },
                      ),
                      SizedBox(height: 8.h),
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(l10n.remainingAmount, style: TextStyle(fontSize: 14.sp)),
                            Text(
                              '${remainingAfter.toStringAsFixed(0)} ${l10n.currency}',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 12.h),
                      AppTextField(
                        label: l10n.notes,
                        controller: notesController,
                        hint: isPaidInFull ? l10n.fullSettlement : l10n.partialPaymentNote,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l10n.cancel, style: TextStyle(fontSize: 14.sp)),
                ),
                AppButton(
                  text: l10n.save,
                  onPressed: () async {
                    if (formKey.currentState?.validate() ?? false) {
                      final amount = isPaidInFull ? d.remainingBalance : double.parse(amountController.text.trim());
                      final notes = notesController.text.trim().isEmpty
                          ? (isPaidInFull ? l10n.fullSettlement : l10n.partialPaymentNote)
                          : notesController.text.trim();

                      await ref.read(recordGeneralPaymentProvider).call(
                        d.customer.id,
                        amount,
                        notes,
                      );
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        SnackbarHelper.showSuccess(context, l10n.paymentSuccess);
                      }
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}
