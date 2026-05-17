import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/settings_service.dart';
import '../../services/biometric_service.dart';
import '../../controllers/ai_status_controller.dart';
import 'package:huangjing_health_v2/widgets/loading_indicator.dart';

/// 隐私设置页面
class PrivacySettingsPage extends StatefulWidget {
  const PrivacySettingsPage({super.key});

  @override
  State<PrivacySettingsPage> createState() => _PrivacySettingsPageState();
}

class _PrivacySettingsPageState extends State<PrivacySettingsPage> with TickerProviderStateMixin {
  final SettingsService _settings = SettingsService.instance;
  final BiometricService _biometricService = BiometricService.instance;
  
  // 隐私开关状态
  bool _allowDeepSeekAI = true;
  bool _allowDoubaoAI = true;
  bool _allowAnonymousStats = true;
  bool _biometricLogin = false;
  bool _shareWithFamily = false;
  
  // 生物识别相关状态
  bool _biometricAvailable = false;
  String _biometricTypeName = '生物识别';
  
  // 数据保留选项
  int _dataRetentionDays = 0;
  
  bool _isLoading = true;
  
  // Animation controllers
  late AnimationController _animationController;
  late List<Animation<double>> _fadeAnimations;
  late List<Animation<Offset>> _slideAnimations;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _loadSettings();
    _checkBiometricSupport();
  }
  
  void _initAnimations() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _fadeAnimations = List.generate(8, (index) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            index * 0.1,
            0.5 + index * 0.08,
            curve: Curves.easeOut,
          ),
        ),
      );
    });
    
    _slideAnimations = List.generate(8, (index) {
      return Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            index * 0.1,
            0.5 + index * 0.08,
            curve: Curves.easeOut,
          ),
        ),
      );
    });
    
    _animationController.forward();
  }

  Future<void> _loadSettings() async {
    await _settings.init();
    if (mounted) {
      setState(() {
        _allowDeepSeekAI = _settings.allowDeepSeekAI;
        _allowDoubaoAI = _settings.allowDoubaoAI;
        _allowAnonymousStats = _settings.allowAnonymousStats;
        _biometricLogin = _settings.biometricLogin;
        _shareWithFamily = _settings.shareWithFamily;
        _dataRetentionDays = _settings.dataRetentionDays;
        _isLoading = false;
      });
    }
  }

  Future<void> _checkBiometricSupport() async {
    final isAvailable = await _biometricService.isDeviceSupported();
    final biometricName = await _biometricService.getBiometricTypeName();
    if (mounted) {
      setState(() {
        _biometricAvailable = isAvailable;
        _biometricTypeName = biometricName;
      });
    }
  }

  String get _dataRetentionText {
    if (_dataRetentionDays == 0) return '永久保留';
    return '保留 $_dataRetentionDays 天';
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Color helpers
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;
  Color get _primaryColor => const Color(0xFF4CAF50);
  Color get _cardColor => _isDark ? const Color(0xFF1A2E1F) : Colors.white;
  Color get _textPrimary => _isDark ? Colors.white : const Color(0xFF17262A);
  Color get _textSecondary => _isDark ? Colors.white70 : const Color(0xFF4A6572);

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: LoadingIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: _isDark ? PrivacyColors.backgroundDark : PrivacyColors.backgroundLight,
      appBar: AppBar(
        title: const Text('隐私设置'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: _textPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // AI 服务设置
            _buildSectionAnimated(0, 'AI 服务设置', [
              _buildSwitchTile(
                icon: Icons.smart_toy,
                iconColor: Colors.indigo,
                title: 'DeepSeek AI 分析',
                subtitle: '使用 DeepSeek 分析健康数据',
                value: _allowDeepSeekAI,
                onChanged: (value) async {
                  await _settings.setAllowDeepSeekAI(value);
                  setState(() => _allowDeepSeekAI = value);
                  if (Get.isRegistered<AIStatusController>()) {
                    AIStatusController.to.refreshFromSettings();
                  }
                },
              ),
              Divider(height: 1, color: _isDark ? Colors.white12 : Colors.grey.shade200),
              _buildSwitchTile(
                icon: Icons.smart_toy_outlined,
                iconColor: Colors.orange,
                title: '豆包 AI 分析',
                subtitle: '使用豆包分析健康数据',
                value: _allowDoubaoAI,
                onChanged: (value) async {
                  await _settings.setAllowDoubaoAI(value);
                  setState(() => _allowDoubaoAI = value);
                  if (Get.isRegistered<AIStatusController>()) {
                    AIStatusController.to.refreshFromSettings();
                  }
                },
              ),
            ]),
            const SizedBox(height: 16),

            // 匿名统计
            _buildSectionAnimated(1, '数据统计', [
              _buildSwitchTile(
                icon: Icons.analytics,
                iconColor: Colors.blue,
                title: '允许匿名数据统计',
                subtitle: '帮助我们改进服务（不包含个人信息）',
                value: _allowAnonymousStats,
                onChanged: (value) async {
                  await _settings.setAllowAnonymousStats(value);
                  setState(() => _allowAnonymousStats = value);
                },
              ),
            ]),
            const SizedBox(height: 16),
            
            // 安全设置
            _buildSectionAnimated(2, '安全设置', [
              _buildBiometricTile(),
              Divider(height: 1, color: _isDark ? Colors.white12 : Colors.grey.shade200),
              _buildSwitchTile(
                icon: Icons.family_restroom,
                iconColor: Colors.orange,
                title: '家人健康共享',
                subtitle: '允许家人查看您的健康数据',
                value: _shareWithFamily,
                onChanged: (value) async {
                  await _settings.setShareWithFamily(value);
                  setState(() => _shareWithFamily = value);
                },
              ),
            ]),
            const SizedBox(height: 16),
            
            // 数据管理
            _buildSectionAnimated(3, '数据管理', [
              _buildDataRetentionTile(),
              Divider(height: 1, color: _isDark ? Colors.white12 : Colors.grey.shade200),
              _buildActionTile(
                icon: Icons.download,
                iconColor: Colors.blue,
                title: '导出健康数据',
                subtitle: '下载您的所有健康数据',
                onTap: _exportData,
              ),
              Divider(height: 1, color: _isDark ? Colors.white12 : Colors.grey.shade200),
              _buildActionTile(
                icon: Icons.delete_forever,
                iconColor: Colors.red,
                title: '删除账户',
                subtitle: '永久删除账户和所有数据',
                isDangerous: true,
                onTap: _showDeleteAccountDialog,
              ),
            ]),
            const SizedBox(height: 16),
            
            // 隐私政策
            _buildSectionAnimated(4, '法律信息', [
              _buildActionTile(
                icon: Icons.description,
                iconColor: Colors.grey,
                title: '隐私政策',
                subtitle: '了解我们如何保护您的隐私',
                onTap: _showPrivacyPolicy,
              ),
              Divider(height: 1, color: _isDark ? Colors.white12 : Colors.grey.shade200),
              _buildActionTile(
                icon: Icons.article,
                iconColor: Colors.grey,
                title: '服务条款',
                subtitle: '使用本应用的服务条款',
                onTap: _showTermsOfService,
              ),
            ]),
            const SizedBox(height: 24),
            
            // 版权信息
            _buildCopyrightAnimated(5),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionAnimated(int index, String title, List<Widget> children) {
    return FadeTransition(
      opacity: _fadeAnimations[index],
      child: SlideTransition(
        position: _slideAnimations[index],
        child: _buildSection(title, children),
      ),
    );
  }

  Widget _buildCopyrightAnimated(int index) {
    return FadeTransition(
      opacity: _fadeAnimations[index],
      child: SlideTransition(
        position: _slideAnimations[index],
        child: _buildCopyright(),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: _isDark ? 0.3 : 0.06),
            blurRadius: 16,
            offset: const Offset(4, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: _textSecondary,
              ),
            ),
          ),
          Divider(height: 1, color: _isDark ? Colors.white12 : Colors.grey.shade200),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: _textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: _textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: _primaryColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDangerous = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: isDangerous ? Colors.red : _textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDangerous ? Colors.red.shade300 : _textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: isDangerous ? Colors.red : _textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBiometricTile() {
    if (!_biometricAvailable) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.fingerprint, color: Colors.grey, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '生物识别登录',
                    style: TextStyle(color: _textPrimary),
                  ),
                  Text(
                    '当前设备不支持生物识别',
                    style: TextStyle(fontSize: 12, color: _textSecondary),
                  ),
                ],
              ),
            ),
            Icon(Icons.warning_amber, color: _textSecondary),
          ],
        ),
      );
    }

    return InkWell(
      onTap: () => _handleBiometricToggle(!_biometricLogin),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.fingerprint, color: _primaryColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '生物识别登录',
                    style: TextStyle(color: _textPrimary),
                  ),
                  Text(
                    '使用 $_biometricTypeName 快速登录',
                    style: TextStyle(fontSize: 12, color: _textSecondary),
                  ),
                ],
              ),
            ),
            Switch(
              value: _biometricLogin,
              onChanged: _handleBiometricToggle,
              activeThumbColor: _primaryColor,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleBiometricToggle(bool value) async {
    if (value) {
      final success = await _biometricService.authenticate(
        reason: '验证身份以开启 $_biometricTypeName 登录',
      );
      
      if (success) {
        await _settings.setBiometricLogin(true);
        setState(() => _biometricLogin = true);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('已开启 $_biometricTypeName 登录'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: _primaryColor,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('验证失败，无法开启生物识别登录'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } else {
      await _settings.setBiometricLogin(false);
      setState(() => _biometricLogin = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('已关闭 $_biometricTypeName 登录'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: _textSecondary,
          ),
        );
      }
    }
  }

  Widget _buildDataRetentionTile() {
    return InkWell(
      onTap: _showDataRetentionDialog,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.teal.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.history, color: Colors.teal, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '数据保留期限',
                    style: TextStyle(color: _textPrimary),
                  ),
                  Text(
                    _dataRetentionText,
                    style: TextStyle(fontSize: 12, color: _textSecondary),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: _textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildCopyright() {
    return Center(
      child: Column(
        children: [
          Text(
            '黄精健康 v1.0.0',
            style: TextStyle(color: _textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            '© 2024 黄精健康. 保留所有权利.',
            style: TextStyle(color: _textSecondary.withValues(alpha: 0.7), fontSize: 12),
          ),
        ],
      ),
    );
  }

  void _showDataRetentionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('数据保留期限'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '选择您的健康数据保留期限。超过期限的数据将自动删除。',
              style: TextStyle(color: _textSecondary),
            ),
            const SizedBox(height: 16),
            ...([0, 30, 90, 180, 365]).map((days) => RadioListTile<int>(
              title: Text(days == 0 ? '永久保留' : '保留 $days 天', style: TextStyle(color: _textPrimary)),
              value: days,
              groupValue: _dataRetentionDays,
              activeColor: _primaryColor,
              onChanged: (value) async {
                if (value != null) {
                  await _settings.setDataRetentionDays(value);
                  setState(() => _dataRetentionDays = value);
                  Navigator.pop(context);
                }
              },
            )),
          ],
        ),
      ),
    );
  }

  void _exportData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('导出健康数据'),
        content: const Text(
          '您的健康数据将生成为一份PDF报告，包含所有历史健康记录和统计数据。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('取消', style: TextStyle(color: _textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('数据导出请求已提交，请稍候...'),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: _primaryColor,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: _primaryColor),
            child: const Text('确认导出', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('删除账户'),
          ],
        ),
        content: const Text(
          '确定要永久删除您的账户吗？此操作不可恢复，将删除：\n\n'
          '• 所有个人资料\n'
          '• 所有健康记录\n'
          '• 所有设置偏好\n\n'
          '请输入您的密码以确认删除。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('取消', style: TextStyle(color: _textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('账户删除需要验证身份，请联系客服'),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('删除账户', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: _isDark ? Colors.white24 : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                '隐私政策',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _textPrimary),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                child: Text(
                  '''隐私政策

更新日期：2024年1月1日

【信息收集】
我们收集您主动提供的健康相关信息，包括：
- 个人基本信息（年龄、性别、身高、体重）
- 健康数据（步数、饮水量、睡眠时间、心率等）
- 设备信息（用于提供更好的服务）

【信息使用】
您的信息将用于：
- 提供个性化的健康分析和建议
- 生成健康报告和统计数据
- 改进我们的产品和服务

【信息保护】
我们采用行业标准的安全措施保护您的数据，包括数据加密、访问控制等。

【您的权利】
您有权：
- 访问您的个人数据
- 更正不准确的数据
- 删除您的账户和数据
- 导出您的数据

【联系我们】
如有任何隐私相关问题，请联系我们。''',
                  style: TextStyle(height: 1.6, color: _textPrimary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTermsOfService() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: _isDark ? Colors.white24 : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                '服务条款',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _textPrimary),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                child: Text(
                  '''服务条款

更新日期：2024年1月1日

【服务说明】
黄精健康是一款健康管理应用，旨在帮助用户追踪和分析健康数据。

【使用规范】
使用本应用时，您应该：
- 提供真实准确的健康信息
- 不利用本应用从事违法活动
- 妥善保管您的账户信息

【免责声明】
- 本应用提供的健康建议仅供参考
- 不能替代专业医疗建议
- 请咨询医生获取专业医疗意见

【账户管理】
- 账户仅限本人使用
- 禁止转让账户
- 我们保留终止服务的权利

【联系我们】
如有任何问题，请联系我们。''',
                  style: TextStyle(height: 1.6, color: _textPrimary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Privacy settings colors
class PrivacyColors {
  static const Color primary = Color(0xFF4CAF50);
  static const Color backgroundLight = Color(0xFFF5F7FA);
  static const Color backgroundDark = Color(0xFF0D2818);
  static const Color cardDark = Color(0xFF1A2E1F);
}
