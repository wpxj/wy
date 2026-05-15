import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../services/auth_service.dart';
import '../services/avatar_storage_service.dart';

/// 用户信息控制器 - 管理全局用户状态
class UserController extends GetxController {
  static UserController get to => Get.find();

  final AuthService _authService = AuthService.instance;
  final AvatarStorageService _avatarService = AvatarStorageService.instance;

  // 响应式用户资料
  final _uid = 0.obs;
  final _nickname = ''.obs;
  final _age = 25.obs;
  final _gender = '男'.obs;
  final _height = 170.0.obs;
  final _weight = 65.0.obs;
  final _phone = ''.obs;
  final _avatar = ''.obs;
  final _isProfileCompleted = false.obs;
  final _isLoading = true.obs;
  final _isUploadingAvatar = false.obs;

  // Getters
  int get uid => _uid.value;
  String get nickname => _nickname.value;
  int get age => _age.value;
  String get gender => _gender.value;
  double get height => _height.value;
  double get weight => _weight.value;
  String get phone => _phone.value;
  String get avatar => _avatar.value;
  bool get isProfileCompleted => _isProfileCompleted.value;
  bool get isLoading => _isLoading.value;
  bool get isUploadingAvatar => _isUploadingAvatar.value;

  /// 获取格式化的UID (6位数)
  String get formattedUid {
    return _uid.value.toString().padLeft(6, '0');
  }

  /// 获取用户邮箱
  String get email => _authService.userEmail ?? '';

  @override
  void onInit() {
    super.onInit();
    loadUserProfile();
  }

  /// 加载用户资料
  Future<void> loadUserProfile() async {
    _isLoading.value = true;
    try {
      final profile = await _authService.getUserProfile();
      if (profile != null) {
        _uid.value = profile.uid ?? await _generateUid();
        _nickname.value = profile.nickname ?? '';
        _age.value = profile.age ?? 25;
        _gender.value = profile.gender ?? '男';
        _height.value = profile.height ?? 170;
        _weight.value = profile.weight ?? 65;
        _phone.value = profile.phone ?? '';
        _avatar.value = profile.avatar ?? '';
        _isProfileCompleted.value = profile.isProfileCompleted;

        // 保存UID到数据库
        if (profile.uid == null) {
          await _authService.updateUserProfile(uid: _uid.value);
        }
      } else {
        // 首次登录，生成新UID
        _uid.value = await _generateUid();
      }
    } catch (e) {
      debugPrint('[UserController] 加载用户资料失败: $e');
      _uid.value = await _generateUid();
    } finally {
      _isLoading.value = false;
    }
  }

  /// 生成新的UID (从000001开始)
  Future<int> _generateUid() async {
    final maxUid = await _authService.getMaxUid();
    return maxUid + 1;
  }

  /// 更新用户资料
  Future<bool> updateProfile({
    String? nickname,
    int? age,
    String? gender,
    double? height,
    double? weight,
    int? uid,
  }) async {
    final success = await _authService.updateUserProfile(
      nickname: nickname,
      age: age,
      gender: gender,
      height: height,
      weight: weight,
      uid: uid,
    );

    if (success) {
      if (nickname != null) _nickname.value = nickname;
      if (age != null) _age.value = age;
      if (gender != null) _gender.value = gender;
      if (height != null) _height.value = height;
      if (weight != null) _weight.value = weight;
      if (uid != null) _uid.value = uid;
    }

    return success;
  }

  /// 更新头像（上传到云端）
  Future<bool> updateAvatar(String localPath) async {
    if (localPath.isEmpty) {
      return await _removeAvatar();
    }

    _isUploadingAvatar.value = true;

    try {
      // 删除旧头像（如果存在）
      if (_avatar.value.isNotEmpty) {
        await _avatarService.deleteAvatar(_avatar.value);
      }

      // 上传新头像到 Supabase Storage
      final avatarUrl = await _avatarService.uploadAvatar(localPath);

      if (avatarUrl != null) {
        // 保存 URL 到数据库
        final success = await _authService.updateUserProfile(avatar: avatarUrl);
        if (success) {
          _avatar.value = avatarUrl;
          return true;
        }
      }
      return false;
    } catch (e) {
      debugPrint('[UserController] 更新头像失败: $e');
      return false;
    } finally {
      _isUploadingAvatar.value = false;
    }
  }

  /// 移除头像
  Future<bool> _removeAvatar() async {
    try {
      // 删除云端头像
      if (_avatar.value.isNotEmpty) {
        await _avatarService.deleteAvatar(_avatar.value);
      }

      // 更新数据库
      final success = await _authService.updateUserProfile(avatar: '');
      if (success) {
        _avatar.value = '';
      }
      return success;
    } catch (e) {
      debugPrint('[UserController] 移除头像失败: $e');
      return false;
    }
  }

  /// 更新手机号
  Future<bool> updatePhone(String phone) async {
    final success = await _authService.updateUserProfile(phone: phone);
    if (success) {
      _phone.value = phone;
    }
    return success;
  }

  /// 保存完整用户资料（首次设置）
  Future<bool> saveProfile({
    required String nickname,
    required int age,
    required String gender,
    required double height,
    required double weight,
  }) async {
    final success = await _authService.saveUserProfile(
      nickname: nickname,
      age: age,
      gender: gender,
      height: height,
      weight: weight,
    );

    if (success) {
      _nickname.value = nickname;
      _age.value = age;
      _gender.value = gender;
      _height.value = height;
      _weight.value = weight;
      _isProfileCompleted.value = true;
    }

    return success;
  }

  /// 获取显示名称（昵称优先，否则显示邮箱前缀）
  String get displayName {
    if (_nickname.value.isNotEmpty) {
      return _nickname.value;
    }
    final email = _authService.userEmail;
    if (email != null && email.isNotEmpty) {
      return email.split('@').first;
    }
    return '用户';
  }

  /// 刷新用户资料
  @override
  Future<void> refresh() async {
    await loadUserProfile();
  }
}
