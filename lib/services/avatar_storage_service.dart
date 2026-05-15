import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart' show XFile;

/// 头像存储服务
class AvatarStorageService {
  static AvatarStorageService get instance => _instance ??= AvatarStorageService._();
  static AvatarStorageService? _instance;

  AvatarStorageService._();

  final SupabaseClient _client = Supabase.instance.client;

  /// 上传头像到 Supabase Storage
  /// [localPath] 图片文件路径（支持 file:// 和 content:// URI）
  /// 返回公开访问的 URL
  Future<String?> uploadAvatar(String localPath) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        debugPrint('[AvatarStorage] 用户未登录，无法上传头像');
        return null;
      }

      if (localPath.isEmpty) {
        debugPrint('[AvatarStorage] 文件路径为空');
        return null;
      }

      debugPrint('[AvatarStorage] 开始上传: $localPath');

      // 使用 XFile 读取字节（支持 content:// 和 file:// URI）
      final xFile = XFile(localPath);
      final bytes = await xFile.readAsBytes();
      final mimeType = xFile.mimeType ?? 'image/jpeg';
      
      debugPrint('[AvatarStorage] 文件大小: ${bytes.length} bytes, 类型: $mimeType');

      // 从 MIME 类型获取扩展名
      String extension = 'jpg';
      if (mimeType.contains('png')) {
        extension = 'png';
      } else if (mimeType.contains('gif')) {
        extension = 'gif';
      } else if (mimeType.contains('webp')) {
        extension = 'webp';
      }

      // 路径格式: 用户ID/头像.png
      final storagePath = '$userId/avatar.$extension';

      // 上传到 Supabase Storage（upsert: true 允许覆盖已存在的文件）
      await _client.storage.from('avatars').uploadBinary(
        storagePath,
        bytes,
        fileOptions: const FileOptions(upsert: true),
      );

      // 获取公开访问的 URL
      final publicUrl = _client.storage.from('avatars').getPublicUrl(storagePath);
      
      debugPrint('[AvatarStorage] 头像上传成功: $publicUrl');
      return publicUrl;
    } catch (e) {
      debugPrint('[AvatarStorage] 头像上传失败: $e');
      return null;
    }
  }

  /// 删除用户头像
  Future<bool> deleteAvatar(String avatarUrl) async {
    try {
      if (avatarUrl.isEmpty) return true;

      // 从 URL 中提取文件路径
      final uri = Uri.parse(avatarUrl);
      final pathSegments = uri.pathSegments;
      if (pathSegments.isEmpty) return true;

      // 提取 'avatars/文件名' 路径
      final filePath = pathSegments.sublist(pathSegments.indexOf('avatars')).join('/');

      await _client.storage.from('avatars').remove([filePath]);
      debugPrint('[AvatarStorage] 头像删除成功');
      return true;
    } catch (e) {
      debugPrint('[AvatarStorage] 头像删除失败: $e');
      return false;
    }
  }

  /// 检查 Storage bucket 是否存在
  Future<bool> isBucketExists() async {
    try {
      await _client.storage.getBucket('avatars');
      return true;
    } catch (e) {
      return false;
    }
  }

  /// 创建 avatars 存储桶（如果不存在）
  Future<bool> createBucketIfNotExists() async {
    try {
      final exists = await isBucketExists();
      if (!exists) {
        await _client.storage.createBucket(
          'avatars',
          BucketOptions(
            public: true, // 公开访问
            fileSizeLimit: '2097152', // 2MB 限制
          ),
        );
        debugPrint('[AvatarStorage] 创建 avatars 存储桶成功');
      }
      return true;
    } catch (e) {
      debugPrint('[AvatarStorage] 创建存储桶失败: $e');
      return false;
    }
  }
}
