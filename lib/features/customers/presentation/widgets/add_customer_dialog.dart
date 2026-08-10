import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/snackbar_helper.dart';
import '../../domain/entities/customer_entity.dart';
import '../providers/customer_providers.dart';

/// Shows a dialog to add or edit a customer.
///
/// Extracted from the global function in customers_screen.dart.
/// Accepts an optional [existing] customer entity for edit mode.
void showAddCustomerDialog(BuildContext context, WidgetRef ref, [CustomerEntity? existing]) {
  final l10n = context.l10n;
  final isEdit = existing != null;
  final nameController = TextEditingController(text: existing?.name);
  final phoneController = TextEditingController(text: existing?.phone);
  final addressController = TextEditingController(text: existing?.address);
  final notesController = TextEditingController(text: existing?.notes);
  final formKey = GlobalKey<FormState>();

  showDialog(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        title: Text(
          isEdit ? l10n.editCustomerTitle : l10n.addCustomerTitle,
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(
                  label: l10n.customerName,
                  controller: nameController,
                  validator: (val) => val == null || val.trim().isEmpty ? l10n.requiredField : null,
                ),
                AppTextField(
                  label: l10n.phone,
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  validator: (val) => val == null || val.trim().isEmpty ? l10n.requiredField : null,
                ),
                AppTextField(
                  label: l10n.address,
                  controller: addressController,
                ),
                AppTextField(
                  label: l10n.notes,
                  controller: notesController,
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
                final params = CustomerParams(
                  name: nameController.text.trim(),
                  phone: phoneController.text.trim(),
                  address: addressController.text.trim().isEmpty ? null : addressController.text.trim(),
                  notes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
                );

                if (isEdit) {
                  await ref.read(updateCustomerProvider).call(existing.id, params);
                } else {
                  await ref.read(addCustomerProvider).call(params);
                }

                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  SnackbarHelper.showSuccess(context, l10n.success);
                }
              }
            },
          ),
        ],
      );
    },
  );
}
