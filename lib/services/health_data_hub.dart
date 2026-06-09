import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:get/get.dart';
import '../controllers/health_controller.dart';

/// 黄精健康 统一健康数据中心。
///
/// 所有健康数据的读写、同步、聚合的唯一入口。
/// View 层和 Controller 层通过此类与 Supabase 交互。
class HealthDataHub {
  static final HealthDataHub instance = HealthDataHub._();
  final _client = Supabase.instance.client;
  final _uuid = const Uuid();

  HealthDataHub._();

  /// 带重试的 Supabase 查询。
  ///
  /// 最多重试 [maxRetries] 次，每次超时 [timeoutSeconds] 秒。
  Future<T> _withRetry<T>(
    Future<T> Function() operation, {
    int maxRetries = 2,
    int timeoutSeconds = 10,
  }) async {
    for (int attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        return await operation().timeout(Duration(seconds: timeoutSeconds));
      } catch (e) {
        if (attempt == maxRetries) rethrow;
        debugPrint('[HealthDataHub] 第${attempt + 1}次尝试失败，重试中: $e');
        await Future.delayed(Duration(seconds: 1 * (attempt + 1)));
      }
    }
    throw Exception('操作失败');
  }

  /// 检查今天是否已有健康记录。
  Future<bool> hasTodayRecord() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return false;

    try {
      final today = DateTime.now().toIso8601String().split('T').first;
      final response = await _withRetry(() => _client
          .from('daily_health_records')
          .select('id')
          .eq('user_id', userId)
          .eq('record_date', today)
          .maybeSingle());
      return response != null;
    } catch (e) {
      debugPrint('[HealthDataHub] hasTodayRecord error: $e');
      return false;
    }
  }

  /// 从 [HealthController] 同步当前数据到数据库。
  ///
  /// 如果今天已有记录则更新，没有则插入。
  /// 当所有数据为 0 时自动跳过，避免覆盖有效数据。
  /// 设置 [force] 为 true 可强制同步（手动保存时使用）。
  Future<bool> syncFromController({bool force = false}) async {
    try {
      if (!Get.isRegistered<HealthController>()) {
        debugPrint('[HealthDataHub] HealthController 未注册');
        return false;
      }

      final controller = Get.find<HealthController>();
      final steps = controller.steps;
      final water = controller.water;
      final sleepHours = controller.sleepHours;
      final heartRate = controller.heartRate;
      final calories = controller.calories;

      if (!force &&
          steps == 0 &&
          water == 0 &&
          sleepHours == 0 &&
          heartRate == 0 &&
          calories == 0) {
        debugPrint('[HealthDataHub] 数据全为 0，跳过同步');
        return false;
      }

      return await _writeRecord(
        steps: steps,
        stepsGoal: controller.stepsGoal,
        water: water,
        waterGoal: controller.waterGoal,
        sleepHours: sleepHours,
        sleepGoal: controller.sleepGoal,
        heartRate: heartRate,
        calories: calories,
        caloriesGoal: 2200,
      );
    } catch (e) {
      debugPrint('[HealthDataHub] syncFromController error: $e');
      return false;
    }
  }

  /// 聚合指定天数的健康数据，返回平均值和趋势。
  ///
  /// [days] 为 1 时返回每日报告数据，为 7 时返回每周报告数据。
  Future<Map<String, dynamic>> aggregateData(int days) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return {};

    final now = DateTime.now();
    final startDate = days == 1 ? now : now.subtract(Duration(days: days));
    final startStr = startDate.toIso8601String().split('T').first;
    final endStr = now.toIso8601String().split('T').first;

    try {
      final records = await _withRetry(() => _client
          .from('daily_health_records')
          .select('steps, water, sleep_hours, heart_rate')
          .eq('user_id', userId)
          .gte('record_date', startStr)
          .lte('record_date', endStr));

      if (records == null || records.isEmpty) return {};

      final recordList = records as List<dynamic>;

      // 步数
      double avgSteps = 0;
      String stepsTrend = '--';
      if (recordList.isNotEmpty) {
        final stepsList = recordList
            .map((e) => (e['steps'] as num?)?.toDouble() ?? 0)
            .toList();
        avgSteps = stepsList.fold(0.0, (a, b) => a + b) / stepsList.length;
        if (days > 1 && stepsList.length >= 2) {
          final half = stepsList.length ~/ 2;
          final prevAvg =
              stepsList.sublist(0, half).fold(0.0, (a, b) => a + b) / half;
          final currAvg = stepsList
                  .sublist(half)
                  .fold(0.0, (a, b) => a + b) /
              (stepsList.length - half);
          if (prevAvg > 0) {
            final change = ((currAvg - prevAvg) / prevAvg * 100).round();
            stepsTrend = change >= 0 ? '↑ $change%' : '↓ ${change.abs()}%';
          }
        }
      }

      // 饮水
      double avgWater = 0;
      int waterPercent = 0;
      if (recordList.isNotEmpty) {
        final waterList = recordList
            .map((e) => (e['water'] as num?)?.toDouble() ?? 0)
            .toList();
        avgWater = waterList.fold(0.0, (a, b) => a + b) / waterList.length;
        waterPercent = ((avgWater / 2000) * 100).round();
      }

      // 睡眠
      double avgSleep = 0;
      String sleepQuality = '--';
      if (recordList.isNotEmpty) {
        final sleepList = recordList
            .map((e) => (e['sleep_hours'] as num?)?.toDouble() ?? 0)
            .toList();
        avgSleep = sleepList.fold(0.0, (a, b) => a + b) / sleepList.length;
        if (avgSleep >= 8) {
          sleepQuality = '充足';
        } else if (avgSleep >= 6) {
          sleepQuality = '良好';
        } else {
          sleepQuality = '不足';
        }
      }
      avgSleep = double.parse(avgSleep.toStringAsFixed(1));

      // 心率
      int avgHeartRate = 0;
      String heartRateRange = '--';
      if (recordList.isNotEmpty) {
        final heartList = recordList
            .map((e) => (e['heart_rate'] as num?)?.toInt() ?? 0)
            .toList();
        avgHeartRate =
            (heartList.fold(0, (a, b) => a + b) / heartList.length).round();
        heartRateRange =
            '${(avgHeartRate - 10).clamp(50, 100)}-${(avgHeartRate + 10).clamp(60, 120)}';
      }

      // 体重
      double weight = 0;
      String weightChange = '--';
      final weightResponse = await _client
          .from('weight_records')
          .select('weight')
          .eq('user_id', userId)
          .order('record_date', ascending: false)
          .limit(2);

      if (weightResponse != null && weightResponse.isNotEmpty) {
        final weightList = (weightResponse as List<dynamic>)
            .map((e) => (e['weight'] as num?)?.toDouble() ?? 0)
            .toList();
        weight = weightList.first;
        if (weightList.length >= 2) {
          final diff = weight - weightList.last;
          weightChange = diff >= 0
              ? '+${diff.toStringAsFixed(1)}kg'
              : '${diff.toStringAsFixed(1)}kg';
        }
      }

      // 综合评分
      int score = 0;
      String scoreLevel = '--';
      final scores = <double>[];
      if (avgSteps > 0) scores.add((avgSteps / 10000 * 100).clamp(0, 100));
      if (waterPercent > 0) scores.add(waterPercent.toDouble());
      if (avgSleep > 0) scores.add((avgSleep / 8 * 100).clamp(0, 100));
      if (avgHeartRate > 0) {
        scores.add(avgHeartRate >= 60 && avgHeartRate <= 80 ? 100 : 70);
      }
      if (scores.isNotEmpty) {
        score =
            (scores.fold(0.0, (a, b) => a + b) / scores.length).round();
        if (score >= 85) {
          scoreLevel = '优秀';
        } else if (score >= 70) {
          scoreLevel = '良好';
        } else {
          scoreLevel = '待改善';
        }
      }

      return {
        'steps': avgSteps.round(),
        'stepsTrend': stepsTrend,
        'water': avgWater.round(),
        'waterPercent': waterPercent,
        'sleep': avgSleep,
        'sleepQuality': sleepQuality,
        'heartRate': avgHeartRate,
        'heartRateRange': heartRateRange,
        'weight': weight,
        'weightChange': weightChange,
        'score': score,
        'scoreLevel': scoreLevel,
      };
    } catch (e) {
      debugPrint('[HealthDataHub] aggregateData error: $e');
      return {};
    }
  }

  /// 生成健康报告并存入数据库，返回分享链接的 token。
  Future<String?> generateReport(String type) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;

    final days = type == 'weekly' ? 7 : 1;
    final data = await aggregateData(days);
    if (data.isEmpty) return null;

    final now = DateTime.now();
    final startDate = days == 1 ? now : now.subtract(Duration(days: days));
    final token = _uuid.v4().replaceAll('-', '').substring(0, 16);

    try {
      await _client.from('health_reports').insert({
        'user_id': userId,
        'type': type == 'weekly' ? 'weekly' : 'daily',
        'start_date': startDate.toIso8601String().split('T').first,
        'end_date': now.toIso8601String().split('T').first,
        'data': data,
        'access_token': token,
      });
      return token;
    } catch (e) {
      debugPrint('[HealthDataHub] generateReport error: $e');
      return null;
    }
  }

  /// 获取分享链接。
  String getShareUrl(String token) {
    return 'https://wy-eta.vercel.app/report.html?token=$token';
  }

  /// 获取分享文本。
  String getShareText(String type) {
    final label = type == 'weekly' ? '一周' : '每日';
    return '我的$label健康报告，点击查看~';
  }

  /// 写入或更新今天的健康记录。
  Future<bool> _writeRecord({
    required int steps,
    required int stepsGoal,
    required int water,
    required int waterGoal,
    required double sleepHours,
    required double sleepGoal,
    required int heartRate,
    required int calories,
    required int caloriesGoal,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return false;

    final today = DateTime.now().toIso8601String().split('T').first;

    try {
      final existing = await _withRetry(() => _client
          .from('daily_health_records')
          .select('id')
          .eq('user_id', userId)
          .eq('record_date', today)
          .maybeSingle());

      if (existing != null) {
        await _withRetry(() => _client
            .from('daily_health_records')
            .update({
              'steps': steps,
              'steps_goal': stepsGoal,
              'water': water,
              'water_goal': waterGoal,
              'sleep_hours': sleepHours,
              'sleep_goal': sleepGoal,
              'heart_rate': heartRate,
              'calories': calories,
              'calories_goal': caloriesGoal,
            })
            .eq('user_id', userId)
            .eq('record_date', today));
      } else {
        await _withRetry(() => _client.from('daily_health_records').insert({
          'user_id': userId,
          'record_date': today,
          'steps': steps,
          'steps_goal': stepsGoal,
          'water': water,
          'water_goal': waterGoal,
          'sleep_hours': sleepHours,
          'sleep_goal': sleepGoal,
          'heart_rate': heartRate,
          'calories': calories,
          'calories_goal': caloriesGoal,
        }));
      }

      debugPrint('[HealthDataHub] sync success');
      return true;
    } catch (e) {
      debugPrint('[HealthDataHub] _writeRecord error: $e');
      return false;
    }
  }
}
