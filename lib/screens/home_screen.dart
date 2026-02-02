import 'package:flutter/material.dart';
import '../widgets/chart_card.dart';
import '../constants/app_colors.dart';
import 'sales_performance_screen.dart';
import 'pjp_completion_screen.dart';
import 'team_performance_screen.dart';
import 'attendance_tracking_screen.dart';
import 'target_achievement_screen.dart';
import 'order.dart';
class HomeScreen extends StatelessWidget {
  final VoidCallback onThemeToggle;
  final bool isDarkMode;

  const HomeScreen({
    super.key,
    required this.onThemeToggle,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final charts = [
      {
        'title': 'Sales Performance',
        'subtitle': 'Weekly Revenue Trends',
        'icon': Icons.trending_up_rounded,
        'color': AppColors.teal,
        'screen': const SalesPerformanceScreen(),
      },
      {
        'title': 'PJP Completion',
        'subtitle': 'Journey Plan Pipeline',
        'icon': Icons.route_rounded,
        'color': AppColors.blue,
        'screen': const ShopPJPDashboard(),
      },
      {
        'title': 'Team Performance',
        'subtitle': 'Employee Metrics',
        'icon': Icons.groups_rounded,
        'color': AppColors.purple,
        'screen': const TeamPerformanceManagerScreen(),
      },
      {
        'title': 'Attendance Tracking',
        'subtitle': 'Employee Presence Data',
        'icon': Icons.person,
        'color': AppColors.green,
        'screen': const AttendanceTrackingScreen(),
      },
      {
        'title': 'Target Progress',
        'subtitle': 'Delivery Status Breakdown',
        'icon': Icons.local_shipping_rounded,
        'color': AppColors.darkTeal,
        'screen': const TargetAchievementScreen(),
      },
      {
        'title': 'User Orders',
        'subtitle': 'Customer Analytics',
        'icon': Icons.shopping_cart_rounded,
        'color': AppColors.blue,
        'screen': const UserOrdersAnalyticsScreen(),
      },
    ];

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ivy Official',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            Text(
              'Performance Dashboard',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            onPressed: onThemeToggle,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: AppColors.teal.withValues(alpha:0.1),
                border: Border.all(
                  color: AppColors.teal.withValues(alpha:0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_rounded, color: AppColors.teal, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Click any chart to view detailed analytics',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Employee & Operations Section
            Text(
              'Employee & Operations',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.95,
              ),
              itemCount: 6,
              itemBuilder: (context, index) {
                final chart = charts[index];
                return ChartCard(
                  title: chart['title'] as String,
                  subtitle: chart['subtitle'] as String,
                  icon: chart['icon'] as IconData,
                  color: chart['color'] as Color,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => chart['screen'] as Widget,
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