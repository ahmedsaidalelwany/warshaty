import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:warshaty/core/di/injection_container.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';
import 'package:warshaty/core/services/datetime_service.dart';
import 'package:warshaty/core/utils/responsive.dart';
import 'package:warshaty/core/widgets/app_card.dart';
import 'package:warshaty/core/widgets/app_text_field.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/presentation/cubit/repairs_cubit.dart';
import 'package:warshaty/features/repairs/presentation/cubit/repairs_state.dart';

class RepairsScreen extends StatefulWidget {
  const RepairsScreen({super.key});

  @override
  State<RepairsScreen> createState() => _RepairsScreenState();
}

class _RepairsScreenState extends State<RepairsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _statusFilter = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _getStatusLabel(BuildContext context, String status) {
    final l10n = context.l10n;
    switch (status) {
      case 'pending':
        return l10n.statusPending;
      case 'in_progress':
        return l10n.statusInProgress;
      case 'completed':
        return l10n.statusCompleted;
      case 'delivered':
        return l10n.statusDelivered;
      default:
        return status;
    }
  }

  void _showAddBottomSheet(BuildContext context) {
    final l10n = context.l10n;

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: Theme.of(context).dividerColor,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  l10n.add,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16.h),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.1),
                    child: Icon(
                      Icons.build_rounded,
                      color: Theme.of(context).colorScheme.primary,
                      size: 22.sp,
                    ),
                  ),
                  title: Text(
                    l10n.newWorkOrder,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15.sp,
                    ),
                  ),
                  subtitle: Text(
                    l10n.createNewRepair,
                    style: TextStyle(fontSize: 13.sp),
                  ),
                  trailing: Icon(Icons.chevron_right_rounded, size: 20.sp),
                  onTap: () {
                    Navigator.pop(ctx);
                    context.push('/repairs/create?tab=0');
                  },
                ),
                Divider(height: 1.r),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.1),
                    child: Icon(
                      Icons.person_add_rounded,
                      color: Theme.of(context).colorScheme.primary,
                      size: 22.sp,
                    ),
                  ),
                  title: Text(
                    l10n.newCustomer,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15.sp,
                    ),
                  ),
                  subtitle: Text(
                    l10n.addCustomerTitle,
                    style: TextStyle(fontSize: 13.sp),
                  ),
                  trailing: Icon(Icons.chevron_right_rounded, size: 20.sp),
                  onTap: () {
                    Navigator.pop(ctx);
                    context.push('/repairs/create?tab=1');
                  },
                ),
                SizedBox(height: 8.h),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dateTimeService = sl<DateTimeService>();
    final isTablet = Responsive.isTablet(context);
    final padding = Responsive.pagePadding(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.workOrders)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddBottomSheet(context),
        icon: Icon(Icons.add, size: 22.sp),
        label: Text(
          l10n.add,
          style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: padding,
          child: Column(
            children: [
              // Search & Filter Row
              AppTextField(
                label: '',
                hint: l10n.searchRepair,
                controller: _searchController,
                prefixIcon: Icons.search_rounded,
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val.trim().toLowerCase();
                  });
                },
              ),
              SizedBox(height: 12.h),

              // Status Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('all', l10n.all),
                    SizedBox(width: 8.w),
                    _buildFilterChip('pending', l10n.statusPending),
                    SizedBox(width: 8.w),
                    _buildFilterChip('in_progress', l10n.statusInProgress),
                    SizedBox(width: 8.w),
                    _buildFilterChip('completed', l10n.statusCompleted),
                    SizedBox(width: 8.w),
                    _buildFilterChip('delivered', l10n.statusDelivered),
                  ],
                ),
              ),
              SizedBox(height: 16.h),

              // Work Orders List / Grid
              Expanded(
                child: BlocBuilder<RepairsCubit, RepairsState>(
                  builder: (context, state) {
                    if (state is RepairsLoading || state is RepairsInitial) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is RepairsError) {
                      return Center(
                        child: Text(
                          context.l10n.errorMessage(state.message),
                          style: TextStyle(fontSize: 14.sp),
                        ),
                      );
                    } else if (state is RepairsLoaded) {
                      final repairs = state.repairs;
                      final filtered = repairs.where((item) {
                        final matchesSearch =
                            item.customer.name.toLowerCase().contains(
                              _searchQuery,
                            ) ||
                            item.bikeModel.toLowerCase().contains(
                              _searchQuery,
                            ) ||
                            (item.bikePlate != null &&
                                item.bikePlate!.toLowerCase().contains(
                                  _searchQuery,
                                ));
                        final matchesStatus =
                            _statusFilter == 'all' ||
                            item.status.toDbString() == _statusFilter;
                        return matchesSearch && matchesStatus;
                      }).toList();

                      // Sort by createdAt descending (newest first)
                      filtered.sort(
                        (a, b) => b.createdAt.compareTo(a.createdAt),
                      );

                      if (filtered.isEmpty) {
                        return Center(
                          child: Text(
                            l10n.noActiveRepairs,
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
                                childAspectRatio: 2.6,
                                crossAxisSpacing: 12.w,
                                mainAxisSpacing: 12.h,
                              ),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            return _buildRepairCard(
                              context,
                              dateTimeService,
                              filtered[index],
                            );
                          },
                        );
                      }

                      return ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          return _buildRepairCard(
                            context,
                            dateTimeService,
                            filtered[index],
                          );
                        },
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

  Widget _buildFilterChip(String value, String label) {
    final isSelected = _statusFilter == value;
    return FilterChip(
      selected: isSelected,
      label: Text(label, style: TextStyle(fontSize: 13.sp)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      onSelected: (_) {
        setState(() {
          _statusFilter = value;
        });
      },
    );
  }

  Widget _buildRepairCard(
    BuildContext context,
    DateTimeService dateTimeService,
    RepairEntity item,
  ) {
    final l10n = context.l10n;
    final statusText = _getStatusLabel(context, item.status.toDbString());
    final isDone = item.status.isTerminal;

    return AppCard(
      onTap: () => context.push('/repairs/details/${item.id}'),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        title: Row(
          children: [
            Expanded(
              child: Text(
                '${item.customer.name} - ${item.bikeModel}',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.sp),
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).dividerColor),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.bold,
                  color: isDone
                      ? Theme.of(context).textTheme.bodySmall?.color
                      : Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4.h),
            Text(
              item.problemDescription,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13.sp),
            ),
            Text(
              '${dateTimeService.formatDate(item.createdAt)}${item.bikePlate != null && item.bikePlate!.isNotEmpty ? ' • ${l10n.bikePlate}: ${item.bikePlate}' : ''}',
              style: TextStyle(fontSize: 12.sp),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${item.totalCost.toStringAsFixed(0)} ${l10n.currency}',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.sp),
            ),
            if (item.remainingAmount > 0)
              Text(
                '${l10n.remainingAmount}: ${item.remainingAmount.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 11.sp,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
