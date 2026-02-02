// lib/screens/sales_performance_screen.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fl_chart/fl_chart.dart';
import '../widgets/shared_helpers.dart';
import '../constants/app_colors.dart';

class SalesPerformanceScreen extends StatefulWidget {
  const SalesPerformanceScreen({super.key});

  @override
  State<SalesPerformanceScreen> createState() => _SalesPerformanceScreenState();
}

class _SalesPerformanceScreenState extends State<SalesPerformanceScreen>
    with TickerProviderStateMixin {

  Map<String, dynamic>? data;

  @override
  void initState() {
    super.initState();
    _loadJson();
  }

  Future<void> _loadJson() async {
    final jsonString =
    await rootBundle.loadString('assets/data/sales_performance.json');
    setState(() {
      data = json.decode(jsonString);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final summary = data!['summary'];
    final monthlySales = summary['monthlySales'];
    final totalOrders = summary['totalOrders'];

    final salesList = List<double>.from(
        data!['monthlyTrend']['sales'].map((e) => e.toDouble()));
    final ordersList = List<double>.from(
        data!['monthlyTrend']['orders'].map((e) => e.toDouble()));

    final weekly = data!['weeklyPerformance'];

    return Scaffold(
      appBar: AppBar(title: const Text('Sales Performance')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            /// ===== TOP METRICS =====
            Row(
              children: [
                Expanded(
                  child: buildMetricCard(
                    context,
                    icon: Icons.trending_up,
                    label: 'Monthly Sales',
                    value: 'Rs.${(monthlySales / 1000).toInt()}K',
                    change: '',
                    isPositive: true,
                    color: AppColors.teal,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: buildMetricCard(
                    context,
                    icon: Icons.shopping_bag,
                    label: 'Total Orders',
                    value: totalOrders.toString(),
                    change: '',
                    isPositive: true,
                    color: AppColors.blue,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            /// ===== MONTHLY LINE CHART =====
            _monthlyChart(salesList, ordersList),

            const SizedBox(height: 24),

            /// ===== WEEKLY BAR CHART =====
            _weeklyChart(weekly),
          ],
        ),
      ),
    );
  }

  /// ================= MONTHLY CHART =================
  Widget _monthlyChart(List<double> sales, List<double> orders) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Monthly Sales & Orders Trend',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 300,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: 280000, // ⬅️ thora buffer upar
                titlesData: _monthlyTitles(),
                borderData: FlBorderData(show: true),
                lineBarsData: [
                  _line(sales, AppColors.teal),
                  _line(orders, AppColors.blue),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  LineChartBarData _line(List<double> values, Color color) {
    return LineChartBarData(
      spots: List.generate(
        values.length,
            (i) => FlSpot(i.toDouble(), values[i]),
      ),
      isCurved: true,
      barWidth: 4,
      color: color,
      dotData: FlDotData(show: true),
      belowBarData: BarAreaData(
        show: true,
        color: color.withValues(alpha: 0.2),
      ),
    );
  }

  FlTitlesData _monthlyTitles() {
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];

    return FlTitlesData(
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          getTitlesWidget: (value, meta) =>
              Text(months[value.toInt()], style: const TextStyle(fontSize: 10)),
        ),
      ),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 56, // ⬅️ pehle 40–50 tha (cutting ho rhi thi)
          interval: 50000,
          getTitlesWidget: (value, meta) {
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Text(
                '${(value / 1000).toInt()}K',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          },
        ),
      ),

      rightTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 56, // ⬅️ MUST same as left
          interval: 50000,
          getTitlesWidget: (value, meta) {
            return Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Text(
                '${(value / 1000).toInt()}K',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          },
        ),
      ),

    );
  }

  /// ================= WEEKLY CHART =================
  Widget _weeklyChart(List weekly) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly Performance (Last 4 Weeks)',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 250,
            child: BarChart(
              BarChartData(
                barGroups: List.generate(weekly.length, (i) {
                  return _barGroup(
                    i,
                    weekly[i]['sales'].toDouble(),
                    weekly[i]['orders'].toDouble(),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _barGroup(int x, double sales, double orders) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(toY: sales, color: AppColors.teal, width: 14),
        BarChartRodData(toY: orders, color: AppColors.blue, width: 14),
      ],
    );
  }
}
