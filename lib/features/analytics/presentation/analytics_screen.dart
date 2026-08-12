import 'package:warshaty/core/l10n/l10n_extension.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:warshaty/core/di/injection_container.dart';
import 'package:warshaty/features/analytics/domain/entities/reports.dart';
import 'package:warshaty/features/analytics/presentation/cubit/analytics_cubit.dart';
import 'package:warshaty/features/analytics/presentation/cubit/analytics_state.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AnalyticsCubit>()..loadAnalytics(),
      child: const AnalyticsView(),
    );
  }
}

class AnalyticsView extends StatelessWidget {
  const AnalyticsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.analyticsAndReports)),
      body: BlocBuilder<AnalyticsCubit, AnalyticsState>(
        builder: (context, state) {
          if (state is AnalyticsLoading || state is AnalyticsInitial) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is AnalyticsError) {
            return Center(
              child: Text(
                context.l10n.analyticsLoadError,
                style: const TextStyle(color: Colors.red),
              ),
            );
          } else if (state is AnalyticsLoaded) {
            return RefreshIndicator(
              onRefresh: () => context.read<AnalyticsCubit>().loadAnalytics(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildRevenueSection(context, state.revenueReport),
                  const SizedBox(height: 24),
                  _buildInventorySection(context, state.inventoryReport),
                  const SizedBox(height: 24),
                  _buildCustomerSection(context, state.customerReport),
                  const SizedBox(height: 32),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildRevenueSection(BuildContext context, RevenueReport report) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.revenueOverTime,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '${context.l10n.total}: ${report.totalRevenue.toStringAsFixed(0)} ${context.l10n.currency}',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.green,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 250,
              child: report.points.isEmpty
                  ? Center(child: Text(context.l10n.noRevenueData))
                  : _buildChart(context, report.points),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChart(BuildContext context, List<RevenuePoint> points) {
    // If only 1 point, add a dummy 0 point before it so chart draws a line
    final plotPoints = List<RevenuePoint>.from(points);
    if (plotPoints.length == 1) {
      final dummyPeriod = DateTime(
        plotPoints[0].period.year,
        plotPoints[0].period.month - 1,
      );
      plotPoints.insert(0, RevenuePoint(period: dummyPeriod, revenue: 0));
    }

    final spots = plotPoints.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.revenue);
    }).toList();

    var maxY = plotPoints.map((e) => e.revenue).reduce((a, b) => a > b ? a : b);
    if (maxY == 0) maxY = 100; // default scale

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: maxY * 1.2,
        gridData: const FlGridData(drawVerticalLine: false),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(),
          topTitles: const AxisTitles(),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= plotPoints.length)
                  return const SizedBox.shrink();
                final date = plotPoints[index].period;
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    DateFormat(
                      'MMM yy',
                      Localizations.localeOf(context).languageCode,
                    ).format(date),
                    style: const TextStyle(fontSize: 10),
                  ),
                );
              },
              reservedSize: 32,
              interval: (plotPoints.length / 5).ceilToDouble().clamp(
                1.0,
                double.infinity,
              ),
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: Colors.blueAccent,
            barWidth: 3,
            isStrokeCapRound: true,
            belowBarData: BarAreaData(
              show: true,
              color: Colors.blueAccent.withValues(alpha: 0.2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInventorySection(
    BuildContext context,
    InventoryPerformanceReport report,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.topPerformingInventory,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (report.items.isEmpty)
              Text(context.l10n.noInventoryData)
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: report.items.length > 5 ? 5 : report.items.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final item = report.items[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      item.itemName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      context.l10n.soldQuantity(item.quantitySold.toString()),
                    ),
                    trailing: Text(
                      '${item.revenueGenerated.toStringAsFixed(0)} ${context.l10n.currency}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerSection(
    BuildContext context,
    CustomerActivityReport report,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.topCustomers,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (report.customers.isEmpty)
              Text(context.l10n.noCustomerData)
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: report.customers.length > 5
                    ? 5
                    : report.customers.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final cust = report.customers[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      cust.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      context.l10n.customerStats(
                        cust.repairCount.toString(),
                        '${cust.outstandingDebt.toStringAsFixed(0)} ${context.l10n.currency}',
                      ),
                    ),
                    trailing: Text(
                      '${cust.totalSpent.toStringAsFixed(0)} ${context.l10n.currency}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
