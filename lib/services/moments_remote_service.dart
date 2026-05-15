import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/supabase_client.dart';

/// 朋友圈远程服务 - 与Supabase数据库交互
class MomentsRemoteService {
  SupabaseClient get _client => SupabaseService.instance.client;

  /// 获取朋友圈动态列表
  Future<List<Map<String, dynamic>>> getMoments({int limit = 20}) async {
    final response = await _client
        .from('moments')
        .select('*, profiles(nickname, avatar), moment_likes(user_id), moment_comments(count)')
        .order('created_at', ascending: false)
        .limit(limit);

    return List<Map<String, dynamic>>.from(response);
  }

  /// 获取用户自己的朋友圈动态
  Future<List<Map<String, dynamic>>> getMyMoments() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final response = await _client
        .from('moments')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  /// 发布朋友圈动态
  Future<Map<String, dynamic>> publishMoment({
    required String content,
    List<String>? images,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('用户未登录');

    final response = await _client.from('moments').insert({
      'user_id': userId,
      'content': content,
      'images': images,
    }).select().single();

    return response;
  }

  /// 删除朋友圈动态
  Future<void> deleteMoment(String momentId) async {
    await _client.from('moments').delete().eq('id', momentId);
  }

  /// 点赞动态
  Future<void> likeMoment(String momentId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    await _client.from('moment_likes').insert({
      'moment_id': momentId,
      'user_id': userId,
    });

    // 更新点赞数
    await _client.rpc('increment_likes', params: {'moment_id': momentId});
  }

  /// 取消点赞
  Future<void> unlikeMoment(String momentId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    await _client.from('moment_likes').delete()
        .eq('moment_id', momentId)
        .eq('user_id', userId);

    // 更新点赞数
    await _client.rpc('decrement_likes', params: {'moment_id': momentId});
  }

  /// 检查是否已点赞
  Future<bool> isLiked(String momentId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return false;

    final response = await _client
        .from('moment_likes')
        .select()
        .eq('moment_id', momentId)
        .eq('user_id', userId)
        .maybeSingle();

    return response != null;
  }

  /// 获取动态的评论
  Future<List<Map<String, dynamic>>> getComments(String momentId) async {
    final response = await _client
        .from('moment_comments')
        .select('*, profiles(nickname, avatar)')
        .eq('moment_id', momentId)
        .order('created_at');

    return List<Map<String, dynamic>>.from(response);
  }

  /// 添加评论
  Future<Map<String, dynamic>> addComment({
    required String momentId,
    required String content,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('用户未登录');

    final response = await _client.from('moment_comments').insert({
      'moment_id': momentId,
      'user_id': userId,
      'content': content,
    }).select().single();

    // 更新评论数
    await _client.rpc('increment_comments', params: {'moment_id': momentId});

    return response;
  }

  /// 删除评论
  Future<void> deleteComment(String commentId, String momentId) async {
    await _client.from('moment_comments').delete().eq('id', commentId);

    // 更新评论数
    await _client.rpc('decrement_comments', params: {'moment_id': momentId});
  }

  /// 上传朋友圈图片到 Storage
  Future<String> uploadMomentImage(Uint8List bytes, String fileName) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('用户未登录');

    final path = '$userId/$fileName';
    await _client.storage.from('moments').uploadBinary(path, bytes);

    return _client.storage.from('moments').getPublicUrl(path);
  }
}
