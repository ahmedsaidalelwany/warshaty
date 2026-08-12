import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';
import 'package:warshaty/core/utils/responsive.dart';
import 'package:warshaty/core/widgets/app_card.dart';
import 'package:warshaty/core/widgets/app_text_field.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';
import 'package:warshaty/features/customers/presentation/cubit/customers_cubit.dart';
import 'package:warshaty/features/customers/presentation/cubit/customers_state.dart';
import 'package:warshaty/features/customers/presentation/widgets/add_customer_dialog.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTablet = Responsive.isTablet(context);
    final padding = Responsive.pagePadding(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.customerList)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddCustomerDialog(context),
        icon: Icon(Icons.person_add_rounded, size: 22.sp),
        label: Text(
          l10n.addCustomer,
          style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: padding,
          child: Column(
            children: [
              AppTextField(
                label: '',
                hint: l10n.searchCustomer,
                controller: _searchController,
                prefixIcon: Icons.search_rounded,
                onChanged: (val) {
                  context.read<CustomersCubit>().search(val);
                },
              ),
              SizedBox(height: 16.h),
              Expanded(
                child: BlocBuilder<CustomersCubit, CustomersState>(
                  builder: (context, state) {
                    if (state is CustomersLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is CustomersError) {
                      return Center(
                        child: Text(
                          context.l10n.errorMessage(state.message),
                          style: TextStyle(fontSize: 14.sp),
                        ),
                      );
                    } else if (state is CustomersLoaded) {
                      final customers = state.customers;
                      if (customers.isEmpty) {
                        return Center(
                          child: Text(
                            l10n.noCustomers,
                            style: TextStyle(
                              color: Theme.of(context).disabledColor,
                              fontSize: 14.sp,
                            ),
                          ),
                        );
                      }

                      if (isTablet) {
                        return GridView.builder(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 2.8,
                                crossAxisSpacing: 12.w,
                                mainAxisSpacing: 12.h,
                              ),
                          itemCount: customers.length,
                          itemBuilder: (context, index) =>
                              _buildCustomerItem(context, customers[index]),
                        );
                      }

                      return ListView.builder(
                        itemCount: customers.length,
                        itemBuilder: (context, index) =>
                            _buildCustomerItem(context, customers[index]),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomerItem(BuildContext context, CustomerEntity customer) {
    final l10n = context.l10n;
    return AppCard(
      onTap: () => context.push('/customers/details/${customer.id}'),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(
          backgroundColor: Theme.of(
            context,
          ).colorScheme.primary.withValues(alpha: 0.15),
          child: Text(
            customer.name.isEmpty
                ? l10n.customerInitial
                : customer.name.substring(0, 1).toUpperCase(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16.sp,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        title: Text(
          customer.name,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.sp),
        ),
        subtitle: Text(customer.phone, style: TextStyle(fontSize: 13.sp)),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: Theme.of(context).disabledColor,
          size: 20.sp,
        ),
      ),
    );
  }
}
