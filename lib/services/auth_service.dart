import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// 用户资料数据模型
class UserProfile {
  final int? uid;
  final String? nickname;
  final int? age;
  final String? gender;
  final double? height;
  final double? weight;
  final String? phone;
  final String? avatar;
  final bool isProfileCompleted;

  UserProfile({
    this.uid,
    this.nickname,
    this.age,
    this.gender,
    this.height,
    this.weight,
    this.phone,
    this.avatar,
    this.isProfileCompleted = false,
  });

  factory UserProfile.fromData(Map<String, dynamic> data) {
    return UserProfile(
      uid: data['uid'] as int?,
      nickname: data['nickname'] as String?,
      age: data['age'] as int?,
      gender: data['gender'] as String?,
      height: (data['height'] as num?)?.toDouble(),
      weight: (data['weight'] as num?)?.toDouble(),
      phone: data['phone'] as String?,
      avatar: data['avatar'] as String?,
      isProfileCompleted: data['is_profile_completed'] as bool? ?? false,
    );
  }
}

class AuthService {
  static final AuthService _instance = AuthService._internal();
  static AuthService get instance => _instance;

  AuthService._internal();

  /// 获取 SupabaseClient
  SupabaseClient get _client => Supabase.instance.client;

  /// 获取当前用户
  User? get currentUser => _client.auth.currentUser;

  /// 是否已登录
  bool get isLoggedIn => currentUser != null;

  /// 获取用户邮箱
  String? get userEmail => currentUser?.email;

  /// 获取用户 ID
  String? get userId => currentUser?.id;

  /// 邮箱注册
  Future<AuthResult> signUp({
    required String email,
    required String password,
  }) async {
    try {
      if (email.isEmpty || !email.contains('@')) {
        return AuthResult.failure('请输入有效的邮箱地址');
      }
      if (password.length < 6) {
        return AuthResult.failure('密码至少需要 6 个字符');
      }

      final response = await _client.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user != null) {
        if (response.user!.emailConfirmedAt != null) {
          return AuthResult.success('注册成功', user: response.user);
        } else {
          return AuthResult.success('请查收验证邮件', user: response.user);
        }
      }
      return AuthResult.failure('注册失败');
    } on AuthException catch (e) {
      return AuthResult.failure(_mapAuthError(e.message));
    } catch (e) {
      return AuthResult.failure('注册失败: $e');
    }
  }

  /// 邮箱登录
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    try {
      if (email.isEmpty || password.isEmpty) {
        return AuthResult.failure('邮箱和密码不能为空');
      }

      debugPrint('[AuthService] 开始登录: email=$email');

      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      debugPrint('[AuthService] 登录响应: user=${response.user?.email}, session=${response.session != null}');

      if (response.user != null) {
        if (kDebugMode) {
          debugPrint('[AuthService] 登录成功: ${response.user!.email}');
        }
        return AuthResult.success('登录成功', user: response.user);
      }
      return AuthResult.failure('登录失败');
    } on AuthException catch (e) {
      debugPrint('[AuthService] AuthException: ${e.message}');
      return AuthResult.failure(_mapAuthError(e.message));
    } catch (e) {
      debugPrint('[AuthService] 登录异常: $e');
      return AuthResult.failure('登录失败: $e');
    }
  }

  /// 登出
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
      if (kDebugMode) {
        debugPrint('[AuthService] 登出成功');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[AuthService] 登出失败: $e');
      }
    }
  }

  /// 重置密码（发送重置邮件）
  Future<AuthResult> resetPassword({required String email}) async {
    try {
      if (email.isEmpty || !email.contains('@')) {
        return AuthResult.failure('请输入有效的邮箱地址');
      }

      debugPrint('[AuthService] 发送密码重置邮件到: $email');

      await _client.auth.resetPasswordForEmail(
        email,
        // 移动端 Deep Link 配置
        redirectTo: 'huangjing-health://auth',
      );
      
      debugPrint('[AuthService] 密码重置邮件已发送');
      return AuthResult.success('重置链接已发送到邮箱，请查收邮件');
    } on AuthException catch (e) {
      debugPrint('[AuthService] 重置密码失败: ${e.message}');
      return AuthResult.failure(_mapAuthError(e.message));
    } catch (e) {
      debugPrint('[AuthService] 重置密码异常: $e');
      return AuthResult.failure('请求失败: $e');
    }
  }

  /// 更新用户信息
  Future<AuthResult> updateUser({Map<String, dynamic>? data}) async {
    try {
      final response = await _client.auth.updateUser(
        UserAttributes(data: data),
      );
      return AuthResult.success('更新成功', user: response.user);
    } on AuthException catch (e) {
      return AuthResult.failure(_mapAuthError(e.message));
    } catch (e) {
      return AuthResult.failure('更新失败: $e');
    }
  }

  /// 刷新会话
  Future<AuthResult> refreshSession() async {
    try {
      await _client.auth.refreshSession();
      return AuthResult.success('会话已刷新');
    } catch (e) {
      return AuthResult.failure('会话刷新失败: $e');
    }
  }

  /// 获取用户昵称
  Future<String?> getUserNickname() async {
    try {
      final id = userId;
      if (id == null) {
        debugPrint('[AuthService] userId 为空，无法获取昵称');
        return null;
      }

      debugPrint('[AuthService] 开始获取昵称, userId: $id');

      final data = await _client
          .from('profiles')
          .select('nickname')
          .eq('id', id)
          .maybeSingle();

      debugPrint('[AuthService] 获取到数据: $data');
      return data?['nickname'] as String?;
    } catch (e) {
      debugPrint('[AuthService] 获取昵称失败: $e');
      return null;
    }
  }

  /// 保存用户昵称
  Future<bool> saveNickname(String nickname) async {
    try {
      final id = userId;
      if (id == null) {
        debugPrint('[AuthService] userId 为空，无法保存昵称');
        return false;
      }

      debugPrint('[AuthService] 开始保存昵称: $nickname, userId: $id');

      // 先尝试更新
      var response = await _client.from('profiles').update({
        'nickname': nickname,
      }).eq('id', id).select();

      debugPrint('[AuthService] 更新响应: $response');

      // 如果没有更新到记录，说明记录不存在，尝试插入
      if (response.isEmpty) {
        debugPrint('[AuthService] 记录不存在，尝试插入');
        response = await _client.from('profiles').insert({
          'id': id,
          'nickname': nickname,
        }).select();
        debugPrint('[AuthService] 插入响应: $response');
      }

      debugPrint('[AuthService] 昵称保存成功: $nickname');
      return true;
    } catch (e) {
      debugPrint('[AuthService] 保存昵称失败: $e');
      return false;
    }
  }

  /// 获取用户完整资料
  Future<UserProfile?> getUserProfile() async {
    try {
      final id = userId;
      if (id == null) {
        debugPrint('[AuthService] userId 为空，无法获取资料');
        return null;
      }

      final data = await _client
          .from('profiles')
          .select()
          .eq('id', id)
          .maybeSingle();

      if (data != null) {
        return UserProfile.fromData(data);
      }
      return null;
    } catch (e) {
      debugPrint('[AuthService] 获取用户资料失败: $e');
      return null;
    }
  }

  /// 检查是否需要完善资料（首次使用）
  Future<bool> isProfileSetupNeeded() async {
    final profile = await getUserProfile();
    if (profile == null) return true;
    return !profile.isProfileCompleted;
  }

  /// 保存用户完整资料
  Future<bool> saveUserProfile({
    required String nickname,
    required int age,
    required String gender,
    required double height,
    required double weight,
  }) async {
    try {
      final id = userId;
      if (id == null) {
        debugPrint('[AuthService] userId 为空，无法保存资料');
        return false;
      }

      debugPrint('[AuthService] 开始保存用户资料: nickname=$nickname, age=$age, gender=$gender, height=$height, weight=$weight');

      // 先尝试更新
      var response = await _client.from('profiles').update({
        'nickname': nickname,
        'age': age,
        'gender': gender,
        'height': height,
        'weight': weight,
        'is_profile_completed': true,
      }).eq('id', id).select();

      debugPrint('[AuthService] 更新响应: $response');

      // 如果没有更新到记录，说明记录不存在，尝试插入
      if (response.isEmpty) {
        debugPrint('[AuthService] 记录不存在，尝试插入');
        response = await _client.from('profiles').insert({
          'id': id,
          'nickname': nickname,
          'age': age,
          'gender': gender,
          'height': height,
          'weight': weight,
          'is_profile_completed': true,
        }).select();
        debugPrint('[AuthService] 插入响应: $response');
      }

      debugPrint('[AuthService] 用户资料保存成功');
      return true;
    } catch (e) {
      debugPrint('[AuthService] 保存用户资料失败: $e');
      return false;
    }
  }

  /// 更新用户资料（部分更新）
  Future<bool> updateUserProfile({
    String? nickname,
    int? age,
    String? gender,
    double? height,
    double? weight,
    int? uid,
    String? phone,
    String? avatar,
  }) async {
    try {
      final id = userId;
      if (id == null) {
        debugPrint('[AuthService] userId 为空，无法更新资料');
        return false;
      }

      final Map<String, dynamic> updates = {};
      if (nickname != null) updates['nickname'] = nickname;
      if (age != null) updates['age'] = age;
      if (gender != null) updates['gender'] = gender;
      if (height != null) updates['height'] = height;
      if (weight != null) updates['weight'] = weight;
      if (uid != null) updates['uid'] = uid;
      if (phone != null) updates['phone'] = phone;
      if (avatar != null) updates['avatar'] = avatar;

      if (updates.isEmpty) {
        debugPrint('[AuthService] 没有需要更新的字段');
        return true;
      }

      await _client.from('profiles').update(updates).eq('id', id);
      debugPrint('[AuthService] 用户资料更新成功');
      return true;
    } catch (e) {
      // 检查是否是列不存在的错误
      final errorStr = e.toString();
      if (errorStr.contains('PGRST204')) {
        debugPrint('[AuthService] 数据库表缺少列，请运行数据库迁移脚本');
        // 尝试获取具体缺少哪个列
        if (errorStr.contains('uid')) {
          debugPrint('[AuthService] 缺少列: uid');
        }
        if (errorStr.contains('avatar')) {
          debugPrint('[AuthService] 缺少列: avatar');
        }
      }
      debugPrint('[AuthService] 更新用户资料失败: $e');
      return false;
    }
  }

  /// 获取最大UID
  Future<int> getMaxUid() async {
    try {
      final data = await _client.from('profiles').select('uid').order('uid', ascending: false).limit(1).maybeSingle();
      if (data != null && data['uid'] != null) {
        return data['uid'] as int;
      }
      return 0; // 从000001开始
    } catch (e) {
      // 如果 uid 列不存在，返回 0
      if (e.toString().contains('uid') && (e.toString().contains('PGRST204') || e.toString().contains('column'))) {
        debugPrint('[AuthService] profiles 表缺少 uid 列，请运行数据库迁移脚本');
        return 0;
      }
      debugPrint('[AuthService] 获取最大UID失败: $e');
      return 0;
    }
  }

  /// 获取用户显示名称（昵称优先，否则显示邮箱前缀）
  Future<String> getDisplayName() async {
    final nickname = await getUserNickname();
    if (nickname != null && nickname.isNotEmpty) {
      return nickname;
    }
    final email = userEmail;
    if (email != null && email.isNotEmpty) {
      return email.split('@').first;
    }
    return '用户';
  }

  /// 映射错误消息
  String _mapAuthError(String message) {
    if (message.contains('Invalid login credentials')) {
      return '邮箱或密码错误';
    } else if (message.contains('User already registered')) {
      return '该邮箱已被注册';
    } else if (message.contains('Email not confirmed')) {
      return '请先验证邮箱';
    } else if (message.contains('User not found')) {
      return '用户不存在';
    } else if (message.contains('Password should be at least')) {
      return '密码强度不足';
    }
    return message;
  }
}

/// 认证结果封装
class AuthResult {
  final bool isSuccess;
  final String message;
  final User? user;

  AuthResult._({
    required this.isSuccess,
    required this.message,
    this.user,
  });

  factory AuthResult.success(String message, {User? user}) {
    return AuthResult._(isSuccess: true, message: message, user: user);
  }

  factory AuthResult.failure(String message) {
    return AuthResult._(isSuccess: false, message: message);
  }
}
