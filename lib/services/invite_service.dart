import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';

/// 邀请码服务 - 管理邀请码的生成和验证
class InviteService {
  static final InviteService _instance = InviteService._internal();
  static InviteService get instance => _instance;

  InviteService._internal();

  SupabaseClient get _client => Supabase.instance.client;

  /// 生成6位邀请码（用户ID前6位+随机数）
  String generateInviteCode(String userId) {
    final random = Random();
    final code = userId.substring(0, 4).toUpperCase() +
        random.nextInt(9000 + 1000).toString();
    return code;
  }

  /// 保存邀请码到数据库
  Future<bool> saveInviteCode(String userId, String code) async {
    try {
      // 检查是否已有邀请码
      final existing = await _client
          .from('user_invites')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      if (existing != null) {
        // 更新现有邀请码
        await _client
            .from('user_invites')
            .update({
              'invite_code': code,
              'created_at': DateTime.now().toIso8601String(),
            })
            .eq('user_id', userId);
      } else {
        // 创建新邀请码记录
        await _client.from('user_invites').insert({
          'user_id': userId,
          'invite_code': code,
          'created_at': DateTime.now().toIso8601String(),
        });
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  /// 获取用户的邀请码
  Future<String?> getInviteCode(String userId) async {
    try {
      final result = await _client
          .from('user_invites')
          .select('invite_code')
          .eq('user_id', userId)
          .maybeSingle();

      return result?['invite_code'] as String?;
    } catch (e) {
      return null;
    }
  }

  /// 验证邀请码是否有效
  Future<InviteResult> validateInviteCode(String code) async {
    try {
      if (code.isEmpty) {
        return InviteResult.invalid('请输入邀请码');
      }

      // 查询邀请码对应的用户
      final result = await _client
          .from('user_invites')
          .select('user_id')
          .eq('invite_code', code.toUpperCase())
          .maybeSingle();

      if (result == null) {
        return InviteResult.invalid('邀请码无效');
      }

      // 检查邀请码是否已使用过
      final usedResult = await _client
          .from('user_invites')
          .select('used_by')
          .eq('invite_code', code.toUpperCase())
          .maybeSingle();

      if (usedResult != null) {
        final usedBy = usedResult['used_by'] as List<dynamic>?;
        if (usedBy != null && usedBy.isNotEmpty) {
          // 限制邀请码最多使用3次
          if (usedBy.length >= 3) {
            return InviteResult.invalid('该邀请码已超过使用次数');
          }
        }
      }

      return InviteResult.valid(result['user_id'] as String);
    } catch (e) {
      return InviteResult.invalid('邀请码验证失败');
    }
  }

  /// 记录邀请码使用（被邀请用户注册时调用）
  Future<bool> recordInviteUsage(String inviterId, String invitedUserId) async {
    try {
      final result = await _client
          .from('user_invites')
          .select('used_by')
          .eq('invite_code',
              (await getInviteCode(inviterId)) ?? '')
          .maybeSingle();

      List<String> usedBy = [];
      if (result != null && result['used_by'] != null) {
        usedBy = List<String>.from(result['used_by']);
      }

      usedBy.add(invitedUserId);

      await _client
          .from('user_invites')
          .update({'used_by': usedBy}).eq('user_id', inviterId);

      return true;
    } catch (e) {
      return false;
    }
  }

  /// 获取邀请记录
  Future<List<Map<String, dynamic>>> getInviteHistory(String userId) async {
    try {
      final result = await _client
          .from('user_invites')
          .select('used_by, created_at')
          .eq('user_id', userId)
          .maybeSingle();

      if (result == null) return [];

      final usedBy = result['used_by'] as List<dynamic>?;
      if (usedBy == null || usedBy.isEmpty) return [];

      // 获取被邀请用户的信息
      final List<Map<String, dynamic>> history = [];
      for (final invitedId in usedBy) {
        final userResult = await _client
            .from('profiles')
            .select('email, created_at')
            .eq('id', invitedId)
            .maybeSingle();

        if (userResult != null) {
          history.add({
            'email': userResult['email'] ?? '未知',
            'invited_at': userResult['created_at'],
          });
        }
      }

      return history;
    } catch (e) {
      return [];
    }
  }

  /// 检查用户是否有邀请码
  Future<bool> hasInviteCode(String userId) async {
    final code = await getInviteCode(userId);
    return code != null && code.isNotEmpty;
  }
}

/// 邀请码验证结果
class InviteResult {
  final bool isValid;
  final String message;
  final String? inviterId;

  InviteResult._({
    required this.isValid,
    required this.message,
    this.inviterId,
  });

  factory InviteResult.valid(String inviterId) {
    return InviteResult._(
      isValid: true,
      message: '邀请码有效',
      inviterId: inviterId,
    );
  }

  factory InviteResult.invalid(String message) {
    return InviteResult._(
      isValid: false,
      message: message,
    );
  }
}
