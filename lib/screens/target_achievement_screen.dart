import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../constants/app_colors.dart';

class TargetAchievementScreen extends StatefulWidget {
  const TargetAchievementScreen({super.key});

  @override
  State<TargetAchievementScreen> createState() => _TargetAchievementScreenState();
}

class _TargetAchievementScreenState extends State<TargetAchievementScreen> {
  late List<DailyTarget> dailyTargets;

  @override
  void initState() {
    super.initState();
    _initializeTargets();
  }

  void _initializeTargets() {
    const dailyTarget = 2666.67;
    List<double> completedValues = [
      2500, 3000, 1500, 3900, 2500, 3000, 2700, 2400, 3100, 2800,
      2500, 2900, 2600, 2700, 2800, 1800, 3600, 2500, 2900, 2700,
      2800, 2600, 2700, 2500, 3000, 2800, 2700, 2400, 3100, 2500,
    ];

    dailyTargets = [];
    double carryOverShortfall = 0;

    for (int i = 0; i < 30; i++) {
      double todayTarget = dailyTarget + carryOverShortfall;
      double completed = completedValues[i];
      double todayShortfall = 0;

      if (completed < todayTarget) {
        todayShortfall = todayTarget - completed;
        carryOverShortfall = todayShortfall;
      } else {
        carryOverShortfall = 0;
      }

      double cumulativeTarget = (i + 1) * dailyTarget;
      double cumulativeCompleted = completedValues.sublist(0, i + 1).fold(0.0, (a, b) => a + b);

      dailyTargets.add(
        DailyTarget(
          day: i + 1,
          dailyTarget: dailyTarget,
          todayTarget: todayTarget,
          completed: completed,
          shortfall: todayShortfall,
          cumulativeTarget: cumulativeTarget,
          cumulativeCompleted: cumulativeCompleted,
          carryOverShortfall: carryOverShortfall,
        ),
      );
    }
  }

  void _updateDayEarnings(int dayIndex, double newEarnings) {
    setState(() {
      List<double> completedValues = dailyTargets.map((t) => t.completed).toList();
      completedValues[dayIndex] = newEarnings;

      const dailyTarget = 2666.67;
      double carryOverShortfall = dayIndex > 0 ? dailyTargets[dayIndex - 1].carryOverShortfall : 0;

      for (int i = dayIndex; i < 30; i++) {
        double todayTarget = dailyTarget + carryOverShortfall;
        double completed = completedValues[i];
        double todayShortfall = 0;

        if (completed < todayTarget) {
          todayShortfall = todayTarget - completed;
          carryOverShortfall = todayShortfall;
        } else {
          carryOverShortfall = 0;
        }

        double cumulativeTarget = (i + 1) * dailyTarget;
        double cumulativeCompleted = completedValues.sublist(0, i + 1).fold(0.0, (a, b) => a + b);

        dailyTargets[i] = DailyTarget(
          day: i + 1,
          dailyTarget: dailyTarget,
          todayTarget: todayTarget,
          completed: completed,
          shortfall: todayShortfall,
          cumulativeTarget: cumulativeTarget,
          cumulativeCompleted: cumulativeCompleted,
          carryOverShortfall: carryOverShortfall,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (dailyTargets.isEmpty) return const SizedBox();

    final lastDay = dailyTargets.last;
    final totalTarget = 80000.0;
    final totalCompleted = lastDay.cumulativeCompleted;
    final achievementPercent = (totalCompleted / totalTarget * 100).clamp(0.0, 100.0);
    final remaining = totalTarget - totalCompleted;
    final daysMet = dailyTargets.where((d) => d.shortfall == 0).length;
    final daysWithShortfall = 30 - daysMet;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales Target - 30 Days'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== MAIN PROGRESS CARD =====
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [
                    AppColors.teal.withOpacity(0.15),
                    AppColors.teal.withOpacity(0.05),
                  ],
                ),
                border: Border.all(color: AppColors.teal.withOpacity(0.3), width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Target: Rs. 80,000 | Daily: Rs. 2,667',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${achievementPercent.toStringAsFixed(1)}%',
                        style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AppColors.teal),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Rs. ${(totalCompleted / 1000).toStringAsFixed(1)}K',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            remaining > 0 ? 'Rs. ${(remaining / 1000).toStringAsFixed(1)}K to go' : 'Target Exceeded',
                            style: TextStyle(
                              fontSize: 12,
                              color: remaining > 0 ? AppColors.orange : AppColors.green,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (achievementPercent / 100).clamp(0, 1).toDouble(),
                      minHeight: 10,
                      backgroundColor: Colors.grey.shade300,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.teal),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ===== QUICK STATS =====
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: AppColors.green.withOpacity(0.1),
                      border: Border.all(color: AppColors.green.withOpacity(0.2)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '$daysMet/30',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.green),
                        ),
                        const SizedBox(height: 4),
                        Text('Days Met', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: AppColors.blue.withOpacity(0.1),
                      border: Border.all(color: AppColors.blue.withOpacity(0.2)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Rs. ${(totalCompleted / 30).toStringAsFixed(0)}',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.blue),
                        ),
                        const SizedBox(height: 4),
                        Text('Avg/Day', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: lastDay.carryOverShortfall > 0
                          ? AppColors.orange.withOpacity(0.1)
                          : AppColors.green.withOpacity(0.1),
                      border: Border.all(
                        color: lastDay.carryOverShortfall > 0
                            ? AppColors.orange.withOpacity(0.2)
                            : AppColors.green.withOpacity(0.2),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          lastDay.carryOverShortfall > 0
                              ? 'Rs. ${lastDay.carryOverShortfall.toStringAsFixed(0)}'
                              : 'None',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: lastDay.carryOverShortfall > 0 ? AppColors.orange : AppColors.green,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text('Shortfall', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // ===== REAL CALENDAR VIEW =====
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
                    'January - 30 Day Performance',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildCalendarView(),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.grey.shade100,
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: AppColors.green, size: 14),
                        const SizedBox(width: 8),
                        Text('Target Met', style: TextStyle(fontSize: 10, color: Colors.grey.shade700)),
                        const SizedBox(width: 20),
                        Icon(Icons.close, color: AppColors.orange, size: 14),
                        const SizedBox(width: 8),
                        Text('Shortfall', style: TextStyle(fontSize: 10, color: Colors.grey.shade700)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // ===== HOW IT WORKS =====
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: AppColors.blue.withOpacity(0.08),
                border: Border.all(color: AppColors.blue.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'How Shortfall Works',
                    style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.blue, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Target is Rs. 2,667/day. If you miss it, the shortfall moves to next day. Example: Day 1 you earn Rs. 2,500 (short Rs. 167). Day 2 target becomes Rs. 2,667 + Rs. 167 = Rs. 2,834. Once you hit target, shortfall resets.',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade700, height: 1.6),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // ===== PIE CHART - TARGET ACHIEVEMENT =====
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
                    'Target Achievement Overview',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Days met vs days with shortfall',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 20),
                  _buildAchievementChart(daysMet, daysWithShortfall),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementChart(int daysMet, int daysWithShortfall) {
    return SizedBox(
      height: 220,
      child: Row(
        children: [
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sections: [
                      PieChartSectionData(
                        value: daysMet.toDouble(),
                        color: AppColors.green,
                        title: '',
                        radius: 50,
                      ),
                      PieChartSectionData(
                        value: daysWithShortfall.toDouble(),
                        color: AppColors.orange,
                        title: '',
                        radius: 50,
                      ),
                    ],
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${(daysMet / 30 * 100).toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.green,
                      ),
                    ),
                    Text(
                      'Success Rate',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPieChartLegendItem(
                  'Days Met',
                  '$daysMet/30',
                  AppColors.green,
                ),
                const SizedBox(height: 16),
                _buildPieChartLegendItem(
                  'Days with Shortfall',
                  '$daysWithShortfall/30',
                  AppColors.orange,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChartLegendItem(String label, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 2),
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
        ),
      ],
    );
  }

  Widget _buildCalendarView() {
    const firstWeekdayOfMonth = 2; // Wednesday
    const daysInMonth = 30;

    return Column(
      children: [
        // Day headers
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
              .map(
                (day) => Expanded(
              child: Center(
                child: Text(
                  day,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ),
          )
              .toList(),
        ),
        const SizedBox(height: 12),

        // Calendar grid - wrapped with proper constraints
        SizedBox(
          height: 280, // Reduced from 300
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.0,
            ),
            itemCount: 42,
            itemBuilder: (context, index) {
              if (index < firstWeekdayOfMonth) {
                return const SizedBox();
              }

              final dayNumber = index - firstWeekdayOfMonth + 1;
              if (dayNumber > daysInMonth) {
                return const SizedBox();
              }

              final day = dailyTargets[dayNumber - 1];
              final isMet = day.shortfall == 0;

              return GestureDetector(
                onTap: () => _showDayDetails(context, day),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: isMet
                        ? AppColors.green.withOpacity(0.12)
                        : AppColors.orange.withOpacity(0.12),
                    border: Border.all(
                      color: isMet
                          ? AppColors.green.withOpacity(0.5)
                          : AppColors.orange.withOpacity(0.5),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$dayNumber',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),

                      Text(
                        'Rs.${(day.completed / 1000).toStringAsFixed(1)}K',
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 2),

                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isMet
                              ? AppColors.green.withOpacity(0.25)
                              : AppColors.orange.withOpacity(0.25),
                        ),
                        child: Icon(
                          isMet ? Icons.check : Icons.close,
                          size: 11,
                          color: isMet ? AppColors.green : AppColors.orange,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showDayDetails(BuildContext context, DailyTarget day) {
    double earningsController = day.completed;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SingleChildScrollView(
              child: Container(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  left: 20,
                  right: 20,
                  top: 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Day ${day.day} Details',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color: day.shortfall == 0
                                ? AppColors.green.withOpacity(0.15)
                                : AppColors.orange.withOpacity(0.15),
                            border: Border.all(
                              color: day.shortfall == 0
                                  ? AppColors.green.withOpacity(0.3)
                                  : AppColors.orange.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            day.shortfall == 0 ? '✓ Met' : '✗ Shortfall',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: day.shortfall == 0
                                  ? AppColors.green
                                  : AppColors.orange,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.grey.shade50,
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        children: [
                          _detailRow(
                            'Daily Target',
                            'Rs. ${day.dailyTarget.toStringAsFixed(0)}',
                          ),
                          const Divider(height: 12),
                          _detailRow(
                            'Today Target (with Shortfall)',
                            'Rs. ${day.todayTarget.toStringAsFixed(0)}',
                          ),
                          const Divider(height: 12),
                          _detailRow(
                            'You Earned',
                            'Rs. ${day.completed.toStringAsFixed(0)}',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Update Earnings',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Enter earnings',
                        prefixText: 'Rs. ',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                      onChanged: (value) {
                        earningsController = double.tryParse(value) ?? day.completed;
                      },
                    ),
                    const SizedBox(height: 20),
                    if (day.shortfall > 0)
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: AppColors.orange.withOpacity(0.15),
                          border: Border.all(
                            color: AppColors.orange.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: AppColors.orange,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Pending shortfall: Rs. ${day.shortfall.toStringAsFixed(0)}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              _updateDayEarnings(day.day - 1, earningsController);
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Day ${day.day} updated - Earnings: Rs. ${earningsController.toStringAsFixed(0)}',
                                  ),
                                  duration: const Duration(seconds: 2),
                                  backgroundColor: earningsController >= day.todayTarget
                                      ? AppColors.green
                                      : AppColors.orange,
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.teal,
                            ),
                            child: const Text('Update'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class DailyTarget {
  final int day;
  final double dailyTarget;
  final double todayTarget;
  final double completed;
  final double shortfall;
  final double cumulativeTarget;
  final double cumulativeCompleted;
  final double carryOverShortfall;

  DailyTarget({
    required this.day,
    required this.dailyTarget,
    required this.todayTarget,
    required this.completed,
    required this.shortfall,
    required this.cumulativeTarget,
    required this.cumulativeCompleted,
    required this.carryOverShortfall,
  });
}