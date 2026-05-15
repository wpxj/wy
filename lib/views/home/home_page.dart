import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:liquid_glass_ui/liquid_glass_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../controllers/user_controller.dart';
import '../../controllers/health_controller.dart';
import '../../controllers/weight_controller.dart';
import '../../controllers/weather_controller.dart';
import '../../services/auth_service.dart';
import '../../services/invite_service.dart';
import '../profile/profile_page.dart';
import '../profile/profile_detail_page.dart';
import '../chat/chat_page.dart';
import '../weather/weather_page.dart';
import 'data_page.dart';

/// ============================================================================
/// 设计系统常量 (HuangJing Design Rules)
/// ============================================================================
class AppColors {
  // 主色调
  static const Color primary = Color(0xFF4CAF50);
  static const Color primaryLight = Color(0xFF81C784);
  static const Color primaryGradientStart = Color(0xFF4CAF50);
  static const Color primaryGradientEnd = Color(0xFF81C784);

  // HuangJing Design Rules 颜色系统
  static const Color nearlyBlue = Color(0xFF00B6F0);        // 主强调色
  static const Color nearlyDarkBlue = Color(0xFF2633C5);    // 深色强调
  static const Color nearlyBlack = Color(0xFF213333);       // 深色背景
  static const Color nearlyTeal = Color(0xFF54D3C2);        // 酒店预订主题主色
  static const Color notWhite = Color(0xFFEDF0F2);          // 次级背景
  static const Color darkGrey = Color(0xFF313A44);          // 深色图标
  static const Color deactivatedText = Color(0xFF767676);   // 禁用状态

  // 中性色
  static const Color nearlyWhite = Color(0xFFFFFFFF);
  static const Color backgroundLight = Color(0xFFF5F7FA);
  static const Color backgroundDark = Color(0xFF0D2818);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF1A3D2E);
  static const Color grey = Color(0xFF3A5160);
  static const Color lightGrey = Color(0xFF8A9BA8);

  // 文字色 (HuangJing Design Rules)
  static const Color darkerText = Color(0xFF17262A);        // 标题文字
  static const Color darkText = Color(0xFF253840);          // 正文文字
  static const Color lightText = Color(0xFF4A6572);         // 辅助文字
  static const Color lightTextDark = Color(0xFFB8C5CC);     // 暗色模式辅助文字

  // 间距
  static const double spacingXs = 4;
  static const double spacingSm = 8;
  static const double spacingMd = 12;
  static const double spacingLg = 16;
  static const double spacingXl = 18;
  static const double spacingXxl = 24;

  // 圆角
  static const double radiusSm = 4;
  static const double radiusMd = 8;
  static const double radiusLg = 12;
  static const double radiusXl = 16;
  static const double radiusXxl = 24;

  // 阴影 (HuangJing Design Rules: opacity 0.6)
  static BoxShadow cardShadow(bool isDark) => BoxShadow(
        color: isDark ? Colors.black.withValues(alpha: 0.6) : Colors.grey.withValues(alpha: 0.6),
        offset: const Offset(4, 4),
        blurRadius: 16,
      );

  static BoxShadow get lightShadow => BoxShadow(
        color: AppColors.grey.withValues(alpha: 0.2),
        offset: const Offset(0, 2),
        blurRadius: 8,
      );
}

/// ============================================================================
/// 首页主页面
/// ============================================================================
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const _HomeContent(),
    const DataPage(),
    const ChatPage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = _isDarkMode(context);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: _buildBottomNav(isDark),
    );
  }

  bool _isDarkMode(BuildContext context) {
    final brightness = MediaQuery.platformBrightnessOf(context);
    return brightness == Brightness.dark;
  }

  Widget _buildBottomNav(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.grey,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: '首页'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart_outlined), activeIcon: Icon(Icons.bar_chart), label: '数据'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), activeIcon: Icon(Icons.chat_bubble), label: '聊天'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: '我的'),
        ],
      ),
    );
  }
}

/// ============================================================================
/// 首页内容
/// ============================================================================
class _HomeContent extends StatefulWidget {
  const _HomeContent();

  @override
  State<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<_HomeContent> {
  final List<Map<String, dynamic>> _healthFeatures = [
    {'icon': Icons.directions_walk, 'title': '运动记录', 'color': AppColors.nearlyBlue, 'route': '/steps'},
    {'icon': Icons.water_drop, 'title': '饮水记录', 'color': AppColors.nearlyTeal, 'route': '/water'},
    {'icon': Icons.bedtime, 'title': '睡眠分析', 'color': AppColors.nearlyDarkBlue, 'route': '/sleep'},
    {'icon': Icons.local_fire_department, 'title': '卡路里', 'color': AppColors.primary, 'route': '/steps'},
    {'icon': Icons.favorite, 'title': '心率监测', 'color': Colors.red, 'route': '/heart'},
    {'icon': Icons.monitor_weight, 'title': '体重记录', 'color': AppColors.darkGrey, 'route': '/weight'},
  ];

  final List<String> _tips = [
    '建议每天饮水量保持在 1500-2000ml',
    '保持每天 7-8 小时的充足睡眠',
    '每天步行 10000 步有助于保持健康',
    '定时起身活动，减少久坐时间',
  ];

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<WeatherController>()) {
      WeatherController.to.fetchWeather();
    }
  }

  bool get _isDark {
    final brightness = MediaQuery.platformBrightnessOf(context);
    return brightness == Brightness.dark;
  }

  Color get _bgColor => _isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
  Color get _cardColor => _isDark ? AppColors.cardDark : AppColors.cardLight;
  Color get _textPrimary => _isDark ? AppColors.nearlyWhite : AppColors.darkerText;
  Color get _textSecondary => _isDark ? AppColors.lightTextDark : AppColors.lightText;
  Color get _textMuted => _isDark ? AppColors.lightTextDark : AppColors.grey;

  @override
  Widget build(BuildContext context) {
    return GetX<HealthController>(
      builder: (controller) {
        if (controller.isLoading) {
          return Scaffold(
            backgroundColor: _bgColor,
            body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
          );
        }

        final data = controller.todayData;
        final todayData = {
          'steps': data?.steps ?? 0,
          'stepsGoal': data?.stepsGoal ?? 10000,
          'water': data?.water ?? 0,
          'waterGoal': data?.waterGoal ?? 8,
          'sleep': data?.sleepHours ?? 0,
          'sleepGoal': data?.sleepGoal ?? 8,
          'calories': data?.calories ?? 0,
          'heartRate': data?.heartRate ?? 0,
        };

        return Scaffold(
          backgroundColor: _bgColor,
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                await controller.refreshData();
                try {
                  await WeightController.to.refreshData();
                } catch (_) {}
              },
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, controller),
                    _buildHealthOverview(todayData, context),
                    _buildQuickActions(context),
                    _buildHealthFeatures(context),
                    _buildHealthTips(context),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // =========================================================================
  // 顶部问候区域 - 简化渐变 + 玻璃拟态效果 (blur: 8)
  // =========================================================================
  Widget _buildHeader(BuildContext context, HealthController controller) {
    return Container(
      margin: const EdgeInsets.all(AppColors.spacingLg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryGradientStart, AppColors.primaryGradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppColors.radiusXl),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // 背景装饰圆
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
          ),
          Positioned(
            left: -20,
            bottom: 20,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          // 主内容
          Padding(
            padding: const EdgeInsets.all(AppColors.spacingLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_getGreeting(), style: const TextStyle(color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: AppColors.spacingXs),
                        Obx(() => Text(
                              UserController.to.displayName,
                              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                            )),
                      ],
                    ),
                    Row(
                      children: [
                        _buildIconButton(Icons.card_giftcard, () => _showInviteDialog(context)),
                        const SizedBox(width: AppColors.spacingSm),
                        _buildIconButton(Icons.person, () => _showUserMenu(context), isCircle: true),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppColors.spacingLg),
                // 天气卡片 - LiquidGlassContainer (blur: 8)
                _buildWeatherCard(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback onPressed, {bool isCircle = false}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(isCircle ? 25 : 20),
        splashColor: Colors.white.withValues(alpha: 0.2),
        highlightColor: Colors.white.withValues(alpha: 0.1),
        child: Container(
          width: isCircle ? 50 : null,
          height: 40,
          padding: isCircle ? null : const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(isCircle ? 25 : 20),
          ),
          child: Center(child: Icon(icon, color: Colors.white, size: 22)),
        ),
      ),
    );
  }

  Widget _buildWeatherCard(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Get.to(() => const WeatherPage()),
        borderRadius: BorderRadius.circular(AppColors.radiusLg),
      child: LiquidGlassContainer(
        blur: 8,
        opacity: 0.15,
        borderRadius: BorderRadius.circular(AppColors.radiusLg),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              const Icon(Icons.calendar_today, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Text(_getCurrentDate(), style: const TextStyle(color: Colors.white, fontSize: 16)),
              const Spacer(),
              Obx(() {
                final weatherController = Get.isRegistered<WeatherController>() ? WeatherController.to : null;
                if (weatherController != null && weatherController.temperature.value != 0) {
                  return Row(
                    children: [
                      // 城市名
                      Container(
                        constraints: const BoxConstraints(maxWidth: 50),
                        child: Text(
                          weatherController.cityName.value.isNotEmpty
                              ? weatherController.cityName.value
                              : '--',
                          style: const TextStyle(color: Colors.white, fontSize: 11),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildWeatherIcon(weatherController.weatherText.value)
                          .animate(onPlay: (c) => c.repeat(reverse: true))
                          .moveY(begin: 0, end: -3, duration: const Duration(seconds: 2), curve: Curves.easeInOut),
                      const SizedBox(width: 5),
                      Text('${weatherController.weatherText.value} ${weatherController.temperature.value.toInt()}°C',
                          style: const TextStyle(color: Colors.white)),
                    ],
                  );
                }
                return Row(
                  children: [
                    // 城市名（默认）
                    Container(
                      constraints: const BoxConstraints(maxWidth: 50),
                      child: const Text('--', style: TextStyle(color: Colors.white, fontSize: 11)),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.wb_sunny, color: Colors.yellow, size: 20)
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .moveY(begin: 0, end: -3, duration: const Duration(seconds: 2), curve: Curves.easeInOut),
                    const SizedBox(width: 5),
                    const Text('晴 --°C', style: TextStyle(color: Colors.white)),
                  ],
                );
              }),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: Colors.white70, size: 20),
            ],
          ),
        ),
      ),
    ));
  }

  Widget _buildWeatherIcon(String weatherText) {
    IconData icon;
    Color color;
    switch (weatherText.toLowerCase()) {
      case '晴':
        icon = Icons.wb_sunny;
        color = Colors.yellow;
        break;
      case '多云':
      case '阴':
        icon = Icons.cloud;
        color = Colors.grey;
        break;
      case '雨':
      case '小雨':
      case '中雨':
      case '大雨':
        icon = Icons.water_drop;
        color = Colors.lightBlue;
        break;
      case '雪':
      case '小雪':
      case '中雪':
        icon = Icons.ac_unit;
        color = Colors.white;
        break;
      case '雷':
        icon = Icons.flash_on;
        color = Colors.amber;
        break;
      default:
        icon = Icons.cloud;
        color = Colors.grey;
    }
    return Icon(icon, color: color, size: 20);
  }

  // =========================================================================
  // 健康数据概览 - 模板项目卡片风格
  // =========================================================================
  Widget _buildHealthOverview(Map<String, dynamic> todayData, BuildContext context) {
    final weightController = Get.find<WeightController>();
    final weight = weightController.currentWeight;
    final bmi = weightController.currentBmi;
    final bmiCategory = weightController.bmiCategory;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppColors.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题区域
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppColors.spacingSm),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryLight],
                  ),
                  borderRadius: BorderRadius.circular(AppColors.radiusMd),
                ),
                child: const Icon(Icons.favorite, color: Colors.white, size: 18),
              ),
              const SizedBox(width: AppColors.spacingSm),
              Text('今日健康数据', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _textPrimary)),
            ],
          ),
          const SizedBox(height: AppColors.spacingLg),

          // 四宫格卡片 - 白色背景、16px圆角、轻柔阴影、主色进度条、错落淡入动画
          _buildDataGrid(todayData, weight, bmi, bmiCategory),
        ],
      ),
    );
  }

  Widget _buildDataGrid(Map<String, dynamic> todayData, double weight, double? bmi, String bmiCategory) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildDataCard('步数', '${todayData['steps']}', '${todayData['stepsGoal']}', Icons.directions_walk, AppColors.nearlyBlue, 0)),
            const SizedBox(width: AppColors.spacingSm),
            Expanded(child: _buildDataCard('饮水', '${todayData['water']}杯', '${todayData['waterGoal']}杯', Icons.water_drop, AppColors.nearlyTeal, 1)),
          ],
        ),
        const SizedBox(height: AppColors.spacingSm),
        Row(
          children: [
            Expanded(child: _buildDataCard('睡眠', '${todayData['sleep']}h', '${todayData['sleepGoal']}h', Icons.bedtime, AppColors.nearlyDarkBlue, 2)),
            const SizedBox(width: AppColors.spacingSm),
            Expanded(child: _buildDataCard('心率', '${todayData['heartRate']}', 'bpm', Icons.favorite, Colors.red, 3)),
          ],
        ),
        const SizedBox(height: AppColors.spacingSm),
        Row(
          children: [
            Expanded(child: _buildDataCard('体重', weight > 0 ? weight.toStringAsFixed(1) : '--', 'kg', Icons.monitor_weight, AppColors.darkGrey, 4)),
            const SizedBox(width: AppColors.spacingSm),
            Expanded(child: _buildDataCard('BMI', bmi != null ? bmi.toStringAsFixed(1) : '--', bmiCategory, Icons.assessment, _getBmiColor(bmiCategory), 5)),
          ],
        ),
      ],
    );
  }

  Widget _buildDataCard(String title, String value, String goal, IconData icon, Color color, int index) {
    final progress = title == '心率'
        ? 0.7
        : (int.tryParse(value.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0) /
            (int.tryParse(goal.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(AppColors.radiusXl),
        child: Container(
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(AppColors.radiusXl),
            boxShadow: [AppColors.cardShadow(_isDark)],
          ),
          padding: const EdgeInsets.all(AppColors.spacingLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 圆形图标背景
              Container(
                padding: const EdgeInsets.all(AppColors.spacingSm + 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: AppColors.spacingSm + 4),
              Text(title, style: TextStyle(fontSize: 14, color: _textMuted, fontWeight: FontWeight.w600)),
              const SizedBox(height: AppColors.spacingXs),
              Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: AppColors.spacingXs),
              Text('目标: $goal', style: TextStyle(fontSize: 12, color: _textSecondary)),
              const SizedBox(height: AppColors.spacingSm),
              // 主色进度条
              ClipRRect(
                borderRadius: BorderRadius.circular(AppColors.radiusSm),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  backgroundColor: _isDark ? Colors.white12 : Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  minHeight: 4,
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: 100 * index), duration: const Duration(milliseconds: 600)).slideY(begin: 0.2, end: 0, delay: Duration(milliseconds: 100 * index), duration: const Duration(milliseconds: 600), curve: Curves.fastOutSlowIn);
  }

  Color _getBmiColor(String category) {
    switch (category) {
      case '偏瘦':
        return AppColors.nearlyBlue;
      case '正常':
        return AppColors.primary;
      case '偏胖':
        return Colors.orange;
      case '肥胖':
        return Colors.red;
      default:
        return AppColors.grey;
    }
  }

  // =========================================================================
  // 快捷操作 - 胶囊形按钮、浅色背景、图标文字水平排列
  // =========================================================================
  Widget _buildQuickActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppColors.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('快捷操作', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _textPrimary)),
          const SizedBox(height: AppColors.spacingLg),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              _buildQuickActionButton(Icons.add_circle, '记录数据', AppColors.primary),
              const SizedBox(width: AppColors.spacingLg),
              _buildQuickActionButton(Icons.history, '历史记录', AppColors.nearlyBlue),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton(IconData icon, String label, Color color) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showComingSoon(label),
        borderRadius: BorderRadius.circular(AppColors.radiusXxl),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppColors.radiusXxl),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: AppColors.spacingSm),
              Text(label, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // 健康功能入口
  // =========================================================================
  Widget _buildHealthFeatures(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppColors.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('健康功能', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _textPrimary)),
              TextButton(onPressed: () {}, child: Text('查看全部', style: TextStyle(color: AppColors.primary))),
            ],
          ),
          const SizedBox(height: AppColors.spacingSm),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 1,
              crossAxisSpacing: AppColors.spacingSm,
              mainAxisSpacing: AppColors.spacingSm,
            ),
            itemCount: _healthFeatures.length,
            itemBuilder: (context, index) => _buildFeatureItem(_healthFeatures[index], index),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(Map<String, dynamic> feature, int index) {
    final color = feature['color'] as Color;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Get.toNamed(feature['route']),
        borderRadius: BorderRadius.circular(AppColors.radiusXl),
        child: Container(
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(AppColors.radiusXl),
            boxShadow: [AppColors.cardShadow(_isDark)],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 圆形图标背景
              Container(
                padding: const EdgeInsets.all(AppColors.spacingSm + 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(feature['icon'] as IconData, color: color, size: 24),
              ),
              const SizedBox(height: AppColors.spacingSm),
              Text(feature['title'] as String,
                  style: TextStyle(fontSize: 12, color: _textPrimary, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: 100 * index), duration: const Duration(milliseconds: 600)).slideY(begin: 0.2, end: 0, delay: Duration(milliseconds: 100 * index), duration: const Duration(milliseconds: 600), curve: Curves.fastOutSlowIn);
  }

  // =========================================================================
  // 健康小贴士
  // =========================================================================
  Widget _buildHealthTips(BuildContext context) {
    final tipColors = [AppColors.nearlyBlue, AppColors.nearlyDarkBlue, AppColors.primary, Colors.orange];
    final tipIcons = [Icons.water_drop, Icons.nightlight, Icons.directions_walk, Icons.access_time];

    return Padding(
      padding: const EdgeInsets.all(AppColors.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppColors.spacingSm),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFB300), Color(0xFFFFCA28)],
                  ),
                  borderRadius: BorderRadius.circular(AppColors.radiusMd),
                ),
                child: const Icon(Icons.lightbulb, color: Colors.white, size: 18),
              ),
              const SizedBox(width: AppColors.spacingSm),
              Text('健康小贴士', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _textPrimary)),
            ],
          ),
          const SizedBox(height: AppColors.spacingLg),
          // 白色卡片 + 轻柔阴影
          Container(
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(AppColors.radiusXl),
              boxShadow: [AppColors.cardShadow(_isDark)],
            ),
            child: Column(
              children: _tips.asMap().entries.map((entry) {
                final index = entry.key;
                final tip = entry.value;
                final color = tipColors[index % tipColors.length];
                final icon = tipIcons[index % tipIcons.length];

                return Column(
                  children: [
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {},
                        borderRadius: BorderRadius.circular(AppColors.radiusXl),
                        child: Padding(
                          padding: const EdgeInsets.all(AppColors.spacingLg),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(AppColors.spacingSm),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(AppColors.radiusMd),
                                ),
                                child: Icon(icon, color: color, size: 16),
                              ),
                              const SizedBox(width: AppColors.spacingSm + 4),
                              Expanded(
                                child: Text(tip, style: TextStyle(fontSize: 14, color: _textSecondary, height: 1.5)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (index < _tips.length - 1)
                      Divider(height: 1, color: _isDark ? Colors.white10 : Colors.grey.withValues(alpha: 0.1), indent: AppColors.spacingLg, endIndent: AppColors.spacingLg),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 辅助方法
  // =========================================================================
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 6) return '凌晨好';
    if (hour < 9) return '早上好';
    if (hour < 12) return '上午好';
    if (hour < 14) return '中午好';
    if (hour < 18) return '下午好';
    if (hour < 22) return '晚上好';
    return '夜深了';
  }

  String _getCurrentDate() {
    final now = DateTime.now();
    const weekDays = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    return '${now.month}月${now.day}日 ${weekDays[now.weekday - 1]}';
  }

  void _showUserMenu(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (bctx) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('个人资料'),
              onTap: () {
                Navigator.pop(bctx);
                Get.to(() => const ProfileDetailPage());
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('设置'),
              onTap: () => Navigator.pop(bctx),
            ),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('帮助与反馈'),
              onTap: () => Navigator.pop(bctx),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('退出登录', style: TextStyle(color: Colors.red)),
              onTap: () => _logout(bctx),
            ),
          ],
        ),
      ),
    );
  }

  void _logout(BuildContext ctx) {
    Navigator.pop(ctx);
    Get.offAllNamed('/login');
  }

  void _showInviteDialog(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bctx) => _InviteBottomSheet(),
    );
  }

  void _showComingSoon(String feature) {
    Get.snackbar('提示', '$feature 功能即将上线', snackPosition: SnackPosition.BOTTOM, backgroundColor: _isDark ? Colors.white : Colors.black87, colorText: _isDark ? Colors.black : Colors.white, margin: const EdgeInsets.all(16));
  }
}

/// ============================================================================
/// 邀请码底部弹窗
/// ============================================================================
class _InviteBottomSheet extends StatefulWidget {
  @override
  State<_InviteBottomSheet> createState() => _InviteBottomSheetState();
}

class _InviteBottomSheetState extends State<_InviteBottomSheet> {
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
      Get.snackbar('复制成功', '邀请码已复制到剪贴板', snackPosition: SnackPosition.BOTTOM, backgroundColor: AppColors.primary.withValues(alpha: 0.9), colorText: Colors.white, margin: const EdgeInsets.all(16), duration: const Duration(seconds: 2));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.orange.shade50, shape: BoxShape.circle),
                child: Icon(Icons.card_giftcard, color: Colors.orange.shade400, size: 28),
              ),
              const SizedBox(width: 12),
              Text('邀请好友', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? AppColors.nearlyWhite : AppColors.darkerText)),
            ],
          ),
          const SizedBox(height: 8),
          Text('每成功邀请1位好友注册，双方各获得健康积分奖励', style: TextStyle(color: isDark ? AppColors.lightTextDark : AppColors.lightText, fontSize: 14)),
          const SizedBox(height: 24),
          if (_isLoading)
            const CircularProgressIndicator()
          else if (_inviteCode != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.orange.shade100, Colors.orange.shade50]),
                borderRadius: BorderRadius.circular(AppColors.radiusLg),
              ),
              child: Column(
                children: [
                  Text('您的邀请码', style: TextStyle(color: Colors.orange.shade700, fontSize: 14)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_inviteCode!, style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.orange.shade800, letterSpacing: 4)),
                      const SizedBox(width: 12),
                      IconButton(onPressed: _copyInviteCode, icon: Icon(Icons.copy, color: Colors.orange.shade700)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('分享给好友，好友注册时输入此码', style: TextStyle(color: Colors.orange.shade600, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.person_add),
              label: const Text('我没有邀请码'),
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isDark ? Colors.white10 : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(AppColors.radiusLg),
                border: Border.all(color: isDark ? Colors.white24 : Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  Icon(Icons.qr_code, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text('您还没有生成邀请码', style: TextStyle(color: isDark ? AppColors.lightTextDark : AppColors.lightText)),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _generateInviteCode,
                    icon: const Icon(Icons.add),
                    label: const Text('生成邀请码'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(AppColors.radiusMd)),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue.shade400, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text('每个邀请码最多可使用3次，被邀请人注册成功后，邀请人将获得奖励。', style: TextStyle(color: Colors.blue.shade700, fontSize: 12))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
