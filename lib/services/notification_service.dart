import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// 消息推送服务
class NotificationService {
  static NotificationService? _instance;
  static NotificationService get instance => _instance ??= NotificationService._();

  NotificationService._();

  // 这里可以使用第三方推送服务，如：
  // - Firebase Cloud Messaging (FCM)
  // - 极光推送
  // - 友盟推送
  // 等
  
  // 示例：使用自己的后端服务推送
  String get _apiBaseUrl => dotenv.env['PUSH_API_URL'] ?? '';

  /// 发送每日健康分析推送
  Future<bool> sendDailyAnalysisPush({
    required String userId,
    required String analysis,
    required String date,
  }) async {
    final message = {
      'userId': userId,
      'title': '📊 每日健康分析',
      'body': analysis.length > 50 
          ? '${analysis.substring(0, 50)}...' 
          : analysis,
      'data': {
        'type': 'daily_analysis',
        'date': date,
      },
    };

    return _sendPush(message);
  }

  /// 发送每周健康分析推送
  Future<bool> sendWeeklyAnalysisPush({
    required String userId,
    required String analysis,
  }) async {
    final message = {
      'userId': userId,
      'title': '📈 本周健康周报',
      'body': analysis.length > 50 
          ? '${analysis.substring(0, 50)}...' 
          : analysis,
      'data': {
        'type': 'weekly_analysis',
      },
    };

    return _sendPush(message);
  }

  /// 发送健康提醒推送
  Future<bool> sendHealthReminderPush({
    required String userId,
    required String title,
    required String message,
  }) async {
    final pushMessage = {
      'userId': userId,
      'title': title,
      'body': message,
      'data': {
        'type': 'health_reminder',
      },
    };

    return _sendPush(pushMessage);
  }

  /// 通用推送方法
  Future<bool> _sendPush(Map<String, dynamic> message) async {
    if (_apiBaseUrl.isEmpty) {
      debugPrint('[NotificationService] 推送服务未配置，将使用本地通知');
      return _sendLocalNotification(message);
    }

    try {
      final response = await http.post(
        Uri.parse('$_apiBaseUrl/push'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(message),
      );

      if (response.statusCode == 200) {
        debugPrint('[NotificationService] 推送成功');
        return true;
      } else {
        debugPrint('[NotificationService] 推送失败: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      debugPrint('[NotificationService] 推送请求失败: $e');
      return _sendLocalNotification(message);
    }
  }

  /// 本地通知（备用方案）
  Future<bool> _sendLocalNotification(Map<String, dynamic> message) async {
    // 这里可以集成 flutter_local_notifications
    // 暂时打印日志
    debugPrint('[NotificationService] 本地通知: ${message['title']} - ${message['body']}');
    return true;
  }

  /// 定时任务：检查并发送每日分析
  Future<void> checkAndSendDailyAnalysis() async {
    // 这个方法可以由后端定时触发
    // 或者使用 Flutter 的 background_fetch / workmanager
    debugPrint('[NotificationService] 检查每日分析推送任务');
  }

  /// 定时任务：检查并发送每周分析
  Future<void> checkAndSendWeeklyAnalysis() async {
    // 每周日晚上发送周报
    debugPrint('[NotificationService] 检查每周分析推送任务');
  }
}
