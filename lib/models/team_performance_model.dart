class TeamPerformanceModel {
  final String monthlySales;
  final String totalOrders;
  final List<double> monthlySalesTrend;
  final List<double> monthlyOrdersTrend;
  final List<Map<String, double>> weeklyPerformance;

  TeamPerformanceModel({
    required this.monthlySales,
    required this.totalOrders,
    required this.monthlySalesTrend,
    required this.monthlyOrdersTrend,
    required this.weeklyPerformance,
  });

  factory TeamPerformanceModel.fromJson(Map<String, dynamic> json) {
    return TeamPerformanceModel(
      monthlySales: json['metrics']['monthlySales'] ?? '',
      totalOrders: json['metrics']['totalOrders'] ?? '',
      monthlySalesTrend: (json['monthlyTrend']['sales'] as List)
          .map((e) => (e as num).toDouble())
          .toList(),
      monthlyOrdersTrend: (json['monthlyTrend']['orders'] as List)
          .map((e) => (e as num).toDouble())
          .toList(),
      weeklyPerformance: (json['weeklyPerformance'] as List)
          .map<Map<String, double>>(
            (e) => {
          'sales': (e['sales'] as num).toDouble(),
          'orders': (e['orders'] as num).toDouble(),
        },
      )
          .toList(),
    );
  }
}
