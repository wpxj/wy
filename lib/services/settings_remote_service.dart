import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/supabase_client.dart';

/// 用户设置远程服务 - 与Supabase数据库交互
class SettingsRemoteService {
  SupabaseClient get _client => SupabaseService.instance.client;

  /// 获取用户设置
  Future<Map<String, dynamic>?> getUserSettings() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;

    final response = await _client
        .from('user_settings')
        .select()
        .eq('user_id', userId)
        .maybeSingle();

    return response;
  }

  /// 保存用户设置
  Future<void> saveUserSettings({
    bool? pushEnabled,
    bool? dailyReminder,
    bool? weeklyReport,
    bool? waterReminder,
    int? waterReminderInterval,
    bool? exerciseReminder,
    String? exerciseStartTime,
    String? exerciseEndTime,
    bool? darkMode,
    bool? biometricLogin,
    bool? shareWithFamily,
    bool? allowDeepseekAi,
    bool? allowDoubaoAi,
    bool? allowAnonymousStats,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    final data = <String, dynamic>{};

    if (pushEnabled != null) data['push_enabled'] = pushEnabled;
    if (dailyReminder != null) data['daily_reminder'] = dailyReminder;
    if (weeklyReport != null) data['weekly_report'] = weeklyReport;
    if (waterReminder != null) data['water_reminder'] = waterReminder;
    if (waterReminderInterval != null) data['water_reminder_interval'] = waterReminderInterval;
    if (exerciseReminder != null) data['exercise_reminder'] = exerciseReminder;
    if (exerciseStartTime != null) data['exercise_start_time'] = exerciseStartTime;
    if (exerciseEndTime != null) data['exercise_end_time'] = exerciseEndTime;
    if (darkMode != null) data['dark_mode'] = darkMode;
    if (biometricLogin != null) data['biometric_login'] = biometricLogin;
    if (shareWithFamily != null) data['share_with_family'] = shareWithFamily;
    if (allowDeepseekAi != null) data['allow_deepseek_ai'] = allowDeepseekAi;
    if (allowDoubaoAi != null) data['allow_doubao_ai'] = allowDoubaoAi;
    if (allowAnonymousStats != null) data['allow_anonymous_stats'] = allowAnonymousStats;

    if (data.isEmpty) return;

    await _client.from('user_settings').upsert({
      'user_id': userId,
      ...data,
    });
  }

  /// 创建默认用户设置
  Future<void> createDefaultSettings() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    await _client.from('user_settings').insert({
      'user_id': userId,
      'push_enabled': true,
      'daily_reminder': true,
      'weekly_report': true,
      'water_reminder': false,
      'water_reminder_interval': 2,
      'exercise_reminder': false,
      'exercise_start_time': '08:00',
      'exercise_end_time': '22:00',
      'dark_mode': false,
      'biometric_login': false,
      'share_with_family': false,
      'allow_deepseek_ai': true,
      'allow_doubao_ai': true,
      'allow_anonymous_stats': true,
    });
  }
}
