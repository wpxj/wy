import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/health_data.dart';

/// 健康数据服务 - 负责本地存储健康数据
class HealthDataService {
  static const String _healthDataKey = 'health_data';
  static const String _healthGoalsKey = 'health_goals';

  SharedPreferences? _prefs;

  /// 初始化
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// 获取今日健康数据
  Future<DailyHealthData> getTodayData() async {
    await _ensureInitialized();
    final today = DateTime.now();
    final key = _getDateKey(today);
    
    final jsonStr = _prefs!.getString('${_healthDataKey}_$key');
    if (jsonStr != null) {
      return DailyHealthData.fromJson(jsonDecode(jsonStr));
    }
    
    // 如果没有今日数据，创建默认数据
    final data = DailyHealthData.today();
    final goals = await getGoals();
    return data.copyWith(
      stepsGoal: goals.stepsGoal,
      waterGoal: goals.waterGoal,
      sleepGoal: goals.sleepGoal,
      caloriesGoal: goals.caloriesGoal,
    );
  }

  /// 保存今日健康数据
  Future<void> saveTodayData(DailyHealthData data) async {
    await _ensureInitialized();
    final key = _getDateKey(data.date);
    await _prefs!.setString('${_healthDataKey}_$key', jsonEncode(data.toJson()));
  }

  /// 获取历史健康数据（最近N天）
  Future<List<DailyHealthData>> getHistoryData({int days = 7}) async {
    await _ensureInitialized();
    final List<DailyHealthData> history = [];
    final now = DateTime.now();
    
    for (int i = 0; i < days; i++) {
      final date = now.subtract(Duration(days: i));
      final key = _getDateKey(date);
      final jsonStr = _prefs!.getString('${_healthDataKey}_$key');
      
      // 只返回有记录的数据，不再填充模拟数据
      if (jsonStr != null) {
        history.add(DailyHealthData.fromJson(jsonDecode(jsonStr)));
      }
      // 不再生成模拟数据，新用户的历史数据为空
    }
    
    return history;
  }

  /// 获取健康目标
  Future<HealthGoals> getGoals() async {
    await _ensureInitialized();
    final jsonStr = _prefs!.getString(_healthGoalsKey);
    if (jsonStr != null) {
      return HealthGoals.fromJson(jsonDecode(jsonStr));
    }
    return HealthGoals();
  }

  /// 保存健康目标
  Future<void> saveGoals(HealthGoals goals) async {
    await _ensureInitialized();
    await _prefs!.setString(_healthGoalsKey, jsonEncode(goals.toJson()));
  }

  /// 更新步数
  Future<DailyHealthData> updateSteps(int steps) async {
    final data = await getTodayData();
    final updated = data.copyWith(steps: steps);
    await saveTodayData(updated);
    return updated;
  }

  /// 增加饮水量
  Future<DailyHealthData> addWater([int cups = 1]) async {
    final data = await getTodayData();
    final updated = data.copyWith(water: data.water + cups);
    await saveTodayData(updated);
    return updated;
  }

  /// 减少饮水量
  Future<DailyHealthData> reduceWater([int cups = 1]) async {
    final data = await getTodayData();
    final updated = data.copyWith(water: (data.water - cups).clamp(0, 99));
    await saveTodayData(updated);
    return updated;
  }

  /// 更新睡眠
  Future<DailyHealthData> updateSleep(double hours) async {
    final data = await getTodayData();
    final updated = data.copyWith(sleepHours: hours);
    await saveTodayData(updated);
    return updated;
  }

  /// 更新心率
  Future<DailyHealthData> updateHeartRate(int rate) async {
    final data = await getTodayData();
    final updated = data.copyWith(heartRate: rate);
    await saveTodayData(updated);
    return updated;
  }

  /// 更新卡路里
  Future<DailyHealthData> updateCalories(int cal) async {
    final data = await getTodayData();
    final updated = data.copyWith(calories: cal);
    await saveTodayData(updated);
    return updated;
  }

  /// 获取周统计数据
  Future<Map<String, dynamic>> getWeeklyStats() async {
    final history = await getHistoryData(days: 7);
    
    int totalSteps = 0;
    int totalWater = 0;
    double totalSleep = 0;
    int totalHeartRate = 0;
    int daysWithData = history.length;
    
    for (var data in history) {
      totalSteps += data.steps;
      totalWater += data.water;
      totalSleep += data.sleepHours;
      totalHeartRate += data.heartRate;
    }
    
    return {
      'avgSteps': daysWithData > 0 ? (totalSteps / daysWithData).round() : 0,
      'avgWater': daysWithData > 0 ? (totalWater / daysWithData).round() : 0,
      'avgSleep': daysWithData > 0 ? totalSleep / daysWithData : 0,
      'avgHeartRate': daysWithData > 0 ? (totalHeartRate / daysWithData).round() : 0,
      'totalSteps': totalSteps,
      'totalWater': totalWater,
      'daysAchievedSteps': history.where((d) => d.stepsAchieved).length,
      'daysAchievedWater': history.where((d) => d.waterAchieved).length,
      'daysAchievedSleep': history.where((d) => d.sleepAchieved).length,
    };
  }

  // 辅助方法
  String _getDateKey(DateTime date) {
    return '${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _ensureInitialized() async {
    _prefs ??= await SharedPreferences.getInstance();
  }
}
