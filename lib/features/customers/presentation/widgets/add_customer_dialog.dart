import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';
import 'package:warshaty/core/widgets/app_button.dart';
import 'package:warshaty/core/widgets/app_text_field.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';
import 'package:warshaty/features/customers/presentation/cubit/customers_cubit.dart';

/// Shows a dialog to add or edit a customer.
///
/// Extracted from the global function in customers_screen.dart.
/// Accepts an optional [existing] customer entity for edit mode.
void showAddCustomerDialog(BuildContext context, {CustomerEntity? existing}) {
  final l10n = context.l10n;
  final isEdit = existing != null;
  final nameController = TextEditingController(text: existing?.name);
  final phoneController = TextEditingController(text: existing?.phone);
  final addressController = TextEditingController(text: existing?.address);
  final notesController = TextEditingController(text: existing?.notes);
  final formKey = GlobalKey<FormState>();

  showDialog<void>(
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
                  validator: (val) => val == null || val.trim().isEmpty
                      ? l10n.requiredField
                      : null,
                ),
                AppTextField(
                  label: l10n.phone,
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  validator: (val) => val == null || val.trim().isEmpty
                      ? l10n.requiredField
                      : null,
                ),
                AppTextField(
                  label: l10n.address,
                  controller: addressController,
                ),
                AppTextField(label: l10n.notes, controller: notesController),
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
                  address: addressController.text.trim().isEmpty
                      ? null
                      : addressController.text.trim(),
                  notes: notesController.text.trim().isEmpty
                      ? null
                      : notesController.text.trim(),
                );

                final customersCubit = context.read<CustomersCubit>();

                if (isEdit) {
                  await customersCubit.update(existing.id, params);
                } else {
                  await customersCubit.add(params);
                }

                if (ctx.mounted) {
                  Navigator.pop(ctx);
                }
              }
            },
          ),
        ],
      );
    },
  );
}
