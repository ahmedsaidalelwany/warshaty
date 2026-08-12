import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';
import 'package:warshaty/core/widgets/app_button.dart';
import 'package:warshaty/core/widgets/app_text_field.dart';

class RecordPaymentDialog extends StatefulWidget {
  const RecordPaymentDialog({
    required this.customerName,
    required this.remainingBalance,
    required this.onSave,
    super.key,
  });

  final String customerName;
  final double remainingBalance;
  final Future<void> Function(double amount, String notes) onSave;

  @override
  State<RecordPaymentDialog> createState() => _RecordPaymentDialogState();
}

class _RecordPaymentDialogState extends State<RecordPaymentDialog> {
  bool isPaidInFull = false;
  late final TextEditingController amountController;
  final notesController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    amountController = TextEditingController(
      text: widget.remainingBalance.toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    amountController.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final remainingAfter = isPaidInFull
        ? 0.0
        : (widget.remainingBalance -
                  (double.tryParse(amountController.text.trim()) ?? 0.0))
              .clamp(0.0, 999999.0);

    return AlertDialog(
      title: Text(
        '${l10n.recordPayment} - ${widget.customerName}',
        style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
      ),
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
                    label: Text(
                      l10n.partialPayment,
                      style: TextStyle(fontSize: 13.sp),
                    ),
                  ),
                  ButtonSegment<bool>(
                    value: true,
                    label: Text(
                      l10n.paidInFull,
                      style: TextStyle(fontSize: 13.sp),
                    ),
                  ),
                ],
                selected: {isPaidInFull},
                onSelectionChanged: (Set<bool> selected) {
                  setState(() {
                    isPaidInFull = selected.first;
                    if (isPaidInFull) {
                      amountController.text = widget.remainingBalance
                          .toStringAsFixed(0);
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
                  setState(() {});
                },
                validator: (val) {
                  if (val == null || double.tryParse(val) == null)
                    return l10n.invalidNumber;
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
                    Text(
                      l10n.remainingAmount,
                      style: TextStyle(fontSize: 14.sp),
                    ),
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
                hint: isPaidInFull
                    ? l10n.fullSettlement
                    : l10n.partialPaymentNote,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel, style: TextStyle(fontSize: 14.sp)),
        ),
        AppButton(
          text: l10n.save,
          onPressed: () async {
            if (formKey.currentState?.validate() ?? false) {
              final amount = isPaidInFull
                  ? widget.remainingBalance
                  : double.parse(amountController.text.trim());
              final notes = notesController.text.trim().isEmpty
                  ? (isPaidInFull
                        ? l10n.fullSettlement
                        : l10n.partialPaymentNote)
                  : notesController.text.trim();

              await widget.onSave(amount, notes);
            }
          },
        ),
      ],
    );
  }
}
