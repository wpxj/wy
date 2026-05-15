import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/supabase_client.dart';
import '../models/moment.dart';

/// 朋友圈服务 - 提供类型安全的动态操作
/// 遵循 RLS 策略
class MomentService {
  static final MomentService _instance = MomentService._internal();
  factory MomentService() => _instance;
  MomentService._internal();

  SupabaseClient get _client => SupabaseService.instance.client;

  /// 获取当前用户ID
  String? get _userId => _client.auth.currentUser?.id;

  /// 获取所有动态（JOIN profiles 获取用户昵称和头像）
  /// RLS: users_view_all_moments 允许读取所有动态
  Future<List<Moment>> getMoments({int limit = 20}) async {
    final response = await _client
        .from('moments')
        .select('*, profiles(nickname, avatar, id)')
        .order('created_at', ascending: false)
        .limit(limit);

    return (response as List)
        .map((json) => Moment.fromJson(json))
        .toList();
  }

  /// 获取动态评论（JOIN profiles 获取评论者信息）
  /// RLS: users_view_moment_comments 允许读取
  Future<List<MomentComment>> getComments(String momentId) async {
    final response = await _client
        .from('moment_comments')
        .select('*, profiles(nickname, avatar, id)')
        .eq('moment_id', momentId)
        .order('created_at');

    return (response as List)
        .map((json) => MomentComment.fromJson(json))
        .toList();
  }

  /// 添加评论
  /// RLS: users_crud_own_comments 允许插入
  Future<MomentComment> addComment({
    required String momentId,
    required String content,
  }) async {
    final userId = _userId;
    if (userId == null) throw Exception('用户未登录');

    final response = await _client.from('moment_comments').insert({
      'moment_id': momentId,
      'user_id': userId,
      'content': content,
    }).select().single();

    // 更新评论数
    await _client.rpc('increment_comments', params: {'moment_id': momentId});

    return MomentComment.fromJson(response);
  }

  /// 切换点赞状态
  /// 如果已点赞则取消，未点赞则添加
  /// RLS: users_crud_own_likes 允许增删
  Future<bool> toggleLike(String momentId) async {
    final userId = _userId;
    if (userId == null) throw Exception('用户未登录');

    final hasLiked = await this.hasLiked(momentId);

    if (hasLiked) {
      // 取消点赞
      await _client.from('moment_likes').delete()
          .eq('moment_id', momentId)
          .eq('user_id', userId);
      await _client.rpc('decrement_likes', params: {'moment_id': momentId});
      return false;
    } else {
      // 添加点赞
      await _client.from('moment_likes').insert({
        'moment_id': momentId,
        'user_id': userId,
      });
      await _client.rpc('increment_likes', params: {'moment_id': momentId});
      return true;
    }
  }

  /// 检查当前用户是否已点赞
  /// RLS: users_view_moment_likes 允许读取
  Future<bool> hasLiked(String momentId) async {
    final userId = _userId;
    if (userId == null) return false;

    final response = await _client
        .from('moment_likes')
        .select()
        .eq('moment_id', momentId)
        .eq('user_id', userId)
        .maybeSingle();

    return response != null;
  }

  /// 发布动态
  /// RLS: users_crud_own_moments 允许插入
  Future<Moment> publishMoment({
    required String content,
    List<String>? images,
  }) async {
    final userId = _userId;
    if (userId == null) throw Exception('用户未登录');

    final response = await _client.from('moments').insert({
      'user_id': userId,
      'content': content,
      'images': images,
    }).select().single();

    return Moment.fromJson(response);
  }

  /// 删除动态
  /// RLS: users_crud_own_moments 允许删除
  Future<void> deleteMoment(String momentId) async {
    await _client.from('moments').delete().eq('id', momentId);
  }

  /// 删除评论
  /// RLS: users_crud_own_comments 允许删除
  Future<void> deleteComment(String commentId, String momentId) async {
    await _client.from('moment_comments').delete().eq('id', commentId);
    await _client.rpc('decrement_comments', params: {'moment_id': momentId});
  }
}
