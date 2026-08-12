import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:warshaty/app/route_paths.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.more)),
      body: ListView(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        children: [
          _buildMoreItem(
            context,
            icon: Icons.account_balance_wallet_rounded,
            title: l10n.debts,
            onTap: () => context.push(RoutePaths.debts),
          ),
          Divider(height: 1.h),
          _buildMoreItem(
            context,
            icon: Icons.analytics_rounded,
            title: l10n.analytics,
            onTap: () => context.push(RoutePaths.analytics),
          ),
          Divider(height: 1.h),
          _buildMoreItem(
            context,
            icon: Icons.settings_rounded,
            title: l10n.settings,
            onTap: () => context.push(RoutePaths.settings),
          ),
        ],
      ),
    );
  }

  Widget _buildMoreItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(
        title,
        style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
      ),
      trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16.sp),
      onTap: onTap,
    );
  }
}
