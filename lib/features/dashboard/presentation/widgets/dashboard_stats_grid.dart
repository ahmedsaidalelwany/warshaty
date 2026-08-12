import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';
import 'package:warshaty/core/widgets/app_card.dart';
import 'package:warshaty/features/dashboard/domain/entities/dashboard_entity.dart';

class DashboardStatsGrid extends StatelessWidget {
  const DashboardStatsGrid({
    required this.summary,
    required this.isTablet,
    super.key,
  });

  final DashboardSummaryEntity summary;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return GridView.count(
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
          value:
              '${summary.totalUnpaidDebt.toStringAsFixed(0)} ${l10n.currency}',
          onTap: () => context.go('/debts'),
        ),
        _buildMetricCard(
          context,
          title: l10n.lowStockAlerts,
          value: '${summary.lowStockAlerts}',
          onTap: () => context.go('/inventory'),
        ),
      ],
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
}
