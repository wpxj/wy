import 'package:get/get.dart';
import '../models/moment.dart';
import '../services/moment_service.dart';
import 'package:flutter/foundation.dart';

/// 朋友圈控制器 - 管理动态列表的响应式状态
class MomentController extends GetxController {
  static MomentController get to => Get.find();

  final MomentService _momentService = MomentService();

  // 响应式动态列表
  final moments = <Moment>[].obs;
  final isLoading = true.obs;

  // 当前用户点赞状态（key: momentId, value: isLiked）
  final Map<String, bool> _likeStatus = {};

  @override
  void onInit() {
    super.onInit();
    // TODO: 考虑延迟加载，待用户登录后再调用
    loadMoments();
  }

  /// 加载动态列表
  Future<void> loadMoments() async {
    isLoading.value = true;
    try {
      final list = await _momentService.getMoments();
      moments.assignAll(list);

      // 预加载点赞状态
      for (final moment in list) {
        _likeStatus[moment.id] = await _momentService.hasLiked(moment.id);
      }
    } catch (e) {
      debugPrint('[MomentController] 加载动态失败: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// 刷新动态列表
  Future<void> refreshMoments() async {
    await loadMoments();
  }

  /// 检查指定动态是否已点赞
  bool isLiked(String momentId) {
    return _likeStatus[momentId] ?? false;
  }

  /// 切换点赞状态并更新 UI
  Future<void> toggleLike(int index) async {
    if (index < 0 || index >= moments.length) return;

    final moment = moments[index];
    final wasLiked = _likeStatus[moment.id] ?? false;

    // 先更新 UI
    _likeStatus[moment.id] = !wasLiked;
    moments[index] = moment.copyWith(
      likeCount: wasLiked
          ? (moment.likeCount - 1).clamp(0, moment.likeCount)
          : moment.likeCount + 1,
    );
    moments.refresh();

    try {
      await _momentService.toggleLike(moment.id);
    } catch (e) {
      // 失败则回滚
      _likeStatus[moment.id] = wasLiked;
      moments[index] = moment;
      moments.refresh();
      Get.snackbar('错误', '操作失败');
    }
  }

  /// 添加评论并刷新
  Future<void> addComment(int index, String content) async {
    if (index < 0 || index >= moments.length) return;
    if (content.trim().isEmpty) return;

    final moment = moments[index];

    try {
      await _momentService.addComment(
        momentId: moment.id,
        content: content.trim(),
      );

      // 更新评论数
      moments[index] = moment.copyWith(
        commentCount: moment.commentCount + 1,
      );
      moments.refresh();
    } catch (e) {
      Get.snackbar('错误', '评论失败');
    }
  }

  /// 获取动态的评论列表
  Future<List<MomentComment>> getComments(String momentId) async {
    try {
      return await _momentService.getComments(momentId);
    } catch (e) {
      return [];
    }
  }
}
