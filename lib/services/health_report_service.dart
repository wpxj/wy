import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class HealthReportService {
  static final HealthReportService instance = HealthReportService._();
  final _client = Supabase.instance.client;
  final _uuid = const Uuid();

  HealthReportService._();

  /// 聚合指定天数的健康数据
  Future<Map<String, dynamic>> aggregateHealthData(int days) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return {};

    final now = DateTime.now();
    final startDate = now.subtract(Duration(days: days));
    final startStr = startDate.toIso8601String().split('T').first;
    final endStr = now.toIso8601String().split('T').first;

    try {
      // 步数 - 从 daily_health_records 表
      final stepsResponse = await _client
          .from('daily_health_records')
          .select('steps')
          .eq('user_id', userId)
          .gte('record_date', startStr)
          .lte('record_date', endStr);

      double avgSteps = 0;
      String stepsTrend = '--';
      if (stepsResponse.isNotEmpty) {
        final stepsList = (stepsResponse as List<dynamic>)
            .map((e) => (e['steps'] as num?)?.toDouble() ?? 0)
            .toList();
        avgSteps = stepsList.fold(0.0, (a, b) => a + b) / stepsList.length;
        if (days > 1 && stepsList.length >= 2) {
          final half = stepsList.length ~/ 2;
          final prevAvg = stepsList.sublist(0, half).fold(0.0, (a, b) => a + b) / half;
          final currAvg = stepsList.sublist(half).fold(0.0, (a, b) => a + b) / (stepsList.length - half);
          if (prevAvg > 0) {
            final change = ((currAvg - prevAvg) / prevAvg * 100).round();
            stepsTrend = change >= 0 ? '↑ $change%' : '↓ ${change.abs()}%';
          }
        }
      }

      // 饮水 - 从 daily_health_records 表
      final waterResponse = await _client
          .from('daily_health_records')
          .select('water')
          .eq('user_id', userId)
          .gte('record_date', startStr)
          .lte('record_date', endStr);

      double avgWater = 0;
      int waterPercent = 0;
      if (waterResponse.isNotEmpty) {
        final waterList = (waterResponse as List<dynamic>)
            .map((e) => (e['water'] as num?)?.toDouble() ?? 0)
            .toList();
        avgWater = waterList.fold(0.0, (a, b) => a + b) / waterList.length;
        waterPercent = ((avgWater / 2000) * 100).round();
      }

      // 睡眠 - 从 daily_health_records 表
      final sleepResponse = await _client
          .from('daily_health_records')
          .select('sleep_hours')
          .eq('user_id', userId)
          .gte('record_date', startStr)
          .lte('record_date', endStr);

      double avgSleep = 0;
      String sleepQuality = '--';
      if (sleepResponse.isNotEmpty) {
        final sleepList = (sleepResponse as List<dynamic>)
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

      // 心率 - 从 daily_health_records 表
      final heartResponse = await _client
          .from('daily_health_records')
          .select('heart_rate')
          .eq('user_id', userId)
          .gte('record_date', startStr)
          .lte('record_date', endStr);

      int avgHeartRate = 0;
      String heartRateRange = '--';
      if (heartResponse.isNotEmpty) {
        final heartList = (heartResponse as List<dynamic>)
            .map((e) => (e['heart_rate'] as num?)?.toInt() ?? 0)
            .toList();
        avgHeartRate = (heartList.fold(0, (a, b) => a + b) / heartList.length).round();
        heartRateRange = '${(avgHeartRate - 10).clamp(50, 100)}-${(avgHeartRate + 10).clamp(60, 120)}';
      }

      // 体重 - 从 weight_records 表
      final weightResponse = await _client
          .from('weight_records')
          .select('weight')
          .eq('user_id', userId)
          .order('record_date', ascending: false)
          .limit(2);

      double weight = 0;
      String weightChange = '--';
      if (weightResponse.isNotEmpty) {
        final weightList = (weightResponse as List<dynamic>)
            .map((e) => (e['weight'] as num?)?.toDouble() ?? 0)
            .toList();
        weight = weightList.first;
        if (weightList.length >= 2) {
          final diff = weight - weightList.last;
          weightChange = diff >= 0 ? '+${diff.toStringAsFixed(1)}kg' : '${diff.toStringAsFixed(1)}kg';
        }
      }

      // 综合评分
      int score = 0;
      String scoreLevel = '--';
      final scores = <double>[];
      if (avgSteps > 0) scores.add((avgSteps / 10000 * 100).clamp(0, 100));
      if (waterPercent > 0) scores.add(waterPercent.toDouble());
      if (avgSleep > 0) scores.add((avgSleep / 8 * 100).clamp(0, 100));
      if (avgHeartRate > 0) scores.add(avgHeartRate >= 60 && avgHeartRate <= 80 ? 100 : 70);
      if (scores.isNotEmpty) {
        score = (scores.fold(0.0, (a, b) => a + b) / scores.length).round();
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
      return {};
    }
  }

  /// 生成报告并存入数据库，返回分享链接
  Future<String?> generateReport(String type) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;

    final days = type == 'weekly' ? 7 : 1;
    final data = await aggregateHealthData(days);
    if (data.isEmpty) return null;

    final now = DateTime.now();
    final startDate = now.subtract(Duration(days: days));
    final token = _uuid.v4().replaceAll('-', '').substring(0, 16);

    final reportData = {
      'user_id': userId,
      'type': type == 'weekly' ? 'weekly' : 'daily',
      'start_date': startDate.toIso8601String().split('T').first,
      'end_date': now.toIso8601String().split('T').first,
      'data': data,
      'access_token': token,
    };

    try {
      await _client.from('health_reports').insert(reportData);
      return token;
    } catch (e) {
      return null;
    }
  }

  /// 获取分享链接
  String getShareUrl(String token) {
  return 'https://wy-eta.vercel.app/report.html?token=$token';
}

  /// 获取分享文本
  String getShareText(String type) {
    final label = type == 'weekly' ? '一周' : '每日';
    return '我的$label健康报告，点击查看~';
  }
}