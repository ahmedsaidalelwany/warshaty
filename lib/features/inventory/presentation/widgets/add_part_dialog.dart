import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';
import 'package:warshaty/core/widgets/app_button.dart';
import 'package:warshaty/core/widgets/app_text_field.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';

class AddPartDialog extends StatefulWidget {
  const AddPartDialog({
    required this.items,
    required this.onPartAdded,
    super.key,
  });

  final List<InventoryItemEntity> items;
  final void Function(InventoryItemEntity item, int quantity, double unitPrice)
  onPartAdded;

  @override
  State<AddPartDialog> createState() => _AddPartDialogState();
}

class _AddPartDialogState extends State<AddPartDialog> {
  final _formKey = GlobalKey<FormState>();
  late InventoryItemEntity _selectedItem;
  late TextEditingController _qtyController;
  late TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    _selectedItem = widget.items.first;
    _qtyController = TextEditingController(text: '1');
    _priceController = TextEditingController(
      text: _selectedItem.sellingPrice.toString(),
    );
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      title: Text(
        l10n.addPartToRepair,
        style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<InventoryItemEntity>(
              initialValue: _selectedItem,
              decoration: InputDecoration(labelText: l10n.selectPart),
              items: widget.items.map((item) {
                return DropdownMenuItem<InventoryItemEntity>(
                  value: item,
                  child: Text(
                    '${item.name} (${item.quantity} in stock)',
                    style: TextStyle(fontSize: 14.sp),
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedItem = val;
                    _priceController.text = val.sellingPrice.toString();
                  });
                }
              },
            ),
            SizedBox(height: 12.h),
            AppTextField(
              label: l10n.quantity,
              controller: _qtyController,
              keyboardType: TextInputType.number,
              validator: (val) {
                if (val == null || int.tryParse(val) == null)
                  return l10n.invalidNumber;
                final qty = int.parse(val);
                if (qty <= 0 || qty > _selectedItem.quantity)
                  return l10n.insufficientStock;
                return null;
              },
            ),
            AppTextField(
              label: l10n.unitPrice,
              controller: _priceController,
              keyboardType: TextInputType.number,
              validator: (val) => val == null || double.tryParse(val) == null
                  ? l10n.invalidNumber
                  : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel, style: TextStyle(fontSize: 14.sp)),
        ),
        AppButton(
          text: l10n.add,
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              final qty = int.parse(_qtyController.text.trim());
              final price = double.parse(_priceController.text.trim());
              widget.onPartAdded(_selectedItem, qty, price);
              Navigator.pop(context);
            }
          },
        ),
      ],
    );
  }
}
