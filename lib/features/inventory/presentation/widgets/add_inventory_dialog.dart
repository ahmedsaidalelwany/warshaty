import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';
import 'package:warshaty/core/widgets/app_button.dart';
import 'package:warshaty/core/widgets/app_text_field.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/inventory/presentation/cubit/inventory_cubit.dart';

void showAddInventoryDialog(BuildContext context, {InventoryItemEntity? existing}) {
  final l10n = context.l10n;
  final isEdit = existing != null;
  final nameController = TextEditingController(text: existing?.name);
  final codeController = TextEditingController(text: existing?.partNumber);
  final qtyController = TextEditingController(text: existing?.quantity.toString() ?? '1');
  final minQtyController = TextEditingController(text: existing?.minQuantity.toString() ?? '2');
  final buyPriceController = TextEditingController(text: existing?.purchasePrice.toString() ?? '0');
  final sellPriceController = TextEditingController(text: existing?.sellingPrice.toString() ?? '0');
  final formKey = GlobalKey<FormState>();

  showDialog<void>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        title: Text(isEdit ? l10n.editPartTitle : l10n.addPartTitle, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(
                  label: l10n.partName,
                  controller: nameController,
                  validator: (val) => val == null || val.trim().isEmpty ? l10n.requiredField : null,
                ),
                AppTextField(
                  label: l10n.partNumber,
                  controller: codeController,
                ),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: l10n.currentStock,
                        controller: qtyController,
                        keyboardType: TextInputType.number,
                        validator: (val) => val == null || int.tryParse(val) == null ? l10n.invalidNumber : null,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: AppTextField(
                        label: l10n.minQuantity,
                        controller: minQtyController,
                        keyboardType: TextInputType.number,
                        validator: (val) => val == null || int.tryParse(val) == null ? l10n.invalidNumber : null,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: l10n.purchasePrice,
                        controller: buyPriceController,
                        keyboardType: TextInputType.number,
                        validator: (val) => val == null || double.tryParse(val) == null ? l10n.invalidNumber : null,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: AppTextField(
                        label: l10n.sellingPrice,
                        controller: sellPriceController,
                        keyboardType: TextInputType.number,
                        validator: (val) => val == null || double.tryParse(val) == null ? l10n.invalidNumber : null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          if (isEdit)
            IconButton(
              icon: Icon(Icons.delete_outline, size: 22.sp),
              onPressed: () async {
                await context.read<InventoryCubit>().delete(existing.id);
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                }
              },
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel, style: TextStyle(fontSize: 14.sp)),
          ),
          AppButton(
            text: l10n.save,
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                final params = InventoryItemParams(
                  name: nameController.text.trim(),
                  partNumber: codeController.text.trim().isEmpty ? null : codeController.text.trim(),
                  quantity: int.parse(qtyController.text.trim()),
                  minQuantity: int.parse(minQtyController.text.trim()),
                  purchasePrice: double.parse(buyPriceController.text.trim()),
                  sellingPrice: double.parse(sellPriceController.text.trim()),
                );

                if (isEdit) {
                  await context.read<InventoryCubit>().updateItem(existing.id, params);
                } else {
                  await context.read<InventoryCubit>().add(params);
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
