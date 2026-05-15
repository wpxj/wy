import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../controllers/user_controller.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  static SupabaseService get instance => _instance;

  SupabaseService._internal();

  /// 获取 SupabaseClient
  SupabaseClient get client => Supabase.instance.client;

  /// 当前用户
  User? get currentUser => client.auth.currentUser;

  /// 是否已登录
  bool get isLoggedIn => currentUser != null;

  /// 初始化 Supabase
  Future<void> initialize() async {
    try {
      // 加载 .env 环境变量
      await dotenv.load(fileName: '.env');

      final supabaseUrl = dotenv.env['SUPABASE_URL'];
      final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'];

      // 验证配置
      if (supabaseUrl == null || supabaseUrl.isEmpty) {
        throw SupabaseInitException('SUPABASE_URL 未配置');
      }
      if (supabaseAnonKey == null || supabaseAnonKey.isEmpty) {
        throw SupabaseInitException('SUPABASE_ANON_KEY 未配置');
      }

      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
        debug: kDebugMode,
      );

      // 设置 auth 状态监听器
      _setupAuthListener();

      if (kDebugMode) {
        debugPrint('[SupabaseService] 初始化成功: $supabaseUrl');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[SupabaseService] 初始化失败: $e');
      }
      rethrow;
    }
  }

  /// 设置 auth 状态监听
  void _setupAuthListener() {
    client.auth.onAuthStateChange.listen((data) async {
      final event = data.event;
      
      if (kDebugMode) {
        debugPrint('[Auth] 事件: $event');
      }

      // 处理登录和初始会话
      if (event == AuthChangeEvent.signedIn || event == AuthChangeEvent.initialSession) {
        if (kDebugMode) {
          debugPrint('[Auth] 检测到登录/初始会话，开始初始化...');
        }
        
        // 如果 UserController 已注册，刷新用户资料
        if (Get.isRegistered<UserController>()) {
          await UserController.to.loadUserProfile();
          if (kDebugMode) {
            debugPrint('[Auth] 用户资料加载完成');
          }
        }
      }
      
      // 处理登出
      if (event == AuthChangeEvent.signedOut) {
        if (kDebugMode) {
          debugPrint('[Auth] 用户已登出');
        }
      }
    }, onError: (error) {
      if (kDebugMode) {
        debugPrint('[Auth] 监听器错误: $error');
      }
    });
  }

  /// 刷新会话
  Future<void> refreshSession() async {
    try {
      await client.auth.refreshSession();
      if (kDebugMode) {
        debugPrint('[SupabaseService] 会话刷新成功');
      }
    } on AuthException catch (e) {
      if (kDebugMode) {
        debugPrint('[SupabaseService] 会话刷新失败: ${e.message}');
      }
    }
  }

  /// 登出
  Future<void> signOut() async {
    try {
      await client.auth.signOut();
    } on AuthException catch (e) {
      if (kDebugMode) {
        debugPrint('[SupabaseService] 登出失败: ${e.message}');
      }
    }
  }

  /// 获取访问令牌
  String? get accessToken => client.auth.currentSession?.accessToken;

  /// 获取刷新令牌
  String? get refreshToken => client.auth.currentSession?.refreshToken;
}

/// Supabase 初始化异常
class SupabaseInitException implements Exception {
  final String message;
  SupabaseInitException(this.message);

  @override
  String toString() => 'SupabaseInitException: $message';
}
