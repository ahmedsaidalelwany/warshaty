import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:warshaty/core/di/injection_container.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';
import 'package:warshaty/core/services/datetime_service.dart';
import 'package:warshaty/core/utils/responsive.dart';
import 'package:warshaty/core/widgets/app_card.dart';
import 'package:warshaty/core/widgets/snackbar_helper.dart';
import 'package:warshaty/features/customers/presentation/cubit/customer_details_cubit.dart';
import 'package:warshaty/features/customers/presentation/cubit/customer_details_state.dart';
import 'package:warshaty/features/customers/presentation/widgets/add_customer_dialog.dart';
import 'package:warshaty/features/debts/presentation/cubit/debts_cubit.dart';
import 'package:warshaty/features/debts/presentation/widgets/record_payment_dialog.dart';

class CustomerDetailsScreen extends StatefulWidget {
  const CustomerDetailsScreen({required this.customerId, super.key});

  final int customerId;

  @override
  State<CustomerDetailsScreen> createState() => _CustomerDetailsScreenState();
}

class _CustomerDetailsScreenState extends State<CustomerDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dateTimeService = sl<DateTimeService>();
    final isTablet = Responsive.isTablet(context);
    final padding = Responsive.pagePadding(context);

    return BlocBuilder<CustomerDetailsCubit, CustomerDetailsState>(
      builder: (context, state) {
        if (state is CustomerDetailsLoading) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        } else if (state is CustomerDetailsError) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Text(
                context.l10n.errorMessage(state.message),
                style: TextStyle(fontSize: 14.sp),
              ),
            ),
          );
        } else if (state is CustomerDetailsLoaded) {
          final profile = state.profile;
          final customer = profile.customer;
          final customerRepairs = profile.repairs;
          final customerPayments = profile.payments;

          final totalDebtRemaining = profile.totalRemainingDebt;

          return Scaffold(
            appBar: AppBar(
              title: Text(customer.name),
              actions: [
                IconButton(
                  icon: Icon(Icons.edit_outlined, size: 22.sp),
                  onPressed: () =>
                      showAddCustomerDialog(context, existing: customer),
                ),
              ],
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: padding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Customer Profile Card
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(24.w),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 36.r,
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.onPrimary,
                            child: Text(
                              customer.name.isEmpty
                                  ? l10n.customerInitial
                                  : customer.name.substring(0, 1).toUpperCase(),
                              style: TextStyle(
                                fontSize: 28.sp,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  customer.name,
                                  style: TextStyle(
                                    fontSize: isTablet ? 22.sp : 18.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onPrimary,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.phone_rounded,
                                      size: 14.sp,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onPrimary
                                          .withValues(alpha: 0.8),
                                    ),
                                    SizedBox(width: 4.w),
                                    Text(
                                      customer.phone,
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onPrimary
                                            .withValues(alpha: 0.8),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.sp,
                                      ),
                                    ),
                                  ],
                                ),
                                if (customer.address != null &&
                                    customer.address!.isNotEmpty) ...[
                                  SizedBox(height: 2.h),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.location_on_rounded,
                                        size: 14.sp,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onPrimary
                                            .withValues(alpha: 0.8),
                                      ),
                                      SizedBox(width: 4.w),
                                      Expanded(
                                        child: Text(
                                          customer.address!,
                                          style: TextStyle(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onPrimary
                                                .withValues(alpha: 0.8),
                                            fontSize: 13.sp,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20.h),

                    // Quick Actions
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              context.push(
                                '/repairs/create?customerId=${customer.id}',
                              );
                            },
                            icon: const Icon(Icons.build),
                            label: Text(l10n.newWorkOrder),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.primaryContainer,
                              foregroundColor: Theme.of(
                                context,
                              ).colorScheme.onPrimaryContainer,
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: totalDebtRemaining <= 0
                                ? null
                                : () async {
                                    await showDialog<void>(
                                      context: context,
                                      builder: (ctx) => RecordPaymentDialog(
                                        customerName: customer.name,
                                        remainingBalance: totalDebtRemaining,
                                        onSave: (amount, notes) async {
                                          final debtsCubit = sl<DebtsCubit>();
                                          await debtsCubit.recordPayment(
                                            customer.id,
                                            amount,
                                            notes,
                                          );
                                          debtsCubit.close();

                                          if (ctx.mounted) {
                                            Navigator.pop(ctx);
                                            SnackbarHelper.showSuccess(
                                              context,
                                              l10n.paymentSuccess,
                                            );
                                            // Refresh the profile to reflect new payment
                                            context
                                                .read<CustomerDetailsCubit>()
                                                .loadProfile();
                                          }
                                        },
                                      ),
                                    );
                                  },
                            icon: const Icon(Icons.payment),
                            label: Text(l10n.recordPayment),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.secondaryContainer,
                              foregroundColor: Theme.of(
                                context,
                              ).colorScheme.onSecondaryContainer,
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 20.h),

                    // Debt Summary Card
                    AppCard(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.remainingAmount,
                                style: TextStyle(fontSize: 14.sp),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                '${totalDebtRemaining.toStringAsFixed(0)} ${l10n.currency}',
                                style: TextStyle(
                                  fontSize: 22.sp,
                                  fontWeight: FontWeight.bold,
                                  color: totalDebtRemaining > 0
                                      ? Theme.of(context).colorScheme.error
                                      : null,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                l10n.totalPaid,
                                style: TextStyle(fontSize: 14.sp),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                '${profile.totalPaid.toStringAsFixed(0)} ${l10n.currency}',
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 24.h),

                    // Customer Repairs History
                    Text(
                      '${l10n.repairs} (${customerRepairs.length})',
                      style: TextStyle(
                        fontSize: isTablet ? 20.sp : 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8.h),

                    if (customerRepairs.isEmpty)
                      AppCard(
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(16.w),
                            child: Text(
                              l10n.noActiveRepairs,
                              style: TextStyle(
                                color: Theme.of(context).disabledColor,
                                fontSize: 13.sp,
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      ...customerRepairs.map((r) {
                        return AppCard(
                          onTap: () => context.push('/repairs/details/${r.id}'),
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              r.bikeModel,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15.sp,
                              ),
                            ),
                            subtitle: Text(
                              r.problemDescription,
                              style: TextStyle(fontSize: 13.sp),
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${r.totalCost.toStringAsFixed(0)} ${l10n.currency}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.sp,
                                  ),
                                ),
                                Text(
                                  r.status.name,
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: Theme.of(
                                      context,
                                    ).textTheme.bodySmall?.color,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),

                    SizedBox(height: 24.h),

                    // Payments Log History
                    Text(
                      '${l10n.paymentHistory} (${customerPayments.length})',
                      style: TextStyle(
                        fontSize: isTablet ? 20.sp : 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8.h),

                    if (customerPayments.isEmpty)
                      AppCard(
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(16.w),
                            child: Text(
                              l10n.noPaymentHistory,
                              style: TextStyle(
                                color: Theme.of(context).disabledColor,
                                fontSize: 13.sp,
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      ...customerPayments.map((p) {
                        return AppCard(
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              '${p.payment.amount.toStringAsFixed(0)} ${l10n.currency}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15.sp,
                              ),
                            ),
                            subtitle: Text(
                              p.payment.notes ?? l10n.paymentReceived,
                              style: TextStyle(fontSize: 13.sp),
                            ),
                            trailing: Text(
                              dateTimeService.formatDate(p.payment.paymentDate),
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.color,
                              ),
                            ),
                          ),
                        );
                      }),

                    SizedBox(height: 24.h),

                    // Scheduled Payments History
                    Text(
                      l10n.scheduledPaymentsWithCount(
                        profile.scheduledPayments.length,
                      ),
                      style: TextStyle(
                        fontSize: isTablet ? 20.sp : 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8.h),

                    if (profile.scheduledPayments.isEmpty)
                      AppCard(
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(16.w),
                            child: Text(
                              l10n.noScheduledPayments,
                              style: TextStyle(
                                color: Theme.of(context).disabledColor,
                                fontSize: 13.sp,
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      ...profile.scheduledPayments.map((p) {
                        final isOverdue =
                            p.dueDate.isBefore(DateTime.now()) &&
                            p.status.name != 'paid';
                        return AppCard(
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              '${p.amount.toStringAsFixed(0)} ${l10n.currency}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15.sp,
                                color: isOverdue
                                    ? Theme.of(context).colorScheme.error
                                    : null,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (p.notes != null)
                                  Text(
                                    p.notes!,
                                    style: TextStyle(fontSize: 13.sp),
                                  ),
                                Text(
                                  'Due: ${dateTimeService.formatDate(p.dueDate)}',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: isOverdue
                                        ? Theme.of(context).colorScheme.error
                                        : null,
                                    fontWeight: isOverdue
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                            trailing: p.status.name == 'paid'
                                ? Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                    size: 24.sp,
                                  )
                                : ElevatedButton(
                                    onPressed: () {
                                      final debtsCubit = sl<DebtsCubit>();
                                      debtsCubit
                                          .confirmScheduledPayment(p.id)
                                          .then((_) {
                                            if (context.mounted) {
                                              SnackbarHelper.showSuccess(
                                                context,
                                                l10n.paymentConfirmed,
                                              );
                                              context
                                                  .read<CustomerDetailsCubit>()
                                                  .loadProfile();
                                            }
                                          });
                                    },
                                    child: Text(l10n.confirm),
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
        }
        return const SizedBox.shrink();
      },
    );
  }
}
