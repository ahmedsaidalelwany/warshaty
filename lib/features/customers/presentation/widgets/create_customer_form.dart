import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';
import 'package:warshaty/core/widgets/app_button.dart';
import 'package:warshaty/core/widgets/app_text_field.dart';
import 'package:warshaty/core/widgets/snackbar_helper.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';
import 'package:warshaty/features/customers/presentation/cubit/customers_cubit.dart';

class CreateCustomerForm extends StatefulWidget {
  const CreateCustomerForm({required this.onSuccess, super.key});

  final VoidCallback onSuccess;

  @override
  State<CreateCustomerForm> createState() => _CreateCustomerFormState();
}

class _CreateCustomerFormState extends State<CreateCustomerForm> {
  final _customerFormKey = GlobalKey<FormState>();
  final _custNameController = TextEditingController();
  final _custPhoneController = TextEditingController();
  final _custAddressController = TextEditingController();
  final _custNotesController = TextEditingController();

  @override
  void dispose() {
    _custNameController.dispose();
    _custPhoneController.dispose();
    _custAddressController.dispose();
    _custNotesController.dispose();
    super.dispose();
  }

  Future<void> _saveCustomer() async {
    final l10n = context.l10n;
    if (_customerFormKey.currentState?.validate() ?? false) {
      final params = CustomerParams(
        name: _custNameController.text.trim(),
        phone: _custPhoneController.text.trim(),
        address: _custAddressController.text.trim(),
        notes: _custNotesController.text.trim(),
      );

      context.read<CustomersCubit>().add(params);

      _custNameController.clear();
      _custPhoneController.clear();
      _custAddressController.clear();
      _custNotesController.clear();

      widget.onSuccess();

      if (mounted) {
        SnackbarHelper.showSuccess(context, l10n.success);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Form(
      key: _customerFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.addCustomerTitle,
            style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16.h),
          AppTextField(
            label: l10n.customerName,
            controller: _custNameController,
            prefixIcon: Icons.person_outlined,
            validator: (val) =>
                val == null || val.trim().isEmpty ? l10n.requiredField : null,
          ),
          AppTextField(
            label: l10n.phone,
            controller: _custPhoneController,
            keyboardType: TextInputType.phone,
            prefixIcon: Icons.phone_outlined,
            validator: (val) =>
                val == null || val.trim().isEmpty ? l10n.requiredField : null,
          ),
          AppTextField(
            label: l10n.address,
            controller: _custAddressController,
            prefixIcon: Icons.location_on_outlined,
          ),
          AppTextField(
            label: l10n.notes,
            controller: _custNotesController,
            prefixIcon: Icons.notes_outlined,
          ),
          SizedBox(height: 24.h),
          SizedBox(
            width: double.infinity,
            child: AppButton(
              text: l10n.save,
              icon: Icons.person_add_rounded,
              onPressed: _saveCustomer,
            ),
          ),
        ],
      ),
    );
  }
}
