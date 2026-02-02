import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../widgets/shared_helpers.dart';
import '../constants/app_colors.dart';

class TeamPerformanceManagerScreen extends StatefulWidget {
  const TeamPerformanceManagerScreen({super.key});

  @override
  State<TeamPerformanceManagerScreen> createState() => _TeamPerformanceManagerScreenState();
}

class _TeamPerformanceManagerScreenState extends State<TeamPerformanceManagerScreen>
    with TickerProviderStateMixin {
  int _selectedIndex = -1;
  late List<EmployeeData> employees;

  @override
  void initState() {
    super.initState();
    _initializeEmployeeData();
  }

  void _initializeEmployeeData() {
    employees = [
      EmployeeData(
        name: 'Hassan Raza',
        attendance: 92.5,
        targetAchievement: 95.3,
        salesPerformance: 125000,
        pjpCompletion: 87.5,
        overallScore: 9.2,
      ),
      EmployeeData(
        name: 'Awais',
        attendance: 88.0,
        targetAchievement: 92.0,
        salesPerformance: 115000,
        pjpCompletion: 84.0,
        overallScore: 8.9,
      ),
      EmployeeData(
        name: 'Hussain',
        attendance: 85.5,
        targetAchievement: 88.5,
        salesPerformance: 105000,
        pjpCompletion: 80.0,
        overallScore: 8.5,
      ),
      EmployeeData(
        name: 'Hamza',
        attendance: 82.0,
        targetAchievement: 85.0,
        salesPerformance: 95000,
        pjpCompletion: 76.5,
        overallScore: 8.1,
      ),
      EmployeeData(
        name: 'Noman',
        attendance: 78.5,
        targetAchievement: 80.5,
        salesPerformance: 85000,
        pjpCompletion: 72.0,
        overallScore: 7.8,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    // Calculate team averages
    double avgAttendance = employees.fold(0.0, (sum, e) => sum + e.attendance) / employees.length;
    double avgTarget = employees.fold(0.0, (sum, e) => sum + e.targetAchievement) / employees.length;
    double avgSales = employees.fold(0.0, (sum, e) => sum + e.salesPerformance) / employees.length;
    double avgPJP = employees.fold(0.0, (sum, e) => sum + e.pjpCompletion) / employees.length;
    double avgScore = employees.fold(0.0, (sum, e) => sum + e.overallScore) / employees.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Team Performance'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== TEAM OVERVIEW METRICS =====
            Text(
              'Team Overview',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: buildMetricCard(
                    context,
                    icon: Icons.people,
                    label: 'Team Size',
                    value: '${employees.length}',
                    change: 'Members',
                    isPositive: true,
                    color: AppColors.purple,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: buildMetricCard(
                    context,
                    icon: Icons.trending_up,
                    label: 'Avg Score',
                    value: avgScore.toStringAsFixed(1),
                    change: '/10',
                    isPositive: true,
                    color: AppColors.teal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // ===== PERFORMANCE DISTRIBUTION RADAR =====
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Theme.of(context).cardColor,
                border: Border.all(color: Colors.grey.shade300, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Team Performance Metrics',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 280,
                    child: RadarChart(
                      RadarChartData(
                        dataSets: [
                          RadarDataSet(
                            fillColor: AppColors.teal.withValues(alpha: 0.25),
                            borderColor: AppColors.teal,
                            dataEntries: [
                              RadarEntry(value: avgAttendance / 10),
                              RadarEntry(value: avgTarget / 10),
                              RadarEntry(value: (avgSales / 20000).clamp(0, 10)),
                              RadarEntry(value: avgPJP / 10),
                              RadarEntry(value: avgScore),
                            ],
                            entryRadius: 4,
                          ),
                        ],
                        radarBackgroundColor: Colors.transparent,
                        borderData: FlBorderData(show: false),
                        radarBorderData: BorderSide(
                          color: Colors.grey.withValues(alpha: 0.2),
                        ),
                        gridBorderData: BorderSide(
                          color: Colors.grey.withValues(alpha: 0.15),
                        ),
                        titlePositionPercentageOffset: 0.2,
                        getTitle: (index, angle) {
                          const titles = [
                            'Attendance',
                            'Target\nAchievement',
                            'Sales\nPerformance',
                            'PJP\nCompletion',
                            'Overall\nScore'
                          ];
                          return RadarChartTitle(
                            text: titles[index],
                            angle: angle,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // ===== TEAM AVERAGE METRICS =====
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Theme.of(context).cardColor,
                border: Border.all(color: Colors.grey.shade300, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Average Performance Metrics',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildMetricRow(
                    'Attendance Rate',
                    '${avgAttendance.toStringAsFixed(1)}%',
                    avgAttendance / 100,
                    AppColors.blue,
                  ),
                  const SizedBox(height: 16),
                  _buildMetricRow(
                    'Target Achievement',
                    '${avgTarget.toStringAsFixed(1)}%',
                    avgTarget / 100,
                    AppColors.teal,
                  ),
                  const SizedBox(height: 16),
                  _buildMetricRow(
                    'PJP Completion',
                    '${avgPJP.toStringAsFixed(1)}%',
                    avgPJP / 100,
                    AppColors.purple,
                  ),
                  const SizedBox(height: 16),
                  _buildSalesMetric(
                    'Avg Sales',
                    'Rs.${(avgSales / 1000).toStringAsFixed(0)}K',
                    AppColors.orange,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // ===== EMPLOYEE RANKINGS =====
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Theme.of(context).cardColor,
                border: Border.all(color: Colors.grey.shade300, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Employee Rankings',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...List.generate(
                    employees.length,
                        (index) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildEmployeeCard(context, employees[index], index),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // ===== PERFORMANCE CATEGORIES =====
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Theme.of(context).cardColor,
                border: Border.all(color: Colors.grey.shade300, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Performance Categories',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 250,
                    child: BarChart(
                      BarChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (value) {
                            return FlLine(
                              color: Colors.grey.withValues(alpha: 0.1),
                              strokeWidth: 1,
                            );
                          },
                        ),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40,
                              getTitlesWidget: (double value, TitleMeta meta) {
                                return Text(
                                  '${value.toInt()}%',
                                  style: const TextStyle(fontSize: 10),
                                );
                              },
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (double value, TitleMeta meta) {
                                const categories = [
                                  'Attendance',
                                  'Target',
                                  'Sales',
                                  'PJP'
                                ];
                                int index = value.toInt();
                                if (index >= 0 && index < categories.length) {
                                  return Text(
                                    categories[index],
                                    style: const TextStyle(fontSize: 10),
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups: [
                          BarChartGroupData(
                            x: 0,
                            barRods: [
                              BarChartRodData(
                                toY: avgAttendance,
                                color: AppColors.blue,
                                width: 24,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(8),
                                  topRight: Radius.circular(8),
                                ),
                              ),
                            ],
                          ),
                          BarChartGroupData(
                            x: 1,
                            barRods: [
                              BarChartRodData(
                                toY: avgTarget,
                                color: AppColors.teal,
                                width: 24,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(8),
                                  topRight: Radius.circular(8),
                                ),
                              ),
                            ],
                          ),
                          BarChartGroupData(
                            x: 2,
                            barRods: [
                              BarChartRodData(
                                toY: (avgSales / 2000).clamp(0, 100),
                                color: AppColors.orange,
                                width: 24,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(8),
                                  topRight: Radius.circular(8),
                                ),
                              ),
                            ],
                          ),
                          BarChartGroupData(
                            x: 3,
                            barRods: [
                              BarChartRodData(
                                toY: avgPJP,
                                color: AppColors.purple,
                                width: 24,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(8),
                                  topRight: Radius.circular(8),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(
      String label,
      String value,
      double percentage,
      Color color,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: percentage.clamp(0, 1).toDouble(),
            minHeight: 8,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildSalesMetric(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'per Employee',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmployeeCard(
      BuildContext context,
      EmployeeData employee,
      int index,
      ) {
    Color getRankColor(int rank) {
      if (rank == 0) return AppColors.teal;
      if (rank == 1) return AppColors.blue;
      if (rank == 2) return AppColors.purple;
      if (rank == 3) return AppColors.orange;
      return AppColors.red;
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _selectedIndex = index),
      onExit: (_) => setState(() => _selectedIndex = -1),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: _selectedIndex == index
              ? getRankColor(index).withOpacity(0.15)
              : Colors.grey.withOpacity(0.05),
          border: Border.all(
            color: _selectedIndex == index
                ? getRankColor(index).withOpacity(0.4)
                : Colors.grey.shade300,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: getRankColor(index),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          employee.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          'Overall: ${employee.overallScore.toStringAsFixed(1)}/10',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: getRankColor(index).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${employee.overallScore.toStringAsFixed(1)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: getRankColor(index),
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Mini metrics grid
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.2,
              children: [
                _buildMiniMetric(
                  'Attendance',
                  '${employee.attendance.toStringAsFixed(0)}%',
                  AppColors.blue,
                ),
                _buildMiniMetric(
                  'Target',
                  '${employee.targetAchievement.toStringAsFixed(0)}%',
                  AppColors.teal,
                ),
                _buildMiniMetric(
                  'Sales',
                  'Rs.${(employee.salesPerformance / 1000).toStringAsFixed(0)}K',
                  AppColors.orange,
                ),
                _buildMiniMetric(
                  'PJP',
                  '${employee.pjpCompletion.toStringAsFixed(0)}%',
                  AppColors.purple,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniMetric(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 10,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 7,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class EmployeeData {
  final String name;
  final double attendance;
  final double targetAchievement;
  final double salesPerformance;
  final double pjpCompletion;
  final double overallScore;

  EmployeeData({
    required this.name,
    required this.attendance,
    required this.targetAchievement,
    required this.salesPerformance,
    required this.pjpCompletion,
    required this.overallScore,
  });
}