import 'package:shared_preferences/shared_preferences.dart';

/// 应用设置服务 - 管理通知和隐私设置
class SettingsService {
  static SettingsService? _instance;
  static SettingsService get instance => _instance ??= SettingsService._();

  SettingsService._();

  SharedPreferences? _prefs;

  /// 初始化
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // ========== 通知设置 ==========

  /// 是否启用推送通知
  bool get pushNotificationsEnabled => _prefs?.getBool('push_enabled') ?? true;

  /// 设置推送通知开关
  Future<void> setPushNotificationsEnabled(bool value) async {
    await _prefs?.setBool('push_enabled', value);
  }

  /// 是否启用每日健康分析提醒
  bool get dailyAnalysisReminder => _prefs?.getBool('daily_analysis_reminder') ?? true;

  /// 设置每日分析提醒
  Future<void> setDailyAnalysisReminder(bool value) async {
    await _prefs?.setBool('daily_analysis_reminder', value);
  }

  /// 是否启用每周周报推送
  bool get weeklyReportPush => _prefs?.getBool('weekly_report_push') ?? true;

  /// 设置每周周报推送
  Future<void> setWeeklyReportPush(bool value) async {
    await _prefs?.setBool('weekly_report_push', value);
  }

  /// 是否启用饮水提醒
  bool get waterReminder => _prefs?.getBool('water_reminder') ?? false;

  /// 设置饮水提醒
  Future<void> setWaterReminder(bool value) async {
    await _prefs?.setBool('water_reminder', value);
  }

  /// 饮水提醒时间（小时）
  int get waterReminderInterval => _prefs?.getInt('water_reminder_interval') ?? 2;

  /// 设置饮水提醒间隔
  Future<void> setWaterReminderInterval(int hours) async {
    await _prefs?.setInt('water_reminder_interval', hours);
  }

  /// 是否启用运动提醒
  bool get exerciseReminder => _prefs?.getBool('exercise_reminder') ?? false;

  /// 设置运动提醒
  Future<void> setExerciseReminder(bool value) async {
    await _prefs?.setBool('exercise_reminder', value);
  }

  /// 运动提醒开始时间
  String get exerciseReminderStartTime => _prefs?.getString('exercise_start_time') ?? '08:00';

  /// 设置运动提醒开始时间
  Future<void> setExerciseReminderStartTime(String time) async {
    await _prefs?.setString('exercise_start_time', time);
  }

  /// 运动提醒结束时间
  String get exerciseReminderEndTime => _prefs?.getString('exercise_end_time') ?? '22:00';

  /// 设置运动提醒结束时间
  Future<void> setExerciseReminderEndTime(String time) async {
    await _prefs?.setString('exercise_end_time', time);
  }

  // ========== 隐私设置 ==========

  /// 是否允许 DeepSeek AI 分析
  bool get allowDeepSeekAI => _prefs?.getBool('allow_deepseek_ai') ?? true;

  /// 设置是否允许 DeepSeek AI 分析
  Future<void> setAllowDeepSeekAI(bool value) async {
    await _prefs?.setBool('allow_deepseek_ai', value);
  }

  /// 是否允许豆包 AI 分析
  bool get allowDoubaoAI => _prefs?.getBool('allow_doubao_ai') ?? true;

  /// 设置是否允许豆包 AI 分析
  Future<void> setAllowDoubaoAI(bool value) async {
    await _prefs?.setBool('allow_doubao_ai', value);
  }

  /// 是否允许匿名数据统计
  bool get allowAnonymousStats => _prefs?.getBool('allow_anonymous_stats') ?? true;

  /// 设置是否允许匿名统计
  Future<void> setAllowAnonymousStats(bool value) async {
    await _prefs?.setBool('allow_anonymous_stats', value);
  }

  /// 是否开启生物识别登录（指纹/面容）
  bool get biometricLogin => _prefs?.getBool('biometric_login') ?? false;

  /// 设置生物识别登录
  Future<void> setBiometricLogin(bool value) async {
    await _prefs?.setBool('biometric_login', value);
  }

  /// 是否显示健康数据给第三方（用于家人查看等）
  bool get shareWithFamily => _prefs?.getBool('share_with_family') ?? false;

  /// 设置家人共享
  Future<void> setShareWithFamily(bool value) async {
    await _prefs?.setBool('share_with_family', value);
  }

  /// 数据保留天数（0表示永久保留）
  int get dataRetentionDays => _prefs?.getInt('data_retention_days') ?? 0;

  /// 设置数据保留天数
  Future<void> setDataRetentionDays(int days) async {
    await _prefs?.setInt('data_retention_days', days);
  }

  /// 是否开启深色模式
  bool get darkMode => _prefs?.getBool('dark_mode') ?? false;

  /// 设置深色模式
  Future<void> setDarkMode(bool value) async {
    await _prefs?.setBool('dark_mode', value);
  }

  // ========== 账户设置 ==========

  /// 获取账户创建时间
  DateTime? get accountCreatedAt {
    final timestamp = _prefs?.getInt('account_created_at');
    return timestamp != null ? DateTime.fromMillisecondsSinceEpoch(timestamp) : null;
  }

  /// 设置账户创建时间
  Future<void> setAccountCreatedAt(DateTime date) async {
    await _prefs?.setInt('account_created_at', date.millisecondsSinceEpoch);
  }

  /// 清除所有设置
  Future<void> clearAll() async {
    await _prefs?.clear();
  }
}
