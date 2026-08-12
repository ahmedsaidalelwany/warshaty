import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';
import 'package:warshaty/core/widgets/app_card.dart';

class DashboardQuickActions extends StatelessWidget {
  const DashboardQuickActions({required this.isTablet, super.key});
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
                label: l10n.analytics,
                onTap: () => context.push('/analytics'),
              ),
            ),
          ],
        ),
      ],
    );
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
