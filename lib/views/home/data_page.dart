import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../controllers/health_controller.dart';
import '../../controllers/weight_controller.dart';
import '../../controllers/ai_status_controller.dart';
import '../../services/health_data_service.dart';
import '../../services/deepseek_service.dart';
import '../../services/doubao_service.dart';
import '../../services/settings_service.dart';

/// ============================================================================
/// 设计系统常量 (HuangJing Design Rules)
/// ============================================================================
class DataPageColors {
  // 主色调
  static const Color primary = Color(0xFF4CAF50);
  static const Color primaryLight = Color(0xFF81C784);
  static const Color primaryGradientStart = Color(0xFF4CAF50);
  static const Color primaryGradientEnd = Color(0xFF81C784);

  // 中性色
  static const Color nearlyWhite = Color(0xFFFFFFFF);
  static const Color backgroundLight = Color(0xFFF5F7FA);
  static const Color backgroundDark = Color(0xFF0D2818);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF1A2E1F);
  static const Color grey = Color(0xFF3A5160);
  static const Color lightGrey = Color(0xFF8A9BA8);

  // 文字色
  static const Color darkerText = Color(0xFF17262A);
  static const Color darkText = Color(0xFF253840);
  static const Color lightText = Color(0xFF4A6572);
  static const Color lightTextDark = Color(0xFFB8C5CC);

  // 图表颜色
  static const Color chartGridLight = Color(0xFFE0E0E0);
  static const Color chartGridDark = Color(0xFF2A3F2E);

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
  static const double radiusXxl = 20;
  static const double radiusRound = 24;

  // 阴影
  static BoxShadow cardShadow(bool isDark) => BoxShadow(
        color: isDark ? Colors.black26 : Colors.grey.withValues(alpha: 0.15),
        offset: const Offset(4, 4),
        blurRadius: 16,
      );

  static BoxShadow get lightShadow => BoxShadow(
        color: Colors.grey.withValues(alpha: 0.2),
        offset: const Offset(0, 2),
        blurRadius: 8,
      );
}

/// 数据统计页面 - 显示每日/每周/每月/每年的健康数据记录及AI分析
class DataPage extends StatefulWidget {
  const DataPage({super.key});

  @override
  State<DataPage> createState() => _DataPageState();
}

class _DataPageState extends State<DataPage> {
  final HealthDataService _healthService = HealthDataService();
  final DeepSeekService _deepSeekService = DeepSeekService.instance;
  final DoubaoService _doubaoService = DoubaoService.instance;
  final SettingsService _settingsService = SettingsService.instance;

  late final AIStatusController _aiStatusController;

  String _selectedPeriod = '日';
  bool _isLoadingAI = false;
  String _dailyAnalysis = '';
  String _weeklyAnalysis = '';
  String _douyinAnalysis = '';
  Map<String, dynamic>? _currentStats;
  List<Map<String, dynamic>> _periodData = [];
  int _selectedNavIndex = 0;

  bool get _isDark => MediaQuery.platformBrightnessOf(context) == Brightness.dark;
  Color get _bgColor => _isDark ? DataPageColors.backgroundDark : DataPageColors.backgroundLight;
  Color get _cardColor => _isDark ? DataPageColors.cardDark : DataPageColors.cardLight;
  Color get _textPrimary => _isDark ? DataPageColors.nearlyWhite : DataPageColors.darkerText;
  Color get _textSecondary => _isDark ? DataPageColors.lightTextDark : DataPageColors.lightText;
  Color get _textMuted => _isDark ? DataPageColors.lightTextDark : DataPageColors.grey;

  @override
  void initState() {
    super.initState();
    _loadData();
    _initAIStatus();
  }

  @override
  void dispose() {
    Get.delete<AIStatusController>();
    super.dispose();
  }

  Future<void> _initAIStatus() async {
    if (!Get.isRegistered<AIStatusController>()) {
      Get.put(AIStatusController());
    }
    _aiStatusController = AIStatusController.to;
    await _aiStatusController.checkAllAIStatus();
  }

  Future<bool> _checkDoubaoBalance() async {
    return await _aiStatusController.checkDoubaoBalance();
  }

  Future<bool> _checkDeepseekBalance() async {
    return await _aiStatusController.checkDeepseekBalance();
  }

  Future<void> _loadData() async {
    await _loadPeriodData();
  }

  Future<void> _startAnalysis() async {
    if (_selectedNavIndex == 1) {
      final hasBalance = await _checkDoubaoBalance();
      if (!hasBalance) {
        setState(() => _isLoadingAI = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('豆包AI余额不足，请充值后重试'), backgroundColor: Colors.orange),
          );
        }
        return;
      }
    } else if (_selectedNavIndex == 2) {
      final hasBalance = await _checkDeepseekBalance();
      if (!hasBalance) {
        setState(() => _isLoadingAI = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('DeepSeek AI余额不足，请充值后重试'), backgroundColor: Colors.orange),
          );
        }
        return;
      }
    }

    setState(() => _isLoadingAI = true);
    await _generateAIAnalysis();
    setState(() => _isLoadingAI = false);
  }

  Future<void> _loadPeriodData() async {
    switch (_selectedPeriod) {
      case '日':
        _currentStats = _getDailyStats();
        _periodData = _getTodayData();
        break;
      case '周':
        _currentStats = await _healthService.getWeeklyStats();
        _periodData = await _getWeeklyData();
        break;
      case '月':
        _currentStats = await _getMonthlyStats();
        _periodData = await _getMonthlyData();
        break;
      case '年':
        _currentStats = await _getYearlyStats();
        _periodData = await _getYearlyData();
        break;
    }
  }

  Map<String, dynamic> _getDailyStats() {
    final controller = HealthController.to;
    final weightController = WeightController.to;
    return {
      'steps': controller.steps,
      'stepsGoal': controller.stepsGoal,
      'stepsProgress': controller.steps / controller.stepsGoal,
      'water': controller.water,
      'waterGoal': controller.waterGoal,
      'waterProgress': controller.water / controller.waterGoal,
      'sleep': controller.sleepHours,
      'sleepGoal': controller.sleepGoal,
      'sleepProgress': controller.sleepHours / controller.sleepGoal,
      'calories': controller.calories,
      'heartRate': controller.heartRate,
      'weight': weightController.currentWeight,
      'bmi': weightController.currentBmi,
    };
  }

  List<Map<String, dynamic>> _getTodayData() {
    final controller = HealthController.to;
    return [{'time': '今天', 'steps': controller.steps, 'water': controller.water, 'sleep': controller.sleepHours}];
  }

  Future<List<Map<String, dynamic>>> _getWeeklyData() async {
    final history = await _healthService.getHistoryData(days: 7);
    return history.map((d) => {'date': '${d.date.month}/${d.date.day}', 'steps': d.steps, 'stepsGoal': d.stepsGoal, 'water': d.water, 'sleep': d.sleepHours, 'calories': d.calories}).toList();
  }

  Future<Map<String, dynamic>> _getMonthlyStats() async {
    final history = await _healthService.getHistoryData(days: 30);
    int totalSteps = 0, totalWater = 0, totalCalories = 0;
    double totalSleep = 0;
    for (var d in history) {
      totalSteps += d.steps;
      totalWater += d.water;
      totalSleep += d.sleepHours;
      totalCalories += d.calories;
    }
    final days = history.isEmpty ? 1 : history.length;
    return {
      'avgSteps': totalSteps ~/ days,
      'avgWater': totalWater ~/ days,
      'avgSleep': totalSleep / days,
      'avgCalories': totalCalories ~/ days,
      'totalSteps': totalSteps,
      'daysAchievedSteps': history.where((d) => d.stepsAchieved).length,
      'daysAchievedWater': history.where((d) => d.waterAchieved).length,
      'daysAchievedSleep': history.where((d) => d.sleepAchieved).length,
    };
  }

  Future<List<Map<String, dynamic>>> _getMonthlyData() async {
    final history = await _healthService.getHistoryData(days: 30);
    return history.map((d) => {'date': '${d.date.month}/${d.date.day}', 'steps': d.steps, 'water': d.water, 'sleep': d.sleepHours}).toList();
  }

  Future<Map<String, dynamic>> _getYearlyStats() async {
    final history = await _healthService.getHistoryData(days: 365);
    int totalSteps = 0, totalWater = 0;
    double totalSleep = 0;
    for (var d in history) {
      totalSteps += d.steps;
      totalWater += d.water;
      totalSleep += d.sleepHours;
    }
    final days = history.isEmpty ? 1 : history.length;
    return {
      'avgSteps': totalSteps ~/ days,
      'avgWater': totalWater ~/ days,
      'avgSleep': totalSleep / days,
      'totalSteps': totalSteps,
      'daysAchievedSteps': history.where((d) => d.stepsAchieved).length,
    };
  }

  Future<List<Map<String, dynamic>>> _getYearlyData() async {
    final history = await _healthService.getHistoryData(days: 365);
    final Map<String, Map<String, dynamic>> monthlyData = {};
    for (var d in history) {
      final monthKey = '${d.date.month}月';
      if (!monthlyData.containsKey(monthKey)) {
        monthlyData[monthKey] = {'steps': 0, 'water': 0, 'sleep': 0.0, 'days': 0};
      }
      monthlyData[monthKey]!['steps'] += d.steps;
      monthlyData[monthKey]!['water'] += d.water;
      monthlyData[monthKey]!['sleep'] += d.sleepHours;
      monthlyData[monthKey]!['days']++;
    }
    return monthlyData.entries.map((e) => {'date': e.key, 'steps': e.value['steps'] ~/ e.value['days'], 'water': e.value['water'] ~/ e.value['days'], 'sleep': e.value['sleep'] / e.value['days']}).toList();
  }

  Future<void> _generateAIAnalysis() async {
    try {
      await _generateDouyinAnalysis();
      final deepseekEnabled = _settingsService.allowDeepSeekAI && _deepSeekService.isConfigured;

      if (_selectedPeriod == '日') {
        final controller = HealthController.to;
        if (deepseekEnabled) {
          _dailyAnalysis = await _deepSeekService.analyzeDailyHealth(
            steps: controller.steps, stepsGoal: controller.stepsGoal,
            water: controller.water, waterGoal: controller.waterGoal,
            sleepHours: controller.sleepHours, sleepGoal: controller.sleepGoal,
            calories: controller.calories, heartRate: controller.heartRate,
            date: DateTime.now().toString().split(' ')[0],
          );
        }
      } else if (_selectedPeriod == '周') {
        final stats = await _healthService.getWeeklyStats();
        final history = await _healthService.getHistoryData(days: 7);
        if (deepseekEnabled) {
          _weeklyAnalysis = await _deepSeekService.analyzeWeeklyHealth(
            dailyData: history.map((d) => {'date': '${d.date.month}/${d.date.day}', 'steps': d.steps, 'water': d.water, 'sleep': d.sleepHours}).toList(),
            weeklyStats: stats,
          );
        }
        await _generateDouyinWeeklyAnalysis(history, stats);
      }
    } catch (e) {}
  }

  Future<void> _generateDouyinAnalysis() async {
    final controller = HealthController.to;
    try {
      _douyinAnalysis = await _doubaoService.analyzeDailyHealth(
        steps: controller.steps, stepsGoal: controller.stepsGoal,
        water: controller.water, waterGoal: controller.waterGoal,
        sleepHours: controller.sleepHours, sleepGoal: controller.sleepGoal,
        calories: controller.calories, heartRate: controller.heartRate,
        date: DateTime.now().toString().split(' ')[0],
      );
    } catch (e) {
      _generateLocalDouyinAnalysis();
    }
  }

  void _generateLocalDouyinAnalysis() {
    final controller = HealthController.to;
    final weightController = WeightController.to;
    final stepsPercent = (controller.steps / controller.stepsGoal * 100).clamp(0, 100).toInt();
    final waterPercent = (controller.water / controller.waterGoal * 100).clamp(0, 100).toInt();
    final sleepPercent = (controller.sleepHours / controller.sleepGoal * 100).clamp(0, 100).toInt();

    StringBuffer sb = StringBuffer();
    sb.writeln('🌸 今日健康小贴士 🌸\n');
    if (stepsPercent >= 100) {
      sb.writeln('💪 步数太棒啦！今天的运动量完美达标，继续保持哦～');
    } else if (stepsPercent >= 70) {
      sb.writeln('🚶 还差一点点就能达标啦，再走几步就能完成目标啦！');
    } else if (stepsPercent >= 50) {
      sb.writeln('🌿 今天也要加油呀！起来动一动，身体会更舒服的～');
    } else {
      sb.writeln('☀️ 今天的步数有点少呢，抽空站起来活动一下吧～');
    }

    if (waterPercent >= 100) {
      sb.writeln('💧 饮水任务完成！皮肤水当当的，感觉棒棒哒～');
    } else if (waterPercent >= 50) {
      sb.writeln('🥤 喝了一半的水啦，再补几杯会更健康哦～');
    } else {
      sb.writeln('🫗 记得多喝水呀，水是生命之源呢～');
    }

    if (sleepPercent >= 100) {
      sb.writeln('😴 睡眠满分！第二天一定精神满满～');
    } else if (sleepPercent >= 70) {
      sb.writeln('🌙 睡得还不错，明天继续保持好作息哦～');
    } else {
      sb.writeln('💤 早点休息吧，美容觉对皮肤可好了～');
    }

    if (weightController.currentWeight > 0 && weightController.currentBmi != null) {
      final bmi = weightController.currentBmi!;
      if (bmi < 18.5) {
        sb.writeln('⚖️ 偏瘦体质要注意营养均衡哦～');
      } else if (bmi > 24) {
        sb.writeln('🏃 适当运动和控制饮食会更健康呢～');
      } else {
        sb.writeln('✨ 身材保持得不错，继续加油！');
      }
    }

    _douyinAnalysis = sb.toString();
  }

  Future<void> _generateDouyinWeeklyAnalysis(List history, Map<String, dynamic> stats) async {
    try {
      _douyinAnalysis = await _doubaoService.analyzeWeeklyHealth(
        dailyData: history.map((d) => {'date': '${d.date.month}/${d.date.day}', 'steps': d.steps, 'water': d.water, 'sleep': d.sleepHours}).toList(),
        weeklyStats: stats,
      );
    } catch (e) {
      _generateLocalDouyinWeeklyAnalysis(stats);
    }
  }

  void _generateLocalDouyinWeeklyAnalysis(Map<String, dynamic> stats) {
    final achievedDays = stats['daysAchievedSteps'] ?? 0;
    final avgSteps = stats['avgSteps'] ?? 0;

    StringBuffer sb = StringBuffer();
    sb.writeln('🌈 本周健康回顾 🌈\n');
    if (achievedDays >= 5) {
      sb.writeln('🎉 太厉害啦！这周有$achievedDays天都达标了呢！');
    } else if (achievedDays >= 3) {
      sb.writeln('👍 还不错哦，这周$achievedDays天达标啦～');
    } else {
      sb.writeln('💪 下周要加油呀，这周还有进步空间的～');
    }

    if (avgSteps >= 8000) {
      sb.writeln('🏃 日均$avgSteps步，运动量很棒！');
    } else if (avgSteps >= 5000) {
      sb.writeln('🚶 日均$avgSteps步，保持得不错～');
    } else {
      sb.writeln('🌿 日均只有$avgSteps步，记得多走动哦～');
    }

    sb.writeln('\n💝 坚持就是胜利，下周一定会更好的！');
    _douyinAnalysis = sb.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildTimeFilterBar(),
          _buildAINavBar(),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _selectedNavIndex == 0
                  ? _buildDataContent()
                  : _selectedNavIndex == 1
                      ? _buildDouyinContent()
                      : _buildDeepseekContent(),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 顶部时间筛选栏 - 白色卡片 + 胶囊按钮
  // =========================================================================
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text('数据统计', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _textPrimary)),
      backgroundColor: _cardColor,
      foregroundColor: _textPrimary,
      elevation: 0,
      centerTitle: true,
      actions: [
        PopupMenuButton<String>(
          initialValue: _selectedPeriod,
          onSelected: (value) {
            setState(() => _selectedPeriod = value);
            _loadData();
          },
          child: Container(
            margin: const EdgeInsets.only(right: DataPageColors.spacingMd),
            padding: const EdgeInsets.symmetric(horizontal: DataPageColors.spacingMd, vertical: DataPageColors.spacingSm),
            decoration: BoxDecoration(
              color: DataPageColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(DataPageColors.radiusXxl),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_selectedPeriod, style: TextStyle(color: DataPageColors.primary, fontWeight: FontWeight.w600)),
                const SizedBox(width: 4),
                Icon(Icons.arrow_drop_down, color: DataPageColors.primary, size: 20),
              ],
            ),
          ),
          itemBuilder: (context) => [
            const PopupMenuItem(value: '日', child: Text('今日')),
            const PopupMenuItem(value: '周', child: Text('本周')),
            const PopupMenuItem(value: '月', child: Text('本月')),
            const PopupMenuItem(value: '年', child: Text('本年')),
          ],
        ),
      ],
    );
  }

  Widget _buildTimeFilterBar() {
    return Container(
      margin: const EdgeInsets.all(DataPageColors.spacingMd),
      padding: const EdgeInsets.all(DataPageColors.spacingXs),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(DataPageColors.radiusXl),
        boxShadow: [DataPageColors.cardShadow(_isDark)],
      ),
      child: Row(
        children: ['日', '周', '月', '年'].map((period) => Expanded(child: _buildPeriodChip(period))).toList(),
      ),
    );
  }

  Widget _buildPeriodChip(String period) {
    final isSelected = _selectedPeriod == period;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          if (!isSelected) {
            setState(() => _selectedPeriod = period);
            _loadData();
          }
        },
        borderRadius: BorderRadius.circular(DataPageColors.radiusXxl),
        splashColor: DataPageColors.primary.withValues(alpha: 0.2),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: DataPageColors.spacingSm + 2),
          decoration: BoxDecoration(
            color: isSelected ? DataPageColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(DataPageColors.radiusXxl),
          ),
          child: Text(
            period,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Colors.white : _textSecondary,
            ),
          ),
        ),
      ),
    ).animate(target: isSelected ? 1 : 0).scale(begin: const Offset(1, 1), end: const Offset(1.02, 1.02), duration: const Duration(milliseconds: 150));
  }

  // =========================================================================
  // AI 切换导航栏
  // =========================================================================
  Widget _buildAINavBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: DataPageColors.spacingMd),
      padding: const EdgeInsets.all(DataPageColors.spacingXs),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(DataPageColors.radiusXl),
        boxShadow: [DataPageColors.cardShadow(_isDark)],
      ),
      child: Row(
        children: [
          _buildNavChip(0, Icons.bar_chart, '数据'),
          _buildNavChip(1, Icons.chat_bubble, '豆包AI'),
          _buildNavChip(2, Icons.psychology, 'DeepSeek'),
        ],
      ),
    );
  }

  Widget _buildNavChip(int index, IconData icon, String label) {
    final isSelected = _selectedNavIndex == index;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _selectedNavIndex = index),
          borderRadius: BorderRadius.circular(DataPageColors.radiusXxl),
          splashColor: DataPageColors.primary.withValues(alpha: 0.2),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: DataPageColors.spacingSm + 2),
            decoration: BoxDecoration(
              color: isSelected ? DataPageColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(DataPageColors.radiusXxl),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 16, color: isSelected ? Colors.white : _textMuted),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? Colors.white : _textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // 数据内容区域
  // =========================================================================
  Widget _buildDataContent() {
    return Obx(() {
      final controller = HealthController.to;
      final weightController = WeightController.to;

      return RefreshIndicator(
        onRefresh: () async {
          await controller.refreshData();
          await _loadData();
        },
        color: DataPageColors.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: DataPageColors.spacingMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: DataPageColors.spacingMd),
              _buildDataOverviewCard(controller, weightController).animate().fadeIn(duration: const Duration(milliseconds: 400)).slideY(begin: 0.2, end: 0, curve: Curves.fastOutSlowIn),
              const SizedBox(height: DataPageColors.spacingMd),
              _buildAchievementCard().animate().fadeIn(delay: const Duration(milliseconds: 80), duration: const Duration(milliseconds: 400)).slideY(begin: 0.2, end: 0, curve: Curves.fastOutSlowIn),
              const SizedBox(height: DataPageColors.spacingMd),
              _buildTrendChart().animate().fadeIn(delay: const Duration(milliseconds: 160), duration: const Duration(milliseconds: 400)).slideY(begin: 0.2, end: 0, curve: Curves.fastOutSlowIn),
              const SizedBox(height: DataPageColors.spacingXxl + DataPageColors.spacingXl),
            ],
          ),
        ),
      );
    });
  }

  // =========================================================================
  // 数据概览卡片 - 大号数字 + 彩色圆形图标背景
  // =========================================================================
  Widget _buildDataOverviewCard(HealthController controller, WeightController weightController) {
    return Container(
      padding: const EdgeInsets.all(DataPageColors.spacingLg),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(DataPageColors.radiusXl),
        boxShadow: [DataPageColors.cardShadow(_isDark)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(DataPageColors.spacingSm),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [DataPageColors.primary, DataPageColors.primaryLight]),
                  borderRadius: BorderRadius.circular(DataPageColors.radiusMd),
                ),
                child: const Icon(Icons.insights, color: Colors.white, size: 18),
              ),
              const SizedBox(width: DataPageColors.spacingSm),
              Text(
                _selectedPeriod == '日' ? '今日数据' : '$_selectedPeriod数据概览',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _textPrimary),
              ),
            ],
          ),
          const SizedBox(height: DataPageColors.spacingLg),
          // 第一行：步数 + 饮水
          Row(
            children: [
              Expanded(child: _buildStatCard('步数', '${controller.steps}', '步', Icons.directions_walk, Colors.blue)),
              const SizedBox(width: DataPageColors.spacingMd),
              Expanded(child: _buildStatCard('饮水量', '${controller.water}', '杯', Icons.water_drop, Colors.cyan)),
            ],
          ),
          const SizedBox(height: DataPageColors.spacingMd),
          // 第二行：睡眠 + 心率
          Row(
            children: [
              Expanded(child: _buildStatCard('睡眠', controller.sleepHours.toStringAsFixed(1), '小时', Icons.bedtime, Colors.indigo)),
              const SizedBox(width: DataPageColors.spacingMd),
              Expanded(child: _buildStatCard('心率', '${controller.heartRate}', 'bpm', Icons.favorite, Colors.red)),
            ],
          ),
          const SizedBox(height: DataPageColors.spacingMd),
          // 第三行：体重 + BMI
          Row(
            children: [
              Expanded(child: _buildStatCard('体重', weightController.currentWeight > 0 ? weightController.currentWeight.toStringAsFixed(1) : '--', 'kg', Icons.monitor_weight, Colors.purple)),
              const SizedBox(width: DataPageColors.spacingMd),
              Expanded(child: _buildStatCard('BMI', weightController.currentBmi?.toStringAsFixed(1) ?? '--', '', Icons.assessment, _getBmiColor(weightController.bmiCategory))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, String unit, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(DataPageColors.spacingMd),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(DataPageColors.radiusXl),
        border: Border.all(color: _isDark ? Colors.white10 : Colors.grey.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 彩色圆形图标背景 (40px)
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(height: DataPageColors.spacingMd),
          Text(label, style: TextStyle(fontSize: 12, color: _textMuted, fontWeight: FontWeight.w500)),
          const SizedBox(height: DataPageColors.spacingXs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
              if (unit.isNotEmpty) ...[
                const SizedBox(width: 4),
                Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(unit, style: TextStyle(fontSize: 12, color: _textSecondary))),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 达标情况卡片
  // =========================================================================
  Widget _buildAchievementCard() {
    return Container(
      padding: const EdgeInsets.all(DataPageColors.spacingLg),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(DataPageColors.radiusXl),
        boxShadow: [DataPageColors.cardShadow(_isDark)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(DataPageColors.spacingSm),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFFFFB300), Color(0xFFFFCA28)]),
                  borderRadius: BorderRadius.circular(DataPageColors.radiusMd),
                ),
                child: const Icon(Icons.emoji_events, color: Colors.white, size: 18),
              ),
              const SizedBox(width: DataPageColors.spacingSm),
              Text('达标情况', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _textPrimary)),
            ],
          ),
          const SizedBox(height: DataPageColors.spacingLg),
          if (_selectedPeriod == '日')
            _buildDailyAchievement()
          else
            _buildPeriodAchievement(),
        ],
      ),
    );
  }

  Widget _buildDailyAchievement() {
    return Obx(() {
      final controller = HealthController.to;
      final weightController = WeightController.to;
      final stepsProgress = (controller.steps / controller.stepsGoal).clamp(0.0, 1.0);
      final waterProgress = (controller.water / controller.waterGoal).clamp(0.0, 1.0);
      final sleepProgress = (controller.sleepHours / controller.sleepGoal).clamp(0.0, 1.0);

      return Column(
        children: [
          _buildProgressRow('步数', stepsProgress, controller.steps.toString(), controller.stepsGoal.toString(), Colors.blue),
          const SizedBox(height: DataPageColors.spacingMd),
          _buildProgressRow('饮水', waterProgress, controller.water.toString(), controller.waterGoal.toString(), Colors.cyan),
          const SizedBox(height: DataPageColors.spacingMd),
          _buildProgressRow('睡眠', sleepProgress, controller.sleepHours.toStringAsFixed(1), controller.sleepGoal.toStringAsFixed(0), Colors.indigo),
          if (weightController.currentWeight > 0) ...[
            const SizedBox(height: DataPageColors.spacingMd),
            _buildWeightRow(weightController),
          ],
        ],
      );
    });
  }

  Widget _buildProgressRow(String label, double progress, String current, String goal, Color color) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontSize: 14, color: _textSecondary)),
            Text('$current / $goal', style: TextStyle(fontSize: 13, color: _textMuted)),
          ],
        ),
        const SizedBox(height: DataPageColors.spacingSm),
        ClipRRect(
          borderRadius: BorderRadius.circular(DataPageColors.radiusSm),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: _isDark ? Colors.white12 : Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(progress >= 1.0 ? DataPageColors.primary : color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildWeightRow(WeightController controller) {
    final bmi = controller.currentBmi ?? 0;
    String status;
    Color color;
    if (bmi < 18.5) {
      status = '偏瘦';
      color = Colors.blue;
    } else if (bmi < 24) {
      status = '正常';
      color = DataPageColors.primary;
    } else if (bmi < 28) {
      status = '偏胖';
      color = Colors.orange;
    } else {
      status = '肥胖';
      color = Colors.red;
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('BMI指数', style: TextStyle(fontSize: 14, color: _textSecondary)),
        Text('$bmi ($status)', style: TextStyle(fontSize: 13, color: color, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildPeriodAchievement() {
    if (_currentStats == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final stats = _currentStats!;
    int daysAchieved = stats['daysAchievedSteps'] ?? 0;
    int totalDays = _selectedPeriod == '周' ? 7 : (_selectedPeriod == '月' ? 30 : 365);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildAchievementCircle(daysAchieved, totalDays, Colors.blue, '步数'),
        _buildAchievementCircle(stats['daysAchievedWater'] ?? 0, totalDays, Colors.cyan, '饮水'),
        _buildAchievementCircle(stats['daysAchievedSleep'] ?? 0, totalDays, Colors.indigo, '睡眠'),
      ],
    );
  }

  Widget _buildAchievementCircle(int achieved, int total, Color color, String label) {
    final progress = total > 0 ? achieved / total : 0.0;
    return Column(
      children: [
        SizedBox(
          width: 70,
          height: 70,
          child: Stack(
            children: [
              CircularProgressIndicator(
                value: progress,
                backgroundColor: color.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation<Color>(color),
                strokeWidth: 8,
              ),
              Center(
                child: Text('${(progress * 100).toInt()}%', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
              ),
            ],
          ),
        ),
        const SizedBox(height: DataPageColors.spacingSm),
        Text(label, style: TextStyle(fontSize: 12, color: _textSecondary)),
        Text('$achieved/$total天', style: TextStyle(fontSize: 11, color: _textMuted)),
      ],
    );
  }

  // =========================================================================
  // 趋势图表 - 柱状图
  // =========================================================================
  Widget _buildTrendChart() {
    return Container(
      padding: const EdgeInsets.all(DataPageColors.spacingLg),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(DataPageColors.radiusXl),
        boxShadow: [DataPageColors.cardShadow(_isDark)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(DataPageColors.spacingSm),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [DataPageColors.primary, DataPageColors.primaryLight]),
                  borderRadius: BorderRadius.circular(DataPageColors.radiusMd),
                ),
                child: const Icon(Icons.show_chart, color: Colors.white, size: 18),
              ),
              const SizedBox(width: DataPageColors.spacingSm),
              Text('步数趋势', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _textPrimary)),
            ],
          ),
          const SizedBox(height: DataPageColors.spacingLg),
          SizedBox(
            height: 180,
            child: _buildBarChart(),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart() {
    if (_periodData.isEmpty) {
      return Center(child: Text('暂无数据', style: TextStyle(color: _textMuted)));
    }

    final maxSteps = _periodData.map((d) => d['steps'] as int).reduce((a, b) => a > b ? a : b);
    final chartMax = maxSteps > 0 ? maxSteps : 10000;

    return LayoutBuilder(
      builder: (context, constraints) {
        final barWidth = (constraints.maxWidth - 40) / _periodData.length - 4;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: _periodData.map((data) {
            final steps = data['steps'] as int;
            final height = (steps / chartMax * 120).clamp(4.0, 120.0);

            return Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('${(steps / 1000).toStringAsFixed(1)}k', style: TextStyle(fontSize: 10, color: _textMuted)),
                const SizedBox(height: 4),
                Container(
                  width: barWidth.clamp(12.0, 30.0),
                  height: height,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [DataPageColors.primaryGradientStart, DataPageColors.primaryGradientEnd],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(DataPageColors.radiusSm)),
                  ),
                ),
                const SizedBox(height: 6),
                Text(data['date'] ?? '', style: TextStyle(fontSize: 10, color: _textMuted)),
              ],
            );
          }).toList(),
        );
      },
    );
  }

  // =========================================================================
  // 豆包AI 内容
  // =========================================================================
  Widget _buildDouyinContent() {
    return Obx(() {
      final allowDoubao = _settingsService.allowDoubaoAI;
      final doubaoAvailable = _aiStatusController.doubaoAvailable.value;
      final doubaoBalanceInsufficient = _aiStatusController.doubaoBalanceInsufficient.value;

      if (!allowDoubao) {
        return _buildDisabledState('豆包AI 分析已关闭', '请在「我的」-「隐私设置」中\n打开豆包AI分析', Icons.lock_outline, Colors.grey);
      }

      if (doubaoBalanceInsufficient) {
        return _buildBalanceInsufficientState('豆包AI 余额不足', 'API调用额度已用完\n无法使用AI健康分析', () async {
          final hasBalance = await _aiStatusController.checkDoubaoBalance();
          if (!hasBalance && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('豆包AI余额仍然不足，请充值'), backgroundColor: Colors.orange),
            );
          }
        });
      }

      if (!doubaoAvailable) {
        return _buildDisabledState('豆包AI 未配置', '请在设置中添加豆包API密钥\n即可使用智能健康分析', Icons.settings, Colors.pink);
      }

      if (_douyinAnalysis.isEmpty && !_isLoadingAI) {
        return _buildStartAnalysisButton(Icons.play_arrow, Colors.pink, '开始分析', _startAnalysis);
      }

      return SingleChildScrollView(
        padding: const EdgeInsets.all(DataPageColors.spacingMd),
        child: Container(
          padding: const EdgeInsets.all(DataPageColors.spacingLg),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.pink.shade50, Colors.orange.shade50],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(DataPageColors.radiusXl),
            boxShadow: [DataPageColors.cardShadow(_isDark)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(DataPageColors.spacingMd),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFFFF6B9D), Color(0xFFFF8E53)]),
                      borderRadius: BorderRadius.circular(DataPageColors.radiusXl),
                    ),
                    child: const Icon(Icons.chat_bubble, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: DataPageColors.spacingMd),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('豆包AI', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFE91E63))),
                      Text('每日健康提醒 · 轻松友好', style: TextStyle(fontSize: 12, color: Colors.pink.shade400)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: DataPageColors.spacingLg),
              Divider(color: Colors.pink.shade200),
              const SizedBox(height: DataPageColors.spacingMd),
              Text(_douyinAnalysis, style: TextStyle(fontSize: 15, height: 1.8, color: _textSecondary)),
              if (_isLoadingAI) ...[
                const SizedBox(height: DataPageColors.spacingMd),
                const Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ],
            ],
          ),
        ),
      );
    });
  }

  // =========================================================================
  // DeepSeek 内容
  // =========================================================================
  Widget _buildDeepseekContent() {
    return Obx(() {
      final allowDeepSeek = _settingsService.allowDeepSeekAI;
      final deepseekAvailable = _aiStatusController.deepseekAvailable.value;
      final deepseekBalanceInsufficient = _aiStatusController.deepseekBalanceInsufficient.value;

      if (!allowDeepSeek) {
        return _buildDisabledState('DeepSeek AI 分析已关闭', '请在「我的」-「隐私设置」中\n打开DeepSeek AI分析', Icons.lock_outline, Colors.grey);
      }

      if (deepseekBalanceInsufficient) {
        return _buildBalanceInsufficientState('DeepSeek AI 余额不足', 'API调用额度已用完\n无法使用AI健康分析', () async {
          final hasBalance = await _aiStatusController.checkDeepseekBalance();
          if (!hasBalance && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('DeepSeek AI余额仍然不足，请充值'), backgroundColor: Colors.orange),
            );
          }
        });
      }

      if (!deepseekAvailable) {
        return _buildDisabledState('DeepSeek AI 未配置', '请在设置中添加DeepSeek API密钥\n即可使用智能健康分析', Icons.settings, Colors.blue);
      }

      final analysis = _selectedPeriod == '日' ? _dailyAnalysis : _weeklyAnalysis;

      if (analysis.isEmpty && !_isLoadingAI) {
        return _buildStartAnalysisButton(Icons.play_arrow, Colors.blue, '开始分析', _startAnalysis);
      }

      return SingleChildScrollView(
        padding: const EdgeInsets.all(DataPageColors.spacingMd),
        child: Container(
          padding: const EdgeInsets.all(DataPageColors.spacingLg),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade50, Colors.cyan.shade50],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(DataPageColors.radiusXl),
            boxShadow: [DataPageColors.cardShadow(_isDark)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(DataPageColors.spacingMd),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF2196F3), Color(0xFF00BCD4)]),
                      borderRadius: BorderRadius.circular(DataPageColors.radiusXl),
                    ),
                    child: const Icon(Icons.psychology, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: DataPageColors.spacingMd),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('DeepSeek 专业分析', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue.shade700)),
                      Text(_selectedPeriod == '日' ? '每日健康报告 · 专业数据化' : '每周健康报告 · 专业数据化', style: TextStyle(fontSize: 12, color: Colors.blue.shade400)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: DataPageColors.spacingLg),
              Divider(color: Colors.blue.shade200),
              const SizedBox(height: DataPageColors.spacingMd),
              if (_isLoadingAI)
                const Center(child: Column(children: [CircularProgressIndicator(strokeWidth: 2), SizedBox(height: 16), Text('正在分析健康数据...', style: TextStyle(color: Colors.grey))]))
              else if (analysis.isNotEmpty)
                Text(analysis, style: TextStyle(fontSize: 14, height: 1.8, color: Colors.blue.shade800))
              else
                Center(child: Column(children: [Icon(Icons.analytics_outlined, size: 48, color: Colors.blue.shade200), const SizedBox(height: 16), Text('暂无分析报告', style: TextStyle(color: _textMuted)), const SizedBox(height: 8), TextButton.icon(onPressed: _startAnalysis, icon: const Icon(Icons.refresh), label: const Text('开始分析'))])),
            ],
          ),
        ),
      );
    });
  }

  // =========================================================================
  // 通用状态组件
  // =========================================================================
  Widget _buildDisabledState(String title, String message, IconData icon, Color color) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(DataPageColors.spacingLg),
        padding: const EdgeInsets.all(DataPageColors.spacingLg),
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(DataPageColors.radiusXl),
          boxShadow: [DataPageColors.cardShadow(_isDark)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: color.withValues(alpha: 0.5)),
            const SizedBox(height: DataPageColors.spacingMd),
            Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _textPrimary)),
            const SizedBox(height: DataPageColors.spacingSm),
            Text(message, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: _textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceInsufficientState(String title, String message, VoidCallback onRetry) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(DataPageColors.spacingLg),
        padding: const EdgeInsets.all(DataPageColors.spacingLg),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(DataPageColors.radiusXl),
          boxShadow: [DataPageColors.cardShadow(_isDark)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.account_balance_wallet_outlined, size: 48, color: Colors.orange.shade400),
            const SizedBox(height: DataPageColors.spacingMd),
            Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _textPrimary)),
            const SizedBox(height: DataPageColors.spacingSm),
            Text(message, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: _textSecondary)),
            const SizedBox(height: DataPageColors.spacingMd),
            Material(
              color: Colors.orange,
              borderRadius: BorderRadius.circular(DataPageColors.radiusXxl),
              child: InkWell(
                onTap: onRetry,
                borderRadius: BorderRadius.circular(DataPageColors.radiusXxl),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: DataPageColors.spacingLg, vertical: DataPageColors.spacingSm + 2),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.refresh, color: Colors.white, size: 18),
                      SizedBox(width: DataPageColors.spacingSm),
                      Text('重新检测', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStartAnalysisButton(IconData icon, Color color, String label, VoidCallback onPressed) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: color.withValues(alpha: 0.3)),
          const SizedBox(height: DataPageColors.spacingMd),
          Text('点击按钮开始AI健康分析', style: TextStyle(color: _textMuted)),
          const SizedBox(height: DataPageColors.spacingMd),
          Material(
            color: color,
            borderRadius: BorderRadius.circular(DataPageColors.radiusXxl),
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(DataPageColors.radiusXxl),
              splashColor: Colors.white.withValues(alpha: 0.2),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: DataPageColors.spacingLg, vertical: DataPageColors.spacingMd),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.play_arrow, color: Colors.white),
                    const SizedBox(width: DataPageColors.spacingSm),
                    Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getBmiColor(String category) {
    switch (category) {
      case '偏瘦':
        return Colors.blue;
      case '正常':
        return DataPageColors.primary;
      case '偏胖':
        return Colors.orange;
      case '肥胖':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
