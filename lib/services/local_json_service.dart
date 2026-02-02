import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/team_performance_model.dart';

class LocalJsonService {
  static Future<TeamPerformanceModel> loadTeamPerformance() async {
    final jsonString =
    await rootBundle.loadString('assets/data/team_performance.json');
    final Map<String, dynamic> jsonMap = json.decode(jsonString);
    return TeamPerformanceModel.fromJson(jsonMap);
  }
}
