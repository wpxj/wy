import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/supabase_client.dart';

/// 体重数据远程服务 - 与Supabase数据库交互
class WeightRemoteService {
  SupabaseClient get _client => SupabaseService.instance.client;

  /// 获取今日体重记录
  Future<Map<String, dynamic>?> getTodayWeightRecord() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;

    final today = DateTime.now().toIso8601String().split('T')[0];

    final response = await _client
        .from('weight_records')
        .select()
        .eq('user_id', userId)
        .eq('record_date', today)
        .maybeSingle();

    return response;
  }

  /// 保存体重记录
  Future<void> saveWeightRecord({
    required double weight,
    double? height,
    double? bodyFat,
    String? note,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    final today = DateTime.now().toIso8601String().split('T')[0];

    await _client.from('weight_records').upsert({
      'user_id': userId,
      'record_date': today,
      'weight': weight,
      'height': height,
      'body_fat': bodyFat,
      'note': note,
    });
  }
}