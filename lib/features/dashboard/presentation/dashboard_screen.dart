import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:warshaty/core/di/injection_container.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';
import 'package:warshaty/core/services/datetime_service.dart';
import 'package:warshaty/core/utils/responsive.dart';
import 'package:warshaty/core/widgets/app_card.dart';
import 'package:warshaty/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:warshaty/features/dashboard/presentation/cubit/dashboard_state.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final DateTimeService dateTimeService;
  
  @override
  void initState() {
    super.initState();
    dateTimeService = sl<DateTimeService>();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTablet = Responsive.isTablet(context);
    final padding = Responsive.pagePadding(context);

    return BlocProvider(
      create: (context) => sl<DashboardCubit>()..loadDashboard(),
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<DashboardCubit, DashboardState>(
          builder: (context, state) {
            if (state is DashboardLoading || state is DashboardInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is DashboardError) {
              return Center(child: Text('Error: ${state.message}', style: TextStyle(fontSize: 14.sp)));
            }

            if (state is DashboardLoaded) {
              final summary = state.summary;
              
              return SingleChildScrollView(
                padding: padding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Workshop Banner & Realtime Clock (Minimalist)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.appName,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.onPrimary,
                                  fontSize: isTablet ? 26.sp : 22.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              StreamBuilder<int>(
                                stream: Stream.periodic(const Duration(seconds: 1), (i) => i),
                                builder: (context, snapshot) {
                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        dateTimeService.formatShortTime(DateTime.now()),
                                        style: TextStyle(
                                          color: Theme.of(context).colorScheme.onPrimary,
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        dateTimeService.formatDate(DateTime.now()),
                                        style: TextStyle(
                                          color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.8),
                                          fontSize: 10.sp,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 24.h),

                    // Responsive Metric Cards Grid
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: isTablet ? 4 : 2,
                      childAspectRatio: isTablet ? 1.5 : 1.3,
                      crossAxisSpacing: 12.w,
                      mainAxisSpacing: 12.h,
                      children: [
                        _buildMetricCard(
                          context,
                          title: l10n.activeRepairs,
                          value: '${summary.activeRepairs.length}',
                          onTap: () => context.go('/repairs'),
                        ),
                        _buildMetricCard(
                          context,
                          title: l10n.todaysRevenue,
                          value: '${summary.todayRevenue.toStringAsFixed(0)} ${l10n.currency}',
                          onTap: () => context.go('/debts'),
                        ),
                        _buildMetricCard(
                          context,
                          title: l10n.totalUnpaidDebt,
                          value: '${summary.totalUnpaidDebt.toStringAsFixed(0)} ${l10n.currency}',
                          onTap: () => context.go('/debts'),
                        ),
                        _buildMetricCard(
                          context,
                          title: l10n.lowStockAlerts,
                          value: '${summary.lowStockAlerts}',
                          onTap: () => context.go('/inventory'),
                        ),
                      ],
                    ),

                    SizedBox(height: 24.h),

                    // Quick Actions Bar
                    Text(
                      l10n.quickActions,
                      style: TextStyle(
                        fontSize: isTablet ? 22.sp : 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12.h),

                    Row(
                      children: [
                        Expanded(
                          child: _QuickActionButton(
                            icon: Icons.add,
                            label: l10n.newWorkOrder,
                            onTap: () => context.push('/repairs/create?tab=0'),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: _QuickActionButton(
                            icon: Icons.person_add,
                            label: l10n.newCustomer,
                            onTap: () => context.push('/repairs/create?tab=1'),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: _QuickActionButton(
                            icon: Icons.inventory_2,
                            label: l10n.addInventory,
                            onTap: () => context.go('/inventory'),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: _QuickActionButton(
                            icon: Icons.bar_chart,
                            label: 'Analytics',
                            onTap: () => context.push('/analytics'),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 24.h),

                    // Active Repairs Section Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.recentRepairs,
                          style: TextStyle(
                            fontSize: isTablet ? 22.sp : 18.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go('/repairs'),
                          child: Text(l10n.all, style: TextStyle(fontSize: 14.sp)),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),

                    if (summary.activeRepairs.isEmpty)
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
                      Column(
                        children: summary.activeRepairs.take(5).map((r) {
                          return AppCard(
                            onTap: () => context.push('/repairs/details/${r.id}'),
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                '${r.customer.name} - ${r.bikeModel}',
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
                                    '${r.remainingAmount.toStringAsFixed(0)} ${l10n.currency}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14.sp,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    _getStatusLabel(context, r.status.name),
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: Theme.of(context).textTheme.bodySmall?.color,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    SizedBox(height: 24.h),
                  ],
                ),
              );
            }
            
            return const SizedBox.shrink();
          },
        ),
        ),
      ),
    );
  }

  Widget _buildMetricCard(
    BuildContext context, {
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 4.h),
          Text(
            title,
            style: TextStyle(
              fontSize: 12.sp,
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  String _getStatusLabel(BuildContext context, String status) {
    final l10n = context.l10n;
    switch (status) {
      case 'inProgress':
        return l10n.statusInProgress;
      case 'completed':
        return l10n.statusCompleted;
      case 'delivered':
        return l10n.statusDelivered;
      case 'pending':
      default:
        return l10n.statusPending;
    }
  }
}

class _QuickActionButton extends StatelessWidget {

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 8.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 24.sp, color: Theme.of(context).iconTheme.color),
          SizedBox(height: 8.h),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
