import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';
import 'package:warshaty/features/customers/presentation/cubit/customers_cubit.dart';
import 'package:warshaty/features/customers/presentation/cubit/customers_state.dart';

class CustomerSelectorRow extends StatelessWidget {
  const CustomerSelectorRow({
    required this.selectedCustomerId,
    required this.onCustomerSelected,
    required this.onAddCustomerPressed,
    super.key,
  });

  final int? selectedCustomerId;
  final ValueChanged<int?> onCustomerSelected;
  final VoidCallback onAddCustomerPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Row(
      children: [
        Expanded(
          child: BlocBuilder<CustomersCubit, CustomersState>(
            builder: (context, state) {
              if (state is CustomersLoading || state is CustomersInitial) {
                return const LinearProgressIndicator();
              } else if (state is CustomersError) {
                return Text(
                  context.l10n.errorMessage(state.message),
                  style: TextStyle(fontSize: 14.sp),
                );
              } else if (state is CustomersLoaded) {
                final customers = state.customers;
                return DropdownButtonFormField<int>(
                  initialValue: selectedCustomerId,
                  decoration: InputDecoration(
                    labelText: l10n.selectCustomer,
                    prefixIcon: Icon(Icons.person_outlined, size: 20.sp),
                  ),
                  items: customers.map((c) {
                    return DropdownMenuItem<int>(
                      value: c.id,
                      child: Text(
                        '${c.name} (${c.phone})',
                        style: TextStyle(fontSize: 14.sp),
                      ),
                    );
                  }).toList(),
                  onChanged: onCustomerSelected,
                  validator: (val) => val == null ? l10n.requiredField : null,
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
        SizedBox(width: 8.w),
        IconButton.filled(
          style: IconButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14.r),
            ),
            padding: EdgeInsets.all(14.w),
          ),
          icon: Icon(Icons.add_rounded, color: Colors.white, size: 20.sp),
          tooltip: l10n.addCustomerQuick,
          onPressed: onAddCustomerPressed,
        ),
      ],
    );
  }
}
