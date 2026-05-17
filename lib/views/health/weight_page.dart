import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../controllers/weight_controller.dart';
import 'package:huangjing_health_v2/widgets/loading_indicator.dart';

/// 体重记录页 - 使用 huangjing-rules 设计规范
class WeightPage extends StatelessWidget {
  const WeightPage({super.key});

  // huangjing-rules 颜色系统
  Color get _primaryColor => const Color(0xFF4CAF50);
  Color get _weightColor => const Color(0xFF9C27B0);
  Color get _cardColor => const Color(0xFFFFFFFF);
  Color get _darkCardColor => const Color(0xFF1A2E1F);
  Color get _bgColor => const Color(0xFFF5F7FA);
  Color get _darkBgColor => const Color(0xFF0D2818);

  static const List<String> _tips = [
    '建议每天固定时间称重，如早晨空腹时',
    '保持健康的体重可以降低心血管疾病风险',
    'BMI指数18.5-24为正常范围',
    '体重波动1-2公斤属于正常范围，不必过于担心',
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GetX<WeightController>(
      builder: (controller) {
        if (controller.isLoading) {
          return Scaffold(
            backgroundColor: isDark ? _darkBgColor : _bgColor,
            appBar: AppBar(
              title: const Text('体重记录'),
              backgroundColor: isDark ? _darkBgColor : _weightColor,
              foregroundColor: Colors.white,
            ),
            body: Center(
              child: LoadingIndicator(),
            ),
          );
        }

        final currentWeight = controller.currentWeight;
        final bmi = controller.currentBmi;
        final bmiCategory = controller.bmiCategory;
        final height = controller.currentHeight;
        final goal = controller.weightGoal;
        final history = controller.historyRecords;

        return Scaffold(
          backgroundColor: isDark ? _darkBgColor : _bgColor,
          appBar: AppBar(
            title: const Text('体重记录'),
            backgroundColor: isDark ? _darkBgColor : _weightColor,
            foregroundColor: Colors.white,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.history),
                onPressed: () => _showHistorySheet(context, controller, isDark),
                tooltip: '历史记录',
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: controller.refreshData,
            color: _weightColor,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  _buildWeightHeader(currentWeight, bmi, bmiCategory, height, goal, isDark),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildQuickRecordSection(context, currentWeight, controller, isDark),
                        const SizedBox(height: 16),
                        _buildGoalSection(context, currentWeight, goal, controller, isDark),
                        const SizedBox(height: 16),
                        _buildWeightTrendSection(controller, isDark),
                        const SizedBox(height: 16),
                        _buildHistoryList(history, isDark),
                        const SizedBox(height: 16),
                        _buildTipsSection(isDark),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: _buildBottomButton(context, currentWeight, controller, isDark),
        );
      },
    );
  }

  Widget _buildWeightHeader(
    double currentWeight,
    double? bmi,
    String bmiCategory,
    double? height,
    dynamic goal,
    bool isDark,
  ) {
    final progress = goal != null ? goal.progress : 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF2D1F47), _darkBgColor]
              : [_weightColor, _weightColor.withValues(alpha: 0.7)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          // 进度环 - 直径 120px
          SizedBox(
            width: 120,
            height: 120,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: CircularProgressIndicator(
                    value: goal != null ? progress.clamp(0.0, 1.0) : (currentWeight > 0 ? 0.5 : 0),
                    strokeWidth: 8,
                    backgroundColor: isDark ? Colors.white12 : Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.monitor_weight, color: Colors.white, size: 24),
                    const SizedBox(height: 4),
                    Text(
                      currentWeight > 0 ? currentWeight.toStringAsFixed(1) : '--',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'kg',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ).animate().scale(delay: 100.ms, duration: 500.ms, curve: Curves.easeOut),
          if (bmi != null && height != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'BMI: ',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14),
                  ),
                  Text(
                    bmi.toStringAsFixed(1),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _getBmiColor(bmiCategory),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      bmiCategory,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (goal != null) ...[
            const SizedBox(height: 12),
            Text(
              goal.isAchieved
                  ? '已达成目标！'
                  : '距离目标还需 ${goal.remainingWeight.toStringAsFixed(1)} kg',
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(
              '目标: ${goal.targetWeight.toStringAsFixed(1)} kg',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14),
            ),
          ] else ...[
            const SizedBox(height: 12),
            Text(
              '点击下方设置体重目标',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Color _getBmiColor(String category) {
    switch (category) {
      case '偏瘦':
        return Colors.blue;
      case '正常':
        return Colors.green;
      case '偏胖':
        return Colors.orange;
      case '肥胖':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildQuickRecordSection(
    BuildContext context,
    double currentWeight,
    WeightController controller,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? _darkCardColor : _cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            '记录体重',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildQuickButton('-1.0', () => controller.updateWeight((currentWeight - 1.0).clamp(20, 300)), isDark),
              _buildQuickButton('-0.5', () => controller.updateWeight((currentWeight - 0.5).clamp(20, 300)), isDark),
              _buildQuickButton('+0.5', () => controller.updateWeight((currentWeight + 0.5).clamp(20, 300)), isDark),
              _buildQuickButton('+1.0', () => controller.updateWeight((currentWeight + 1.0).clamp(20, 300)), isDark),
            ],
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () => _showCustomWeightDialog(context, controller, currentWeight, isDark),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(color: _weightColor),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.edit, color: _weightColor, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    '精确输入',
                    style: TextStyle(color: _weightColor, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate(delay: 120.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildQuickButton(String label, VoidCallback onPressed, bool isDark) {
    final isPlus = label.startsWith('+');
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isPlus ? _weightColor : (isDark ? Colors.grey[800] : Colors.grey[200]),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isPlus ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildGoalSection(
    BuildContext context,
    double currentWeight,
    dynamic goal,
    WeightController controller,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? _darkCardColor : _cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _weightColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.flag, color: _weightColor, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                '体重目标',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const Spacer(),
              if (goal != null)
                InkWell(
                  onTap: () => _showSetGoalDialog(context, controller, currentWeight, isDark),
                  child: Text(
                    '修改',
                    style: TextStyle(color: _weightColor, fontWeight: FontWeight.w500),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (goal != null) ...[
            Row(
              children: [
                Expanded(
                  child: _buildGoalInfo('当前体重', '${currentWeight.toStringAsFixed(1)} kg', _weightColor, isDark),
                ),
                Expanded(
                  child: _buildGoalInfo('目标体重', '${goal.targetWeight.toStringAsFixed(1)} kg', Colors.green, isDark),
                ),
                Expanded(
                  child: _buildGoalInfo('完成进度', '${(goal.progress * 100).toStringAsFixed(0)}%', Colors.blue, isDark),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: goal.progress,
                backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  goal.isAchieved ? Colors.green : _weightColor,
                ),
                minHeight: 8,
              ),
            ),
          ] else ...[
            Center(
              child: InkWell(
                onTap: () => _showSetGoalDialog(context, controller, currentWeight, isDark),
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: _weightColor,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add, color: Colors.white),
                      SizedBox(width: 8),
                      Text(
                        '设置体重目标',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    ).animate(delay: 180.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildGoalInfo(String label, String value, Color color, bool isDark) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.white60 : Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildWeightTrendSection(WeightController controller, bool isDark) {
    final trend = controller.getWeightTrend();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? _darkCardColor : _cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.trending_up, color: Colors.blue, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                '体重趋势（近7天）',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (trend.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  '暂无数据，开始记录体重查看趋势',
                  style: TextStyle(color: isDark ? Colors.white60 : Colors.grey[600]),
                ),
              ),
            )
          else
            SizedBox(
              height: 150,
              child: _buildTrendChart(trend, isDark),
            ),
        ],
      ),
    ).animate(delay: 240.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildTrendChart(List<Map<String, dynamic>> trend, bool isDark) {
    if (trend.isEmpty) return const SizedBox();

    final weights = trend.map((e) => e['weight'] as double).toList();
    final minWeight = weights.reduce((a, b) => a < b ? a : b);
    final maxWeight = weights.reduce((a, b) => a > b ? a : b);
    final range = maxWeight - minWeight;
    const chartHeight = 100.0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: trend.asMap().entries.map((entry) {
        final index = entry.key;
        final data = entry.value;
        final weight = data['weight'] as double;
        final date = data['date'] as DateTime;
        final barHeight = range > 0
            ? ((weight - minWeight) / range * chartHeight).clamp(20.0, chartHeight)
            : chartHeight / 2;

        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              weight.toStringAsFixed(1),
              style: TextStyle(fontSize: 10, color: isDark ? Colors.white60 : Colors.grey),
            ),
            const SizedBox(height: 4),
            Container(
              width: 30,
              height: barHeight,
              decoration: BoxDecoration(
                color: index == trend.length - 1 ? _weightColor : _weightColor.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${date.month}/${date.day}',
              style: TextStyle(fontSize: 10, color: isDark ? Colors.white60 : Colors.grey),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildHistoryList(List history, bool isDark) {
    if (history.isEmpty) {
      return const SizedBox();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? _darkCardColor : _cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.history, color: _primaryColor, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                '最近记录',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...history.take(5).toList().asMap().entries.map((entry) {
            final index = entry.key;
            final record = entry.value;
            final bmi = record.bmi;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[800] : Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _weightColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.monitor_weight, color: _weightColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${record.weight.toStringAsFixed(1)} kg',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _weightColor,
                          ),
                        ),
                        Text(
                          '${record.date.month}月${record.date.day}日 ${record.date.hour}:${record.date.minute.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.white60 : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (bmi != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getBmiColor(record.bmiCategory).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'BMI ${bmi.toStringAsFixed(1)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: _getBmiColor(record.bmiCategory),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ).animate(delay: Duration(milliseconds: 60 * index))
                .fadeIn(duration: 300.ms)
                .slideX(begin: 0.1, end: 0);
          }),
        ],
      ),
    ).animate(delay: 300.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildTipsSection(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? _darkCardColor : _cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.lightbulb, color: Colors.amber),
              ),
              const SizedBox(width: 12),
              Text(
                '健康小贴士',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._tips.map((tip) => _buildTip(tip, isDark)),
        ],
      ),
    ).animate(delay: 360.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildTip(String text, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: isDark ? Colors.white70 : const Color(0xFF666666),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton(
    BuildContext context,
    double currentWeight,
    WeightController controller,
    bool isDark,
  ) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: isDark ? _darkBgColor : _bgColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => controller.updateWeight(currentWeight),
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: _weightColor,
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Text(
            '保存记录',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ).animate().fadeIn(delay: 420.ms).slideY(begin: 0.2, end: 0);
  }

  void _showCustomWeightDialog(
    BuildContext context,
    WeightController controller,
    double currentWeight,
    bool isDark,
  ) {
    final textController = TextEditingController(
      text: currentWeight > 0 ? currentWeight.toStringAsFixed(1) : '',
    );

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: isDark ? _darkCardColor : _cardColor,
        title: Text(
          '精确输入体重',
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
        ),
        content: TextField(
          controller: textController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            labelText: '体重 (kg)',
            labelStyle: TextStyle(color: isDark ? Colors.white60 : Colors.grey),
            filled: true,
            fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            suffixText: 'kg',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('取消', style: TextStyle(color: isDark ? Colors.white70 : Colors.grey)),
          ),
          InkWell(
            onTap: () {
              final weight = double.tryParse(textController.text);
              if (weight != null && weight > 0 && weight < 500) {
                controller.updateWeight(weight);
                Navigator.pop(dialogContext);
              } else {
                Get.snackbar('提示', '请输入有效的体重值');
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: _weightColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('保存', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  void _showSetGoalDialog(
    BuildContext context,
    WeightController controller,
    double currentWeight,
    bool isDark,
  ) {
    final textController = TextEditingController(
      text: currentWeight > 0 ? (currentWeight - 2).toStringAsFixed(1) : '60.0',
    );

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: isDark ? _darkCardColor : _cardColor,
        title: Text(
          '设置体重目标',
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
        ),
        content: TextField(
          controller: textController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            labelText: '目标体重 (kg)',
            labelStyle: TextStyle(color: isDark ? Colors.white60 : Colors.grey),
            filled: true,
            fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            suffixText: 'kg',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('取消', style: TextStyle(color: isDark ? Colors.white70 : Colors.grey)),
          ),
          InkWell(
            onTap: () {
              final target = double.tryParse(textController.text);
              if (target != null && target > 0 && target < 500) {
                controller.setWeightGoal(target);
                Navigator.pop(dialogContext);
              } else {
                Get.snackbar('提示', '请输入有效的目标体重');
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: _weightColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('设置', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  void _showHistorySheet(BuildContext context, WeightController controller, bool isDark) {
    final history = controller.historyRecords;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bctx) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: isDark ? _darkBgColor : _cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _weightColor.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  Icon(Icons.history, color: _weightColor),
                  const SizedBox(width: 12),
                  Text(
                    '体重历史记录',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.close, color: isDark ? Colors.white : Colors.grey),
                    onPressed: () => Navigator.pop(bctx),
                  ),
                ],
              ),
            ),
            Expanded(
              child: history.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.history, size: 64, color: isDark ? Colors.grey[700] : Colors.grey[300]),
                          const SizedBox(height: 16),
                          Text(
                            '暂无历史记录',
                            style: TextStyle(color: isDark ? Colors.white60 : Colors.grey[600]),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: history.length,
                      itemBuilder: (context, index) {
                        final record = history[index];
                        final bmi = record.bmi;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.grey[800] : Colors.grey[50],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isDark ? Colors.grey[700]! : Colors.grey[200]!,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: _weightColor.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.monitor_weight, color: _weightColor, size: 24),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${record.weight.toStringAsFixed(1)} kg',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: _weightColor,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${record.date.month}月${record.date.day}日 ${record.date.hour}:${record.date.minute.toString().padLeft(2, '0')}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isDark ? Colors.white60 : Colors.grey[600],
                                      ),
                                    ),
                                    if (bmi != null) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        'BMI: ${bmi.toStringAsFixed(1)} (${record.bmiCategory})',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isDark ? Colors.white60 : Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
