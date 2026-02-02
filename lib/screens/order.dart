import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../widgets/shared_helpers.dart';
import '../constants/app_colors.dart';

class UserOrdersAnalyticsScreen extends StatefulWidget {
  const UserOrdersAnalyticsScreen({super.key});

  @override
  State<UserOrdersAnalyticsScreen> createState() =>
      _UserOrdersAnalyticsScreenState();
}

class _UserOrdersAnalyticsScreenState extends State<UserOrdersAnalyticsScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Hardcoded Data
    final totalOrders = 1245;
    final activeUsers = 482;
    final avgOrderValue = 8500;
    final conversionRate = 68.5;

    final monthlyTrends = [
      {'month': 'Jan', 'orders': 180, 'revenue': 1530000},
      {'month': 'Feb', 'orders': 195, 'revenue': 1657500},
      {'month': 'Mar', 'orders': 210, 'revenue': 1785000},
      {'month': 'Apr', 'orders': 225, 'revenue': 1912500},
      {'month': 'May', 'orders': 240, 'revenue': 2040000},
      {'month': 'Jun', 'orders': 245, 'revenue': 2082500},
    ];

    final loyaltyMetrics = {
      'repeatPurchase': 72,
      'retentionRate': 85,
      'orderValue': 68,
      'satisfaction': 92,
    };

    final topCustomers = [
      {
        'rank': 1,
        'name': 'Ahmed Enterprises',
        'totalValue': 85000,
        'orders': 18,
      },
      {
        'rank': 2,
        'name': 'Fatima Trading Co',
        'totalValue': 72500,
        'orders': 15,
      },
      {
        'rank': 3,
        'name': 'Hassan Industries',
        'totalValue': 68000,
        'orders': 14,
      },
      {
        'rank': 4,
        'name': 'Noor Retail Group',
        'totalValue': 55200,
        'orders': 12,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Orders Analytics'),
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ===== TOP METRICS =====
            Row(
              children: [
                Expanded(
                  child: buildMetricCard(
                    context,
                    icon: Icons.shopping_cart,
                    label: 'Total Orders',
                    value: totalOrders.toString(),
                    change: '+18.5%',
                    isPositive: true,
                    color: AppColors.teal,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: buildMetricCard(
                    context,
                    icon: Icons.people,
                    label: 'Active Users',
                    value: activeUsers.toString(),
                    change: '+12.3%',
                    isPositive: true,
                    color: AppColors.blue,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: buildMetricCard(
                    context,
                    icon: Icons.attach_money,
                    label: 'Avg Order Value',
                    value: 'Rs.$avgOrderValue',
                    change: '+5.2%',
                    isPositive: true,
                    color: AppColors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: buildMetricCard(
                    context,
                    icon: Icons.trending_up,
                    label: 'Conversion Rate',
                    value: '${conversionRate.toStringAsFixed(1)}%',
                    change: '+3.1%',
                    isPositive: true,
                    color: AppColors.purple,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            /// ===== CUSTOMER SEGMENTATION - PIE CHART =====
            _buildSegmentationChart(),

            const SizedBox(height: 28),

            /// ===== MONTHLY TRENDS =====
            _buildMonthlyTrendsChart(monthlyTrends),

            const SizedBox(height: 28),

            /// ===== LOYALTY METRICS =====
            _buildLoyaltyMetrics(loyaltyMetrics),

            const SizedBox(height: 28),

            /// ===== TOP CUSTOMERS =====
            _buildTopCustomers(topCustomers),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  /// ===== CUSTOMER SEGMENTATION =====
  Widget _buildSegmentationChart() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).cardColor,
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Customer Segmentation by Order Value',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            'Distribution across customer segments',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 260,
            child: PieChart(
              PieChartData(
                sections: [
                  PieChartSectionData(
                    value: 35,
                    title: '35%',
                    radius: 60,
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    color: AppColors.teal,
                  ),
                  PieChartSectionData(
                    value: 40,
                    title: '40%',
                    radius: 60,
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    color: AppColors.blue,
                  ),
                  PieChartSectionData(
                    value: 25,
                    title: '25%',
                    radius: 60,
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    color: AppColors.orange,
                  ),
                ],
                centerSpaceRadius: 40,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildSegmentLegend('High Value\n(>Rs.10K)', AppColors.teal, 169),
              _buildSegmentLegend('Mid Value\n(Rs.5K-10K)', AppColors.blue, 193),
              _buildSegmentLegend('Low Value\n(<Rs.5K)', AppColors.orange, 120),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentLegend(String label, Color color, int count) {
    return Column(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          '$count Users',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  /// ===== MONTHLY TRENDS =====
  Widget _buildMonthlyTrendsChart(List monthlyTrends) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).cardColor,
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Monthly Order Trends',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            'Orders and revenue growth over 6 months',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 300,
            child: BarChart(
              BarChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 50,
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 50,
                      interval: 50,
                      getTitlesWidget: (value, meta) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Text(
                            '${value.toInt()}',
                            style: const TextStyle(fontSize: 10),
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      getTitlesWidget: (value, meta) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            monthlyTrends[value.toInt()]['month'],
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border(
                    top: BorderSide(color: Colors.grey.shade200),
                    bottom: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
                barGroups: List.generate(monthlyTrends.length, (i) {
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: monthlyTrends[i]['orders'].toDouble(),
                        color: AppColors.teal,
                        width: 16,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: AppColors.teal.withValues(alpha: 0.08),
              border: Border.all(
                color: AppColors.teal.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.trending_up, size: 16, color: AppColors.teal),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'June reached 245 orders - consistent growth trend',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ===== LOYALTY METRICS =====
  Widget _buildLoyaltyMetrics(Map loyaltyMetrics) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).cardColor,
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Customer Loyalty Metrics',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            'Performance across key loyalty indicators',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildLoyaltyGauge(
                  'Repeat Purchase',
                  loyaltyMetrics['repeatPurchase'],
                  AppColors.teal,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildLoyaltyGauge(
                  'Retention Rate',
                  loyaltyMetrics['retentionRate'],
                  AppColors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildLoyaltyGauge(
                  'Order Value',
                  loyaltyMetrics['orderValue'],
                  AppColors.blue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildLoyaltyGauge(
                  'Satisfaction',
                  loyaltyMetrics['satisfaction'],
                  AppColors.purple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoyaltyGauge(String label, int percentage, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: color.withValues(alpha: 0.08),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 12),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: double.infinity,
                height: 80,
                child: CircularProgressIndicator(
                  value: percentage / 100,
                  strokeWidth: 8,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$percentage%',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    'Score',
                    style: TextStyle(
                      fontSize: 9,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              _getStatusLabel(percentage),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusLabel(int percentage) {
    if (percentage >= 90) return '🔥 Excellent';
    if (percentage >= 80) return '✓ Very Good';
    if (percentage >= 70) return '→ Good';
    if (percentage >= 60) return '⚠ Fair';
    return '✗ Poor';
  }

  /// ===== TOP CUSTOMERS =====
  Widget _buildTopCustomers(List topCustomers) {
    final colors = [AppColors.teal, AppColors.blue, AppColors.purple, AppColors.orange];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).cardColor,
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Top Customers by Order Value',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            'Your most valuable customers',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),
          ...List.generate(topCustomers.length, (index) {
            final customer = topCustomers[index];
            final color = colors[index];

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: color.withValues(alpha: 0.06),
                  border: Border.all(
                    color: color.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            color,
                            color.withValues(alpha: 0.5),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${customer['rank']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customer['name'],
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                          Text(
                            '${customer['orders']} Orders',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: color.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        'Rs.${customer['totalValue']}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: color,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}