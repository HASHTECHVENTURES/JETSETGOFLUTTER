import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../providers/trip_provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dashboard_page.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final expenseProvider = Provider.of<ExpenseProvider>(context);
    final tripProvider = Provider.of<TripProvider>(context);

    // This is mock data for demonstration purposes
    final totalSpent = expenseProvider.totalSpent;
    final totalTrips = tripProvider.trips.length;
    final totalDays = tripProvider.trips.fold(
        0, (sum, trip) => sum + trip.endDate.difference(trip.startDate).inDays);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            final dashboardState =
                context.findAncestorStateOfType<DashboardPageState>();
            if (dashboardState != null) {
              dashboardState.switchToTab(0);
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
        title: const Text('Statistics'),
        backgroundColor: AppTheme.backgroundWhite,
        elevation: 1,
        shadowColor: Colors.black.withValues(alpha: 0.1),
      ),
      backgroundColor: AppTheme.backgroundLight,
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildStatGrid(totalSpent, totalTrips, totalDays),
          const SizedBox(height: 24),
          _buildSpendingByCategory(expenseProvider),
          const SizedBox(height: 24),
          _buildSpendingOverTime(),
        ],
      ),
    );
  }

  Widget _buildStatGrid(double totalSpent, int totalTrips, int totalDays) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _StatCard(
          label: 'Total Spent',
          value: '\$${totalSpent.toStringAsFixed(2)}',
          icon: Icons.monetization_on,
          color: AppTheme.primaryPurple,
        ),
        _StatCard(
          label: 'Total Trips',
          value: totalTrips.toString(),
          icon: Icons.flight_takeoff,
          color: AppTheme.primaryBlue,
        ),
        const _StatCard(
          label: 'Countries Visited',
          value: '8', // Mock
          icon: Icons.public,
          color: Color(0xFF10B981),
        ),
        _StatCard(
          label: 'Days Traveled',
          value: totalDays.toString(),
          icon: Icons.calendar_today,
          color: Color(0xFFF59E0B),
        ),
      ],
    );
  }

  Widget _buildSpendingByCategory(ExpenseProvider expenseProvider) {
    final categorySpending = expenseProvider.categorySpending;

    return _ChartCard(
      title: 'Spending by Category',
      child: categorySpending.isEmpty
          ? const Center(child: Text('No spending data yet.'))
          : PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: categorySpending.entries.map((entry) {
                  final category = entry.key;
                  final amount = entry.value;
                  return PieChartSectionData(
                    color: _getColorForCategory(category),
                    value: amount,
                    title: '\$${amount.toStringAsFixed(0)}', // Simplified title
                    radius: 50,
                    titleStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  );
                }).toList(),
              ),
            ),
    );
  }

  Widget _buildSpendingOverTime() {
    // Mock data for line chart
    final spots = [
      const FlSpot(0, 3),
      const FlSpot(1, 1),
      const FlSpot(2, 4),
      const FlSpot(3, 2),
      const FlSpot(4, 5),
      const FlSpot(5, 3),
      const FlSpot(6, 4),
    ];

    return _ChartCard(
      title: 'Spending Over Time',
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: 6,
          minY: 0,
          maxY: 6,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: AppTheme.primaryPurple,
              barWidth: 4,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: AppTheme.primaryPurple.withValues(alpha: 0.2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getColorForCategory(String category) {
    switch (category) {
      case 'Food':
        return Colors.orange;
      case 'Transport':
        return Colors.blue;
      case 'Accommodation':
        return Colors.green;
      case 'Activities':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                      fontSize: 14, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _ChartCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 150,
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}
