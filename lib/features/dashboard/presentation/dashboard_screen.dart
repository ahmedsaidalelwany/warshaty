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
import 'package:warshaty/features/dashboard/presentation/widgets/dashboard_quick_actions.dart';
import 'package:warshaty/features/dashboard/presentation/widgets/dashboard_stats_grid.dart';
import 'package:warshaty/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:warshaty/features/notifications/presentation/cubit/notifications_state.dart';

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

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => sl<DashboardCubit>()..loadDashboard(),
        ),
        BlocProvider(
          create: (context) => sl<NotificationsCubit>()..loadNotifications(),
        ),
      ],
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<DashboardCubit, DashboardState>(
            builder: (context, state) {
              if (state is DashboardLoading || state is DashboardInitial) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is DashboardError) {
                return Center(
                  child: Text(
                    context.l10n.errorMessage(state.message),
                    style: TextStyle(fontSize: 14.sp),
                  ),
                );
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
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onPrimary,
                                    fontSize: isTablet ? 26.sp : 22.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                BlocBuilder<
                                  NotificationsCubit,
                                  NotificationsState
                                >(
                                  builder: (context, notifState) {
                                    var count = 0;
                                    if (notifState is NotificationsLoaded) {
                                      count = notifState.unreadCount;
                                    }
                                    return Stack(
                                      alignment: AlignmentDirectional.topEnd,
                                      children: [
                                        IconButton(
                                          icon: Icon(
                                            Icons.notifications_outlined,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onPrimary,
                                          ),
                                          onPressed: () =>
                                              context.push('/notifications'),
                                        ),
                                        if (count > 0)
                                          Positioned.directional(
                                            textDirection: Directionality.of(
                                              context,
                                            ),
                                            end: 8.w,
                                            top: 8.h,
                                            child: Container(
                                              padding: EdgeInsets.all(4.r),
                                              decoration: const BoxDecoration(
                                                color: Colors.red,
                                                shape: BoxShape.circle,
                                              ),
                                              child: Text(
                                                count > 99
                                                    ? '99+'
                                                    : count.toString(),
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10.sp,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    );
                                  },
                                ),
                              ],
                            ),
                            SizedBox(height: 12.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _getGreeting(context),
                                  style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onPrimary
                                        .withValues(alpha: 0.9),
                                    fontSize: 16.sp,
                                  ),
                                ),
                                StreamBuilder<int>(
                                  stream: Stream.periodic(
                                    const Duration(seconds: 1),
                                    (i) => i,
                                  ),
                                  builder: (context, snapshot) {
                                    return Text(
                                      dateTimeService.formatShortTime(
                                        DateTime.now(),
                                      ),
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onPrimary,
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 24.h),

                      DashboardStatsGrid(summary: summary, isTablet: isTablet),

                      SizedBox(height: 24.h),

                      // Quick Actions Bar
                      DashboardQuickActions(isTablet: isTablet),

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
                            child: Text(
                              l10n.all,
                              style: TextStyle(fontSize: 14.sp),
                            ),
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
                              onTap: () =>
                                  context.push('/repairs/details/${r.id}'),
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
                                        color: Theme.of(
                                          context,
                                        ).textTheme.bodySmall?.color,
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

  String _getGreeting(BuildContext context) {
    final hour = DateTime.now().hour;
    final l10n = context.l10n;
    if (hour < 12) {
      return l10n.goodMorning;
    } else if (hour < 17) {
      return l10n.goodAfternoon;
    } else {
      return l10n.goodEvening;
    }
  }
}
