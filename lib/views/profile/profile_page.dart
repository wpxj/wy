import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/user_controller.dart';
import '../../controllers/health_controller.dart';
import '../../services/health_data_service.dart';
import '../../models/health_data.dart';
import 'package:huangjing_health_v2/widgets/loading_indicator.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> with TickerProviderStateMixin {
  final HealthDataService _healthService = HealthDataService();
  HealthGoals _goals = HealthGoals();
  bool _isLoading = true;
  
  // Animation controllers
  late AnimationController _animationController;
  late List<Animation<double>> _fadeAnimations;
  late List<Animation<Offset>> _slideAnimations;
  
  @override
  void initState() {
    super.initState();
    _initAnimations();
    _loadGoals();
  }
  
  void _initAnimations() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _fadeAnimations = List.generate(6, (index) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            index * 0.12,
            0.6 + index * 0.08,
            curve: Curves.easeOut,
          ),
        ),
      );
    });
    
    _slideAnimations = List.generate(6, (index) {
      return Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            index * 0.12,
            0.6 + index * 0.08,
            curve: Curves.easeOut,
          ),
        ),
      );
    });
    
    _animationController.forward();
  }

  Future<void> _loadGoals() async {
    await _healthService.init();
    final goals = await _healthService.getGoals();
    
    if (mounted) {
      setState(() {
        _goals = goals;
        _isLoading = false;
      });
    }
  }

  Future<void> _saveGoals(HealthGoals newGoals) async {
    await _healthService.saveGoals(newGoals);
    // 直接更新首页的 Rx 变量以确保即时反馈
    HealthController.to.stepsGoalRx.value = newGoals.stepsGoal;
    HealthController.to.waterGoalRx.value = newGoals.waterGoal;
    HealthController.to.sleepGoalRx.value = newGoals.sleepGoal;
    HealthController.to.caloriesGoalRx.value = newGoals.caloriesGoal;
    // 弹出保存成功提示
    Get.snackbar(
      '保存成功',
      '健康目标已更新',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 1),
    );
    // 关闭目标设置弹窗
    if (mounted) {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      setState(() {
        _goals = newGoals;
      });
    }
  }
  
  Future<void> _refreshProfile() async {
    await UserController.to.refresh();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: LoadingIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: _isDark ? ProfileColors.backgroundDark : ProfileColors.backgroundLight,
      appBar: AppBar(
        title: const Text('个人中心'),
        backgroundColor: _isDark ? ProfileColors.backgroundDark : ProfileColors.primary,
        elevation: 0,
        foregroundColor: _isDark ? Colors.white : Colors.black87,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Obx(() => _buildHeaderAnimated(0)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  _buildGoalSectionAnimated(1),
                  const SizedBox(height: 16),
                  _buildSettingSectionAnimated(2),
                  const SizedBox(height: 16),
                  _buildDataSectionAnimated(3),
                  const SizedBox(height: 16),
                  _buildOtherSectionAnimated(4),
                  const SizedBox(height: 16),
                  _buildLogoutButtonAnimated(5),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Color helpers
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;
  Color get _primaryColor => const Color(0xFF4CAF50);
  
  Color get _cardColor => _isDark ? const Color(0xFF1A2E1F) : Colors.white;
  Color get _textPrimary => _isDark ? Colors.white : const Color(0xFF17262A);
  Color get _textSecondary => _isDark ? Colors.white70 : const Color(0xFF4A6572);
  Color get _iconBgColor => _primaryColor.withValues(alpha: 0.1);

  Widget _buildHeaderAnimated(int index) {
    return FadeTransition(
      opacity: _fadeAnimations[index],
      child: SlideTransition(
        position: _slideAnimations[index],
        child: _buildHeader(),
      ),
    );
  }

  Widget _buildGoalSectionAnimated(int index) {
    return FadeTransition(
      opacity: _fadeAnimations[index],
      child: SlideTransition(
        position: _slideAnimations[index],
        child: _buildGoalSection(),
      ),
    );
  }

  Widget _buildSettingSectionAnimated(int index) {
    return FadeTransition(
      opacity: _fadeAnimations[index],
      child: SlideTransition(
        position: _slideAnimations[index],
        child: _buildSettingSection(),
      ),
    );
  }

  Widget _buildDataSectionAnimated(int index) {
    return FadeTransition(
      opacity: _fadeAnimations[index],
      child: SlideTransition(
        position: _slideAnimations[index],
        child: _buildDataSection(),
      ),
    );
  }

  Widget _buildOtherSectionAnimated(int index) {
    return FadeTransition(
      opacity: _fadeAnimations[index],
      child: SlideTransition(
        position: _slideAnimations[index],
        child: _buildOtherSection(),
      ),
    );
  }

  Widget _buildLogoutButtonAnimated(int index) {
    return FadeTransition(
      opacity: _fadeAnimations[index],
      child: SlideTransition(
        position: _slideAnimations[index],
        child: _buildLogoutButton(),
      ),
    );
  }

  Widget _buildHeader() {
    final uc = UserController.to;
    
    return Container(
      width: double.infinity,
      height: 220,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _primaryColor,
            _primaryColor.withValues(alpha: 0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: _primaryColor.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Avatar with primary border
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Obx(() => CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white24,
                  backgroundImage: uc.avatar.isNotEmpty ? NetworkImage(uc.avatar) : null,
                  child: uc.avatar.isEmpty 
                      ? const Icon(Icons.person, size: 40, color: Colors.white)
                      : null,
                )),
              ),
              const SizedBox(height: 12),
              // Nickname - 18px bold
              Text(
                uc.displayName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                uc.email,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12),
              ),
              const SizedBox(height: 12),
              // Body indicators
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildBodyIndicator('年龄', '${uc.age}'),
                    _buildDivider(),
                    _buildBodyIndicator('身高', '${uc.height.toInt()}cm'),
                    _buildDivider(),
                    _buildBodyIndicator('体重', '${uc.weight.toInt()}kg'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBodyIndicator(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 28,
      color: Colors.white30,
      margin: const EdgeInsets.symmetric(horizontal: 16),
    );
  }

  Widget _buildGoalSection() {
    return _buildSection(
      '健康目标设置',
      Icons.flag,
      [
        _buildGoalItem('每日步数目标', '${_goals.stepsGoal} 步', Icons.directions_walk, Colors.blue, () => _showGoalDialog('steps')),
        _buildGoalItem('每日饮水目标', '${_goals.waterGoal} 杯', Icons.water_drop, Colors.cyan, () => _showGoalDialog('water')),
        _buildGoalItem('每日睡眠目标', '${_goals.sleepGoal.toStringAsFixed(1)} 小时', Icons.bedtime, Colors.indigo, () => _showGoalDialog('sleep')),
        _buildGoalItem('每日卡路里目标', '${_goals.caloriesGoal} kcal', Icons.local_fire_department, Colors.orange, () => _showGoalDialog('calories')),
      ],
    );
  }

  Widget _buildSettingSection() {
    return _buildSection(
      '个人设置',
      Icons.person,
      [
        _buildSettingItem('编辑个人信息', Icons.edit, _navigateToProfileEdit),
        _buildSettingItem('通知设置', Icons.notifications, () => Get.toNamed('/notification-settings')),
        _buildSettingItem('隐私设置', Icons.lock, () => Get.toNamed('/privacy-settings')),
      ],
    );
  }
  
  void _navigateToProfileEdit() async {
    final result = await Get.toNamed('/profile-setup', arguments: {'isFirstTime': false});
    if (result == true) {
      _refreshProfile();
    }
  }

  Widget _buildDataSection() {
    return _buildSection(
      '数据管理',
      Icons.storage,
      [
        _buildSettingItem('同步健康数据', Icons.sync, () {}),
        _buildSettingItem('导出健康报告', Icons.download, () {}),
        _buildSettingItem('清除历史数据', Icons.delete_outline, _showClearDataDialog),
      ],
    );
  }

  Widget _buildOtherSection() {
    return _buildSection(
      '其他',
      Icons.more_horiz,
      [
        _buildSettingItem('帮助与反馈', Icons.help_outline, () {}),
        _buildSettingItem('关于我们', Icons.info_outline, () {}),
        _buildSettingItem('版本信息', Icons.new_releases_outlined, () {}),
      ],
    );
  }

  Widget _buildLogoutButton() {
    return InkWell(
      onTap: _logout,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: const Text(
          '退出登录',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.red,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, List<Widget> children) {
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
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _iconBgColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: _primaryColor, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: _isDark ? Colors.white12 : Colors.grey.shade200),
          ...children,
        ],
      ),
    );
  }

  Widget _buildGoalItem(String title, String value, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 14, color: _textPrimary)),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13),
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

  Widget _buildSettingItem(String title, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _iconBgColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: _primaryColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(fontSize: 14, color: _textPrimary),
              ),
            ),
            Icon(Icons.chevron_right, color: _textSecondary),
          ],
        ),
      ),
    );
  }

  void _showGoalDialog(String type) {
    int currentValue = 0;
    String title = '';
    String unit = '';

    switch (type) {
      case 'steps':
        title = '每日步数目标';
        unit = '步';
        currentValue = _goals.stepsGoal < 100 ? 100 : _goals.stepsGoal;
        break;
      case 'water':
        title = '每日饮水目标';
        unit = '杯';
        currentValue = _goals.waterGoal < 1 ? 1 : _goals.waterGoal;
        break;
      case 'sleep':
        title = '每日睡眠目标';
        unit = '小时';
        currentValue = (_goals.sleepGoal * 10).toInt();
        if (currentValue < 30) currentValue = 30;
        break;
      case 'calories':
        title = '每日卡路里目标';
        unit = 'kcal';
        currentValue = _goals.caloriesGoal < 100 ? 100 : _goals.caloriesGoal;
        break;
    }

    int dialogValue = currentValue;

    double min;
    double max;
    switch (type) {
      case 'steps':
        min = 1000;
        max = 100000;
        break;
      case 'water':
        min = 1;
        max = 15;
        break;
      case 'sleep':
        min = 30;
        max = 100;
        break;
      case 'calories':
        min = 100;
        max = 30000;
        break;
      default:
        min = 100;
        max = 30000;
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          dialogValue = dialogValue.clamp(min.toInt(), max.toInt());
          int step = type == 'steps' ? 1000 : (type == 'sleep' ? 5 : 1);

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text(title),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: dialogValue > min
                          ? () => setDialogState(() => dialogValue -= step)
                          : null,
                      icon: Icon(Icons.remove_circle, color: dialogValue > min ? _primaryColor : Colors.grey),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Text(
                        type == 'sleep'
                            ? '${(dialogValue / 10).toStringAsFixed(1)} $unit'
                            : '$dialogValue $unit',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    const SizedBox(width: 20),
                    IconButton(
                      onPressed: () => setDialogState(() => dialogValue += step),
                      icon: Icon(Icons.add_circle, color: _primaryColor),
                    ),
                  ],
                ),
                Slider(
                  value: dialogValue.toDouble(),
                  min: min,
                  max: max,
                  divisions: ((max - min) / step).toInt(),
                  activeColor: _primaryColor,
                  onChanged: (v) => setDialogState(() => dialogValue = v.toInt()),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('取消', style: TextStyle(color: _textSecondary)),
              ),
              ElevatedButton(
                onPressed: () {
                  HealthGoals newGoals;
                  switch (type) {
                    case 'steps':
                      newGoals = _goals.copyWith(stepsGoal: dialogValue);
                      break;
                    case 'water':
                      newGoals = _goals.copyWith(waterGoal: dialogValue);
                      break;
                    case 'sleep':
                      newGoals = _goals.copyWith(sleepGoal: dialogValue / 10);
                      break;
                    case 'calories':
                      newGoals = _goals.copyWith(caloriesGoal: dialogValue);
                      break;
                    default:
                      newGoals = _goals;
                  }
                  _saveGoals(newGoals);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(backgroundColor: _primaryColor),
                child: const Text('保存', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showClearDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('清除历史数据'),
        content: const Text('确定要清除所有历史健康数据吗？此操作不可恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('取消', style: TextStyle(color: _textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Get.snackbar(
                '提示',
                '历史数据已清除',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: _primaryColor,
                colorText: Colors.white,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('确认清除', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _logout() {
    Get.offAllNamed('/login');
  }
}

// Profile page colors
class ProfileColors {
  static const Color primary = Color(0xFF4CAF50);
  static const Color backgroundLight = Color(0xFFF5F7FA);
  static const Color backgroundDark = Color(0xFF0D2818);
  static const Color cardDark = Color(0xFF1A2E1F);
  static const Color iconBgLight = Color(0xFFEDF0F2);
}
