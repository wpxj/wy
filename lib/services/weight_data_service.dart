import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weight_data.dart';

/// 体重数据服务 - 负责体重数据的本地存储和历史记录管理
class WeightDataService {
  static const String _weightRecordsKey = 'weight_records';
  static const String _weightGoalKey = 'weight_goal';
  static const String _latestWeightKey = 'latest_weight';

  SharedPreferences? _prefs;

  /// 初始化
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// 获取今日体重记录
  Future<WeightRecord> getTodayWeight({double? height}) async {
    await _ensureInitialized();
    final today = DateTime.now();
    final key = _getDateKey(today);

    final jsonStr = _prefs!.getString('${_weightRecordsKey}_$key');
    if (jsonStr != null) {
      return WeightRecord.fromJson(jsonDecode(jsonStr));
    }

    // 如果没有今日数据，返回最新记录或默认
    final latest = await getLatestRecord();
    if (latest != null) {
      return WeightRecord(
        date: today,
        weight: latest.weight,
        height: height ?? latest.height,
      );
    }

    return WeightRecord(
      date: today,
      weight: 0,
      height: height,
    );
  }

  /// 保存体重记录
  Future<void> saveWeightRecord(WeightRecord record) async {
    await _ensureInitialized();
    final key = _getDateKey(record.date);
    await _prefs!.setString(
      '${_weightRecordsKey}_$key',
      jsonEncode(record.toJson()),
    );
    // 同时更新最新体重
    await _prefs!.setDouble(_latestWeightKey, record.weight);
  }

  /// 更新体重
  Future<WeightRecord> updateWeight(double weight, {double? height, String? note}) async {
    final record = WeightRecord(
      date: DateTime.now(),
      weight: weight,
      height: height,
      note: note,
    );
    await saveWeightRecord(record);
    return record;
  }

  /// 获取最新体重记录
  Future<WeightRecord?> getLatestRecord() async {
    await _ensureInitialized();
    final weight = _prefs!.getDouble(_latestWeightKey);
    if (weight == null) return null;

    return WeightRecord(
      date: DateTime.now(),
      weight: weight,
    );
  }

  /// 获取体重历史记录（最近N天）
  Future<List<WeightRecord>> getHistoryRecords({int days = 30}) async {
    await _ensureInitialized();
    final List<WeightRecord> history = [];
    final now = DateTime.now();

    for (int i = 0; i < days; i++) {
      final date = now.subtract(Duration(days: i));
      final key = _getDateKey(date);
      final jsonStr = _prefs!.getString('${_weightRecordsKey}_$key');

      if (jsonStr != null) {
        history.add(WeightRecord.fromJson(jsonDecode(jsonStr)));
      }
    }

    return history;
  }

  /// 获取周统计数据
  Future<Map<String, dynamic>> getWeeklyStats() async {
    final history = await getHistoryRecords(days: 7);

    if (history.isEmpty) {
      return {
        'avgWeight': 0.0,
        'minWeight': 0.0,
        'maxWeight': 0.0,
        'change': 0.0,
        'records': <WeightRecord>[],
      };
    }

    double totalWeight = 0;
    double minWeight = history.first.weight;
    double maxWeight = history.first.weight;

    for (var record in history) {
      totalWeight += record.weight;
      if (record.weight < minWeight) minWeight = record.weight;
      if (record.weight > maxWeight) maxWeight = record.weight;
    }

    final change = history.first.weight - history.last.weight;

    return {
      'avgWeight': totalWeight / history.length,
      'minWeight': minWeight,
      'maxWeight': maxWeight,
      'change': change,
      'records': history,
    };
  }

  /// 获取体重目标
  Future<WeightGoal?> getWeightGoal() async {
    await _ensureInitialized();
    final jsonStr = _prefs!.getString(_weightGoalKey);
    if (jsonStr != null) {
      return WeightGoal.fromJson(jsonDecode(jsonStr));
    }
    return null;
  }

  /// 保存体重目标
  Future<void> saveWeightGoal(WeightGoal goal) async {
    await _ensureInitialized();
    await _prefs!.setString(_weightGoalKey, jsonEncode(goal.toJson()));
  }

  /// 设置体重目标
  Future<WeightGoal> setWeightGoal(double targetWeight, double currentWeight) async {
    final goal = WeightGoal(
      targetWeight: targetWeight,
      currentWeight: currentWeight,
      startWeight: currentWeight,
      startDate: DateTime.now(),
    );
    await saveWeightGoal(goal);
    return goal;
  }

  /// 删除体重记录
  Future<void> deleteRecord(DateTime date) async {
    await _ensureInitialized();
    final key = _getDateKey(date);
    await _prefs!.remove('${_weightRecordsKey}_$key');
  }

  /// 清除所有体重数据
  Future<void> clearAllRecords() async {
    await _ensureInitialized();
    final keys = _prefs!.getKeys().where((k) => k.startsWith(_weightRecordsKey));
    for (var key in keys) {
      await _prefs!.remove(key);
    }
    await _prefs!.remove(_latestWeightKey);
    await _prefs!.remove(_weightGoalKey);
  }

  // 辅助方法
  String _getDateKey(DateTime date) {
    return '${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _ensureInitialized() async {
    _prefs ??= await SharedPreferences.getInstance();
  }
}
