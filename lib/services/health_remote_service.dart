import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/supabase_client.dart';

/// 健康数据远程服务 - 与Supabase数据库交互
class HealthRemoteService {
  SupabaseClient get _client => SupabaseService.instance.client;

  /// 获取今日健康数据
  Future<Map<String, dynamic>?> getTodayHealthRecord() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;

    final today = DateTime.now().toIso8601String().split('T')[0];

    final response = await _client
        .from('daily_health_records')
        .select()
        .eq('user_id', userId)
        .eq('record_date', today)
        .maybeSingle();

    return response;
  }

  /// 保存健康数据
  Future<void> saveHealthRecord({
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
    if (userId == null) return;

    final today = DateTime.now().toIso8601String().split('T')[0];

    await _client.from('daily_health_records').upsert({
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
    }, onConflict: 'user_id,record_date');
  }

  /// 获取历史健康数据
  Future<List<Map<String, dynamic>>> getHealthHistory({int days = 30}) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final startDate = DateTime.now().subtract(Duration(days: days));
    final startDateStr = startDate.toIso8601String().split('T')[0];

    final response = await _client
        .from('daily_health_records')
        .select()
        .eq('user_id', userId)
        .gte('record_date', startDateStr)
        .order('record_date', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  /// 获取健康目标
  Future<Map<String, dynamic>?> getHealthGoals() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;

    final response = await _client
        .from('health_goals')
        .select()
        .eq('user_id', userId)
        .maybeSingle();

    return response;
  }

  /// 保存健康目标
  Future<void> saveHealthGoals({
    required int stepsGoal,
    required int waterGoal,
    required double sleepGoal,
    required int caloriesGoal,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    await _client.from('health_goals').upsert({
      'user_id': userId,
      'steps_goal': stepsGoal,
      'water_goal': waterGoal,
      'sleep_goal': sleepGoal,
      'calories_goal': caloriesGoal,
    });
  }
}
