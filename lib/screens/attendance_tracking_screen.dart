import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';

class AttendanceTrackingScreen extends StatefulWidget {
  const AttendanceTrackingScreen({super.key});

  @override
  State<AttendanceTrackingScreen> createState() =>
      _AttendanceTrackingScreenState();
}
class _AttendanceTrackingScreenState extends State<AttendanceTrackingScreen> {
  late DateTime selectedMonth;
  late DateTime today;

  // Attendance data - mutable
  late Map<String, String> attendanceData;

  // Late timings data
  late Map<String, String> lateData;

  // Leave data
  late Map<String, dynamic> leaveData;

  @override
  void initState() {
    super.initState();
    today = DateTime.now();
    selectedMonth = DateTime(today.year, today.month, 1);

    // Initialize data
    attendanceData = {
      '2025-01-01': 'absent',
      '2025-01-02': 'present',
      '2025-01-03': 'present',
      '2025-01-04': 'present',
      '2025-01-05': 'present',
      '2025-01-06': 'absent',
      '2025-01-07': 'leave',
      '2025-01-08': 'present',
      '2025-01-09': 'present',
      '2025-01-10': 'present',
      '2025-01-11': 'absent',
      '2025-01-12': 'present',
      '2025-01-13': 'present',
      '2025-01-14': 'present',
      '2025-01-15': 'present',
      '2025-01-16': 'leave',
      '2025-01-17': 'present',
      '2025-01-18': 'present',
      '2025-01-19': 'present',
      '2025-01-20': 'present',
      '2025-01-21': 'present',
      '2025-01-22': 'absent',
      '2025-01-23': 'present',
      '2025-01-24': 'present',
      '2025-01-25': 'present',
      '2025-01-26': 'present',
      '2025-01-27': 'present',
      '2025-01-28': 'present',
      '2025-01-29': 'present',
    };

    lateData = {
      '2025-01-02': '15 min',
      '2025-01-05': '30 min',
      '2025-01-12': '10 min',
      '2025-01-20': '25 min',
    };

    leaveData = {
      'pending': 3,
      'approved': 5,
      'used': 4,
      'remaining': 8,
    };
  }

  void _updateAttendance(String dateStr, String newStatus) {
    setState(() {
      String oldStatus = attendanceData[dateStr] ?? 'unmarked';

      // Handle leave count changes
      if (oldStatus == 'leave' && newStatus != 'leave') {
        // Was leave, now changing to something else
        leaveData['used'] = (leaveData['used'] as int) - 1;
        leaveData['remaining'] = (leaveData['remaining'] as int) + 1;
      } else if (oldStatus != 'leave' && newStatus == 'leave') {
        // Was not leave, now marking as leave
        leaveData['used'] = (leaveData['used'] as int) + 1;
        leaveData['remaining'] = (leaveData['remaining'] as int) - 1;
      }

      // Update attendance
      attendanceData[dateStr] = newStatus;

      // Clear late data if marking as leave or absent
      if (newStatus == 'leave' || newStatus == 'absent') {
        lateData.remove(dateStr);
      }
    });
  }

  void _markAsLate(String dateStr, String lateMinutes) {
    setState(() {
      int? minutes = int.tryParse(lateMinutes);
      if (minutes != null && minutes > 0 && minutes <= 480) {
        // Max 8 hours late
        lateData[dateStr] = '$lateMinutes min';
      }
    });
  }

  void _removeLate(String dateStr) {
    setState(() {
      lateData.remove(dateStr);
    });
  }

  void _clearAttendance(String dateStr) {
    setState(() {
      String oldStatus = attendanceData[dateStr] ?? 'unmarked';

      // Update leave counts
      if (oldStatus == 'leave') {
        leaveData['used'] = (leaveData['used'] as int) - 1;
        leaveData['remaining'] = (leaveData['remaining'] as int) + 1;
      }

      attendanceData.remove(dateStr);
      lateData.remove(dateStr);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildSummaryStats(),
            _buildLeavesSection(),
            _buildLateSection(),
            _buildMonthSelector(),
            _buildCalendar(),
            _buildLegend(),
            const SizedBox(height: 24),
            _buildAttendanceChart(),
            const SizedBox(height: 24),
            _buildLeaveChart(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryStats() {
    int presentCount = 0;
    int absentCount = 0;
    int leaveCount = 0;

    // Count attendance for current month
    for (var entry in attendanceData.entries) {
      DateTime date = DateTime.parse(entry.key);
      if (date.month == selectedMonth.month && date.year == selectedMonth.year) {
        if (entry.value == 'present') {
          presentCount++;
        } else if (entry.value == 'absent') {
          absentCount++;
        } else if (entry.value == 'leave') {
          leaveCount++;
        }
      }
    }

    double percentage = presentCount == 0 || (presentCount + absentCount) == 0
        ? 0
        : (presentCount / (presentCount + absentCount)) * 100;

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.green.withValues(alpha: 0.1),
            AppColors.teal.withValues(alpha: 0.05),
          ],
        ),
        border: Border.all(color: Colors.grey.shade300, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateFormat('MMMM yyyy').format(selectedMonth),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatBox('Present', presentCount.toString(), AppColors.green),
              _buildStatBox('Absent', absentCount.toString(), AppColors.red),
              _buildStatBox('Leave', leaveCount.toString(), AppColors.blue),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Attendance Rate',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: percentage / 100,
                        minHeight: 10,
                        backgroundColor: Colors.grey.shade300,
                        valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.green),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${percentage.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(String label, String count, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.15),
          ),
          child: Text(
            count,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildLeavesSection() {
    int pending = leaveData['pending'] as int;
    int approved = leaveData['approved'] as int;
    int used = leaveData['used'] as int;
    int remaining = leaveData['remaining'] as int;

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.blue.withValues(alpha: 0.1),
            AppColors.purple.withValues(alpha: 0.05),
          ],
        ),
        border: Border.all(color: Colors.grey.shade300, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Leave Summary',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildLeaveBox('Pending', pending.toString(), AppColors.orange),
              _buildLeaveBox('Approved', approved.toString(), AppColors.blue),
              _buildLeaveBox('Used', used.toString(), AppColors.red),
              _buildLeaveBox('Remaining', remaining.toString(), AppColors.green),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLeaveBox(String label, String count, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.2),
          ),
          child: Text(
            count,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildLateSection() {
    int lateCount = lateData.length;
    int totalLateMinutes = 0;

    for (var value in lateData.values) {
      int? minutes = int.tryParse(value.split(' ')[0]);
      if (minutes != null) {
        totalLateMinutes += minutes;
      }
    }

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.orange.withValues(alpha: 0.1),
            AppColors.red.withValues(alpha: 0.05),
          ],
        ),
        border: Border.all(color: Colors.grey.shade300, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Punctuality',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildLateStatBox(
                  'Days Late',
                  lateCount.toString(),
                  Icons.schedule,
                  AppColors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildLateStatBox(
                  'Total Late Minutes',
                  totalLateMinutes.toString(),
                  Icons.access_time,
                  AppColors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          lateCount > 0
              ? Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: AppColors.orange.withValues(alpha: 0.15),
              border: Border.all(
                color: AppColors.orange.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recent Late Arrivals:',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.orange,
                  ),
                ),
                const SizedBox(height: 6),
                ...lateData.entries.take(3).map((entry) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      '• ${DateFormat('MMM d').format(DateTime.parse(entry.key))} - ${entry.value} late',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  );
                }),
              ],
            ),
          )
              : Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: AppColors.green.withValues(alpha: 0.15),
              border: Border.all(
                color: AppColors.green.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: AppColors.green,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  'Perfect attendance - No late arrivals!',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.green,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLateStatBox(
      String label,
      String value,
      IconData icon,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 18),
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceChart() {
    int presentCount = 0;
    int absentCount = 0;
    int leaveCount = 0;

    // Count for current month
    for (var entry in attendanceData.entries) {
      DateTime date = DateTime.parse(entry.key);
      if (date.month == selectedMonth.month && date.year == selectedMonth.year) {
        if (entry.value == 'present') {
          presentCount++;
        } else if (entry.value == 'absent') {
          absentCount++;
        } else if (entry.value == 'leave') {
          leaveCount++;
        }
      }
    }

    int total = presentCount + absentCount + leaveCount;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).cardColor,
        border: Border.all(color: Colors.grey.shade300, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Attendance Distribution',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          // Pie Chart Representation
          SizedBox(
            height: 200,
            child: Row(
              children: [
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        margin: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 1,
                          ),
                        ),
                        child: CustomPaint(
                          painter: _PieChartPainter(
                            presentPercent: total > 0 ? presentCount / total : 0,
                            absentPercent: total > 0 ? absentCount / total : 0,
                            leavePercent: total > 0 ? leaveCount / total : 0,
                          ),
                          size: const Size(150, 150),
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${total > 0 ? (presentCount / total * 100).toStringAsFixed(1) : 0}%',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.green,
                            ),
                          ),
                          Text(
                            'Present',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildChartLegendItem(
                        'Present',
                        presentCount,
                        AppColors.green,
                      ),
                      const SizedBox(height: 12),
                      _buildChartLegendItem(
                        'Absent',
                        absentCount,
                        AppColors.red,
                      ),
                      const SizedBox(height: 12),
                      _buildChartLegendItem(
                        'Leave',
                        leaveCount,
                        AppColors.blue,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartLegendItem(String label, int count, Color color) {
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
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLeaveChart() {
    int pending = leaveData['pending'] as int;
    int approved = leaveData['approved'] as int;
    int used = leaveData['used'] as int;
    int remaining = leaveData['remaining'] as int;

    int total = pending + approved + used + remaining;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).cardColor,
        border: Border.all(color: Colors.grey.shade300, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Leave Balance Overview',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          // Horizontal bar chart
          _buildLeaveBar('Pending', pending, total, AppColors.orange),
          const SizedBox(height: 14),
          _buildLeaveBar('Approved', approved, total, AppColors.blue),
          const SizedBox(height: 14),
          _buildLeaveBar('Used', used, total, AppColors.red),
          const SizedBox(height: 14),
          _buildLeaveBar('Remaining', remaining, total, AppColors.green),
        ],
      ),
    );
  }

  Widget _buildLeaveBar(String label, int value, int total, Color color) {
    double percentage = total > 0 ? value / total : 0;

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
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              value.toString(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: percentage,
            minHeight: 8,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildMonthSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () {
              setState(() {
                selectedMonth = DateTime(
                  selectedMonth.year,
                  selectedMonth.month - 1,
                );
              });
            },
            icon: const Icon(Icons.chevron_left),
          ),
          Text(
            DateFormat('MMMM yyyy').format(selectedMonth),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                selectedMonth = DateTime(
                  selectedMonth.year,
                  selectedMonth.month + 1,
                );
              });
            },
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    final firstDay = DateTime(selectedMonth.year, selectedMonth.month, 1);
    final lastDay = DateTime(selectedMonth.year, selectedMonth.month + 1, 0);
    final daysInMonth = lastDay.day;
    final firstWeekday = firstDay.weekday;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).cardColor,
        border: Border.all(color: Colors.grey.shade300, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
          // Calendar grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.2,
            ),
            itemCount: firstWeekday + daysInMonth,
            itemBuilder: (context, index) {
              if (index < firstWeekday) {
                return const SizedBox();
              }

              final dayNumber = index - firstWeekday + 1;
              final date = DateTime(
                selectedMonth.year,
                selectedMonth.month,
                dayNumber,
              );
              final dateStr = DateFormat('yyyy-MM-dd').format(date);
              final status = attendanceData[dateStr];
              final isToday = date.day == today.day &&
                  date.month == today.month &&
                  date.year == today.year;

              return _buildDayCard(date, status, isToday);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDayCard(DateTime date, String? status, bool isToday) {
    Color backgroundColor;
    Color textColor;
    IconData icon;

    if (status == 'present') {
      backgroundColor = AppColors.green.withValues(alpha: 0.2);
      textColor = AppColors.green;
      icon = Icons.check_circle;
    } else if (status == 'absent') {
      backgroundColor = AppColors.red.withValues(alpha: 0.2);
      textColor = AppColors.red;
      icon = Icons.cancel;
    } else if (status == 'leave') {
      backgroundColor = AppColors.blue.withValues(alpha: 0.2);
      textColor = AppColors.blue;
      icon = Icons.event_busy;
    } else {
      backgroundColor = Colors.grey.withValues(alpha: 0.1);
      textColor = Colors.grey;
      icon = Icons.help_outline;
    }

    return GestureDetector(
      onTap: () {
        _showAttendanceDetails(context, date);
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: backgroundColor,
          border: isToday
              ? Border.all(color: textColor, width: 2)
              : Border.all(color: Colors.grey.shade300, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              date.day.toString(),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isToday ? textColor : Colors.black87,
              ),
            ),
            const SizedBox(height: 3),
            Icon(
              icon,
              size: 16,
              color: textColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade50,
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildLegendItem(Icons.check_circle, 'Present', AppColors.green),
          _buildLegendItem(Icons.cancel, 'Absent', AppColors.red),
          _buildLegendItem(Icons.event_busy, 'Leave', AppColors.blue),
        ],
      ),
    );
  }

  Widget _buildLegendItem(IconData icon, String label, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
        ),
      ],
    );
  }

  void _showAttendanceDetails(BuildContext context, DateTime date) {
    final dateStr = DateFormat('yyyy-MM-dd').format(date);
    final currentStatus = attendanceData[dateStr];
    String? selectedStatus = currentStatus;
    String lateMinutesController = lateData[dateStr]?.split(' ')[0] ?? '';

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
                          DateFormat('EEEE, MMM d').format(date),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (selectedStatus != null)
                          TextButton.icon(
                            onPressed: () {
                              _clearAttendance(dateStr);
                              Navigator.pop(context);
                            },
                            icon: const Icon(Icons.delete),
                            label: const Text('Clear'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.red,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Mark Attendance',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatusButton(
                            'Present',
                            Icons.check_circle,
                            AppColors.green,
                            selectedStatus == 'present',
                                () {
                              setModalState(() {
                                selectedStatus = 'present';
                                _updateAttendance(dateStr, 'present');
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildStatusButton(
                            'Absent',
                            Icons.cancel,
                            AppColors.red,
                            selectedStatus == 'absent',
                                () {
                              setModalState(() {
                                selectedStatus = 'absent';
                                _updateAttendance(dateStr, 'absent');
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildStatusButton(
                            'Leave',
                            Icons.event_busy,
                            AppColors.blue,
                            selectedStatus == 'leave',
                                () {
                              setModalState(() {
                                selectedStatus = 'leave';
                                _updateAttendance(dateStr, 'leave');
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (selectedStatus == 'present')
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Mark as Late (Optional)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  keyboardType: TextInputType.number,
                                  controller: TextEditingController(
                                    text: lateMinutesController,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Enter minutes (1-480)',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    contentPadding:
                                    const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                  ),
                                  onChanged: (value) {
                                    lateMinutesController = value;
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                onPressed: lateMinutesController.isNotEmpty
                                    ? () {
                                  int? minutes = int.tryParse(
                                      lateMinutesController);
                                  if (minutes != null &&
                                      minutes > 0 &&
                                      minutes <= 480) {
                                    setModalState(() {
                                      _markAsLate(dateStr,
                                          lateMinutesController);
                                    });
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      SnackBar(
                                        content: Text(
                                            'Marked $lateMinutesController minutes late'),
                                        duration: const Duration(
                                            seconds: 1),
                                        backgroundColor: AppColors.orange,
                                      ),
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Enter valid minutes (1-480)'),
                                        duration: Duration(seconds: 2),
                                        backgroundColor: AppColors.red,
                                      ),
                                    );
                                  }
                                }
                                    : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.orange,
                                ),
                                child: const Text('Add'),
                              ),
                            ],
                          ),
                          if (lateData.containsKey(dateStr))
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Current: ${lateData[dateStr]}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () {
                                      setModalState(() {
                                        _removeLate(dateStr);
                                      });
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content:
                                          Text('Late marking removed'),
                                          duration: Duration(seconds: 1),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.close),
                                    label: const Text('Remove'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.done),
                            label: const Text('Done'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.green,
                            ),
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

  Widget _buildStatusButton(
      String label,
      IconData icon,
      Color color,
      bool isSelected,
      VoidCallback onTap,
      ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: isSelected ? color.withValues(alpha: 0.2) : Colors.grey.shade100,
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 24,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isSelected ? color : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PieChartPainter extends CustomPainter {
  final double presentPercent;
  final double absentPercent;
  final double leavePercent;

  _PieChartPainter({
    required this.presentPercent,
    required this.absentPercent,
    required this.leavePercent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    double startAngle = -3.14159265359 / 2; // Start from top

    // Present (Green)
    paint.color = AppColors.green;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      presentPercent * 2 * 3.14159265359,
      true,
      paint,
    );
    startAngle += presentPercent * 2 * 3.14159265359;

    // Absent (Red)
    paint.color = AppColors.red;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      absentPercent * 2 * 3.14159265359,
      true,
      paint,
    );
    startAngle += absentPercent * 2 * 3.14159265359;

    // Leave (Blue)
    paint.color = AppColors.blue;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      leavePercent * 2 * 3.14159265359,
      true,
      paint,
    );
  }

  @override
  bool shouldRepaint(_PieChartPainter oldDelegate) => true;
}