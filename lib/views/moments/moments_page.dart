import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:liquid_glass_ui/liquid_glass_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../controllers/moment_controller.dart';
import '../../models/moment.dart';
import 'comment_sheet.dart';
import '../../widgets/loading_indicator.dart';

/// 朋友圈主页
class MomentsPage extends StatelessWidget {
  const MomentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('朋友圈'),
        centerTitle: true,
      ),
      body: GetX<MomentController>(
        init: Get.find<MomentController>(),
        builder: (controller) {
          if (controller.isLoading.value) {
            return const Center(child: LoadingIndicator());
          }

          if (controller.moments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 种子发芽动画
                  Container(
                    width: 100,
                    height: 100,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF4CAF50),
                          Color(0xFF81C784),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.greenAccent,
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.eco,
                        size: 60,
                        color: Colors.white,
                      ),
                    ),
                  )
                      .animate(
                        onPlay: (controller) => controller.repeat(reverse: true),
                      )
                      .scale(
                        begin: const Offset(0.8, 0.8),
                        end: const Offset(1.1, 1.1),
                        duration: 1200.ms,
                        curve: Curves.easeInOut,
                      )
                      .fadeIn(duration: 800.ms),
                  const SizedBox(height: 24),
                  const Text(
                    '还没有动态，分享你的健康日常吧',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: controller.refreshMoments,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: controller.moments.length,
              itemBuilder: (context, index) {
                final moment = controller.moments[index];
                final bool isLiked = controller.isLiked(moment.id);

                return _MomentCard(
                  moment: moment,
                  isLiked: isLiked,
                  index: index,
                  onLike: () => controller.toggleLike(index),
                  onComment: () => Get.bottomSheet(
                  CommentSheet(moment: moment),
                  isScrollControlled: true,
                ),
                ).animate().fadeIn(
                      duration: const Duration(milliseconds: 400),
                      delay: Duration(milliseconds: 50 * index),
                    ).slideY(
                      begin: 0.1,
                      end: 0,
                      duration: const Duration(milliseconds: 400),
                      delay: Duration(milliseconds: 50 * index),
                    );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showPublishSheet(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showPublishSheet(BuildContext context) {
    final textController = TextEditingController();
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '发布动态',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: textController,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: '分享你的想法...',
              ),
              maxLines: 5,
              minLines: 3,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text('取消'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () {
                    if (textController.text.trim().isNotEmpty) {
                      // TODO: 调用发布动态接口
                      Get.back();
                      Get.snackbar('提示', '发布功能开发中');
                    }
                  },
                  child: const Text('发布'),
                ),
              ],
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}

/// 动态卡片组件
class _MomentCard extends StatelessWidget {
  final Moment moment;
  final bool isLiked;
  final int index;
  final VoidCallback onLike;
  final VoidCallback onComment;

  const _MomentCard({
    required this.moment,
    required this.isLiked,
    required this.index,
    required this.onLike,
    required this.onComment,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final glassOpacity = isDark ? 0.2 : 0.12;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: LiquidGlassContainer(
        blur: 6,
        opacity: glassOpacity,
        borderRadius: BorderRadius.circular(20),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 用户信息行
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Icon(
                    Icons.person,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '用户昵称', // TODO: 从 profiles 获取
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      Text(
                        _formatTime(moment.createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 动态内容
            Text(
              moment.content,
              style: TextStyle(
                fontSize: 15,
                color: isDark ? Colors.white : Colors.black87,
                height: 1.5,
              ),
            ),

            // 图片网格（如果有）
            if (moment.images != null && moment.images!.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildImageGrid(context, moment.images!),
            ],

            const SizedBox(height: 12),

            // 点赞和评论按钮
            Row(
              children: [
                _LikeButton(
                  isLiked: isLiked,
                  likeCount: moment.likeCount,
                  onTap: onLike,
                ),
                const SizedBox(width: 24),
                _ActionButton(
                  icon: Icons.chat_bubble_outline,
                  count: moment.commentCount,
                  onTap: onComment,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageGrid(BuildContext context, List<String> images) {
    final imageCount = images.length;
    final crossAxisCount = imageCount <= 2 ? imageCount : (imageCount <= 4 ? 2 : 3);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: imageCount,
      itemBuilder: (context, index) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Icon(
              Icons.image,
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
        );
      },
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) return '刚刚';
    if (diff.inMinutes < 60) return '${diff.inMinutes}分钟前';
    if (diff.inHours < 24) return '${diff.inHours}小时前';
    if (diff.inDays < 7) return '${diff.inDays}天前';

    return '${time.month}/${time.day}';
  }
}

/// 点赞按钮组件
class _LikeButton extends StatelessWidget {
  final bool isLiked;
  final int likeCount;
  final VoidCallback onTap;

  const _LikeButton({
    required this.isLiked,
    required this.likeCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            isLiked ? Icons.favorite : Icons.favorite_border,
            size: 20,
            color: isLiked
                ? Colors.red
                : Theme.of(context).colorScheme.outline,
          )
              .animate(target: isLiked ? 1 : 0)
              .scale(
                begin: const Offset(1, 1),
                end: const Offset(1.2, 1.2),
                duration: const Duration(milliseconds: 150),
                curve: Curves.easeOutBack,
              )
              .then()
              .scale(
                begin: const Offset(1.2, 1.2),
                end: const Offset(1, 1),
                duration: const Duration(milliseconds: 100),
                curve: Curves.easeOut,
              ),
          const SizedBox(width: 4),
          Text(
            likeCount > 0 ? '$likeCount' : '赞',
            style: TextStyle(
              fontSize: 13,
              color: isLiked
                  ? Colors.red
                  : Theme.of(context).colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }
}

/// 操作按钮组件
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final int count;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(width: 4),
          Text(
            count > 0 ? '$count' : '评论',
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }
}
