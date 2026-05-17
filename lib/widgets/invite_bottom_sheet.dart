import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../services/auth_service.dart';
import '../services/invite_service.dart';
import 'package:huangjing_health_v2/widgets/loading_indicator.dart';

/// 邀请码底部弹窗组件
class InviteBottomSheet extends StatefulWidget {
  const InviteBottomSheet({super.key});

  @override
  State<InviteBottomSheet> createState() => _InviteBottomSheetState();
}

class _InviteBottomSheetState extends State<InviteBottomSheet> {
  String? _inviteCode;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadInviteCode();
  }

  Future<void> _loadInviteCode() async {
    final userId = AuthService.instance.userId;
    if (userId == null) return;

    setState(() => _isLoading = true);
    final code = await InviteService.instance.getInviteCode(userId);
    setState(() {
      _inviteCode = code;
      _isLoading = false;
    });
  }

  Future<void> _generateInviteCode() async {
    final userId = AuthService.instance.userId;
    if (userId == null) return;

    setState(() => _isLoading = true);
    final code = InviteService.instance.generateInviteCode(userId);
    await InviteService.instance.saveInviteCode(userId, code);
    setState(() {
      _inviteCode = code;
      _isLoading = false;
    });
  }

  void _copyInviteCode() {
    if (_inviteCode != null) {
      Clipboard.setData(ClipboardData(text: _inviteCode!));
      Get.snackbar(
        '复制成功',
        '邀请码已复制到剪贴板',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade800,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 顶部装饰条
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          // 标题
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.card_giftcard, color: Colors.orange.shade400, size: 28),
              ),
              const SizedBox(width: 12),
              const Text(
                '邀请好友',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '每成功邀请1位好友注册，双方各获得健康积分奖励',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
          ),
          const SizedBox(height: 24),
          // 邀请码展示区
          if (_isLoading)
            LoadingIndicator()
          else if (_inviteCode != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange.shade100, Colors.orange.shade50],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    '您的邀请码',
                    style: TextStyle(color: Colors.orange.shade700, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _inviteCode!,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange.shade800,
                          letterSpacing: 4,
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        onPressed: _copyInviteCode,
                        icon: Icon(Icons.copy, color: Colors.orange.shade700),
                        tooltip: '复制',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '分享给好友，好友注册时输入此码',
                    style: TextStyle(color: Colors.orange.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
          ] else ...[
            // 没有邀请码时的显示
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  Icon(Icons.card_giftcard, size: 48, color: Colors.orange.shade300),
                  const SizedBox(height: 12),
                  Text(
                    '生成专属邀请码，邀请好友得奖励',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _generateInviteCode,
                    icon: const Icon(Icons.add),
                    label: const Text('生成邀请码'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          // 使用说明
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue.shade400, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '每个邀请码最多可使用3次，被邀请人注册成功后，邀请人将获得奖励。',
                    style: TextStyle(color: Colors.blue.shade700, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
