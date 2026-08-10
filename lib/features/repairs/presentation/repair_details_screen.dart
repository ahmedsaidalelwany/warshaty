import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/services/datetime_service.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/snackbar_helper.dart';
import '../../customers/domain/entities/customer_entity.dart';
import '../domain/entities/repair_entity.dart';
import '../domain/entities/repair_status.dart';
import 'providers/repair_providers.dart';

class RepairDetailsScreen extends ConsumerWidget {
  final int repairId;

  const RepairDetailsScreen({super.key, required this.repairId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dateTimeService = ref.watch(dateTimeServiceProvider);
    final repairAsync = ref.watch(repairDetailsStreamProvider(repairId));
    final isTablet = Responsive.isTablet(context);
    final padding = Responsive.pagePadding(context);

    return repairAsync.when(
      data: (repair) {
        if (repair == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(l10n.repairNotFound, style: TextStyle(fontSize: 14.sp))),
          );
        }

        final customer = repair.customer;
        final parts = repair.parts;
        final payments = repair.payments;

        return Scaffold(
          appBar: AppBar(
            title: Text('${l10n.repairDetails} #${repair.id}'),
            actions: [
              IconButton(
                icon: Icon(Icons.delete_outline, size: 22.sp),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(l10n.delete, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
                      content: Text(l10n.deleteConfirm, style: TextStyle(fontSize: 14.sp)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(l10n.cancel, style: TextStyle(fontSize: 14.sp)),
                        ),
                        TextButton(
                          onPressed: () async {
                            await ref.read(deleteRepairProvider).call(repair.id);
                            if (ctx.mounted) {
                              Navigator.pop(ctx);
                              context.pop();
                              SnackbarHelper.showSuccess(context, l10n.success);
                            }
                          },
                          child: Text(l10n.delete, style: TextStyle(fontSize: 14.sp)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: padding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Minimalist Repair Header Card
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(24.w),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              repair.bikeModel,
                              style: TextStyle(
                                fontSize: isTablet ? 24.sp : 20.sp,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            ),
                            Text(
                              dateTimeService.formatDate(repair.createdAt),
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                        if (repair.bikePlate != null && repair.bikePlate!.isNotEmpty) ...[
                          SizedBox(height: 4.h),
                          Text(
                            '${l10n.bikePlate}: ${repair.bikePlate}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.8),
                              fontSize: 13.sp,
                            ),
                          ),
                        ],
                        SizedBox(height: 16.h),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.onPrimary,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<RepairStatus>(
                              value: repair.status,
                              isExpanded: true,
                              icon: Icon(Icons.keyboard_arrow_down, color: Theme.of(context).colorScheme.primary),
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                              items: [
                                DropdownMenuItem(value: RepairStatus.pending, child: Text(l10n.statusPending)),
                                DropdownMenuItem(value: RepairStatus.inProgress, child: Text(l10n.statusInProgress)),
                                DropdownMenuItem(value: RepairStatus.completed, child: Text(l10n.statusCompleted)),
                                DropdownMenuItem(value: RepairStatus.delivered, child: Text(l10n.statusDelivered)),
                              ],
                              onChanged: (newStatus) async {
                                if (newStatus != null) {
                                  final params = RepairParams(
                                    customerId: repair.customer.id,
                                    bikeModel: repair.bikeModel,
                                    bikePlate: repair.bikePlate,
                                    problemDescription: repair.problemDescription,
                                    laborCost: repair.laborCost,
                                    status: newStatus,
                                    createdAt: repair.createdAt,
                                    notes: repair.notes,
                                  );
                                  await ref.read(updateRepairProvider).call(repair.id, params);
                                  if (context.mounted) {
                                    SnackbarHelper.showSuccess(context, l10n.success);
                                  }
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16.h),

                  // Customer Info Card
                  AppCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.person_rounded, size: 28.sp),
                      title: Text(customer.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.sp)),
                      subtitle: Text(customer.phone, style: TextStyle(fontSize: 13.sp)),
                      trailing: Icon(Icons.chevron_right_rounded, size: 20.sp),
                    ),
                  ),

                  SizedBox(height: 16.h),

                  // Problem Description Card
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.problemDescription, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp)),
                        SizedBox(height: 6.h),
                        Text(repair.problemDescription, style: TextStyle(fontSize: 15.sp)),
                      ],
                    ),
                  ),

                  SizedBox(height: 20.h),

                  // Used Parts List
                  Text(
                    '${l10n.usedParts} (${parts.length})',
                    style: TextStyle(fontSize: isTablet ? 20.sp : 16.sp, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8.h),

                  if (parts.isEmpty)
                    AppCard(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(12.w),
                          child: Text(l10n.noPartsRecorded, style: TextStyle(color: Theme.of(context).disabledColor, fontSize: 13.sp)),
                        ),
                      ),
                    )
                  else
                    ...parts.map((p) {
                      return AppCard(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(p.partName, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.sp)),
                          subtitle: Text('${p.quantity} x ${p.unitPrice.toStringAsFixed(0)} ${l10n.currency}', style: TextStyle(fontSize: 13.sp)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${p.totalPrice.toStringAsFixed(0)} ${l10n.currency}',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
                              ),
                              IconButton(
                                icon: Icon(Icons.close, size: 20.sp, color: Theme.of(context).colorScheme.error),
                                onPressed: () async {
                                  await ref.read(removeRepairPartProvider).call(p.id);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                  SizedBox(height: 20.h),

                  // Cost & Financial Summary Card
                  AppCard(
                    color: Theme.of(context).colorScheme.surfaceContainerHigh,
                    child: Column(
                      children: [
                        _buildSummaryRow(l10n.laborCost, '${repair.laborCost.toStringAsFixed(0)} ${l10n.currency}'),
                        SizedBox(height: 8.h),
                        _buildSummaryRow(l10n.partsCost, '${repair.partsCost.toStringAsFixed(0)} ${l10n.currency}'),
                        Divider(height: 20.h),
                        _buildSummaryRow(l10n.totalCost, '${repair.totalCost.toStringAsFixed(0)} ${l10n.currency}', isBold: true),
                        SizedBox(height: 8.h),
                        _buildSummaryRow(l10n.paidAmount, '${repair.paidAmount.toStringAsFixed(0)} ${l10n.currency}'),
                        SizedBox(height: 8.h),
                        _buildSummaryRow(l10n.remainingAmount, '${repair.remainingAmount.toStringAsFixed(0)} ${l10n.currency}', isBold: true),
                      ],
                    ),
                  ),

                  SizedBox(height: 20.h),

                  // Record Payment Button
                  if (repair.remainingAmount > 0)
                    SizedBox(
                      width: double.infinity,
                      child: AppButton(
                        text: l10n.recordPayment,
                        icon: Icons.payments_rounded,
                        onPressed: () => _showRecordPaymentDialog(context, ref, repair, customer),
                      ),
                    ),

                  SizedBox(height: 24.h),

                  // Repair Payment History Log
                  Text(
                    '${l10n.paymentHistory} (${payments.length})',
                    style: TextStyle(fontSize: isTablet ? 20.sp : 16.sp, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8.h),

                  if (payments.isEmpty)
                    AppCard(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(12.w),
                          child: Text(l10n.noPaymentHistory, style: TextStyle(color: Theme.of(context).disabledColor, fontSize: 13.sp)),
                        ),
                      ),
                    )
                  else
                    ...payments.map((pm) {
                      return AppCard(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            '${pm.amount.toStringAsFixed(0)} ${l10n.currency}',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.sp),
                          ),
                          subtitle: Text(pm.notes ?? l10n.paymentReceived, style: TextStyle(fontSize: 13.sp)),
                          trailing: Text(
                            dateTimeService.formatDate(pm.paymentDate),
                            style: TextStyle(fontSize: 12.sp, color: Theme.of(context).textTheme.bodySmall?.color),
                          ),
                        ),
                      );
                    }),

                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ),
        );
      },
      loading: () => Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator())),
      error: (err, stack) => Scaffold(appBar: AppBar(), body: Center(child: Text('Error: $err', style: TextStyle(fontSize: 14.sp)))),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: isBold ? 15.sp : 14.sp)),
        Text(
          value,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            fontSize: isBold ? 16.sp : 14.sp,
          ),
        ),
      ],
    );
  }

  void _showRecordPaymentDialog(BuildContext context, WidgetRef ref, RepairEntity repair, CustomerEntity customer) {
    final l10n = context.l10n;
    bool isPaidInFull = false;
    final amountController = TextEditingController(text: repair.remainingAmount.toStringAsFixed(0));
    final notesController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final remainingAfter = isPaidInFull
                ? 0.0
                : (repair.remainingAmount - (double.tryParse(amountController.text.trim()) ?? 0.0)).clamp(0.0, 999999.0);

            return AlertDialog(
              title: Text(l10n.recordPayment, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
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
                              amountController.text = repair.remainingAmount.toStringAsFixed(0);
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
                        onChanged: (_) => setDialogState(() {}),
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
                                color: remainingAfter > 0 ? Theme.of(context).colorScheme.error : Theme.of(context).textTheme.bodyLarge?.color,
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
                      final amount = isPaidInFull ? repair.remainingAmount : double.parse(amountController.text.trim());
                      final notes = notesController.text.trim().isEmpty
                          ? (isPaidInFull ? l10n.fullSettlement : l10n.partialPaymentNote)
                          : notesController.text.trim();

                      await ref.read(addRepairPaymentProvider).call(
                        repair.id,
                        customer.id,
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
