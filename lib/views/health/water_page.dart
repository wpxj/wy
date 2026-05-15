import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../controllers/health_controller.dart';

/// 饮水记录页 - 使用 huangjing-rules 设计规范
class WaterPage extends StatelessWidget {
  const WaterPage({super.key});

  // huangjing-rules 颜色系统
  Color get _primaryColor => const Color(0xFF4CAF50);
  Color get _cardColor => const Color(0xFFFFFFFF);
  Color get _darkCardColor => const Color(0xFF1A2E1F);
  Color get _bgColor => const Color(0xFFF5F7FA);
  Color get _darkBgColor => const Color(0xFF0D2818);
  Color get _waterColor => const Color(0xFF2196F3);

  static const List<Map<String, String>> _timeSlots = [
    {'time': '06:00 - 08:00', 'desc': '早起第一杯水'},
    {'time': '09:00 - 11:00', 'desc': '上午工作时段'},
    {'time': '12:00 - 14:00', 'desc': '午餐配水'},
    {'time': '15:00 - 17:00', 'desc': '下午茶时段'},
    {'time': '18:00 - 20:00', 'desc': '晚餐后饮水'},
    {'time': '21:00 后', 'desc': '睡前少量'},
  ];

  // 模拟历史记录
  List<Map<String, dynamic>> _getHistoryRecords(int currentWater) {
    final now = DateTime.now();
    return List.generate(5, (i) {
      final date = now.subtract(Duration(days: i));
      final water = (currentWater * (0.6 + 0.4 * (i % 3))).toInt();
      return {
        'date': date,
        'water': water,
        'ml': water * 250,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GetX<HealthController>(
      builder: (controller) {
        final currentWater = controller.water;
        final waterGoal = controller.waterGoal;
        final progress = currentWater / waterGoal;
        final remaining = waterGoal - currentWater;
        final ml = currentWater * 250;
        final historyRecords = _getHistoryRecords(currentWater);

        return Scaffold(
          backgroundColor: isDark ? _darkBgColor : _bgColor,
          appBar: AppBar(
            title: const Text('饮水记录'),
            backgroundColor: isDark ? _darkBgColor : _waterColor,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                _buildWaterHeader(currentWater, waterGoal, progress, remaining, ml, isDark),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildAddWaterCard(context, currentWater, controller, isDark),
                      const SizedBox(height: 16),
                      _buildHistoryCard(historyRecords, isDark),
                      const SizedBox(height: 16),
                      _buildTimeSlotCard(currentWater, isDark),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: _buildBottomButton(currentWater, controller, isDark),
        );
      },
    );
  }

  Widget _buildWaterHeader(int currentWater, int waterGoal, double progress, int remaining, int ml, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1A3550), _darkBgColor]
              : [_waterColor, _waterColor.withValues(alpha: 0.7)],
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
                    value: progress.clamp(0.0, 1.0),
                    strokeWidth: 8,
                    backgroundColor: isDark ? Colors.white12 : Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.water_drop, color: Colors.white, size: 24),
                    const SizedBox(height: 4),
                    Text(
                      '$currentWater',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '/ $waterGoal 杯',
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
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildStatItem('$ml', 'ml', isDark),
              Container(
                width: 1,
                height: 40,
                color: Colors.white30,
                margin: const EdgeInsets.symmetric(horizontal: 20),
              ),
              _buildStatItem('$currentWater', '杯', isDark),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            remaining > 0 ? '还需 $remaining 杯达标' : '已达标!',
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildStatItem(String value, String unit, bool isDark) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          unit,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildAddWaterCard(BuildContext context, int currentWater, HealthController controller, bool isDark) {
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
            '添加饮水',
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
              _buildAddButton('+1杯', () => controller.addWater(1), Icons.local_drink, isDark),
              _buildAddButton('+2杯', () => controller.addWater(2), Icons.local_cafe, isDark),
              _buildAddButton('自定义', () => _showCustomDialog(context, controller), Icons.add_circle, isDark),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              InkWell(
                onTap: currentWater > 0 ? () => controller.reduceWater(1) : null,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _waterColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.remove_circle, color: _waterColor, size: 32),
                ),
              ),
              const SizedBox(width: 20),
              Text(
                '$currentWater',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: _waterColor),
              ),
              const SizedBox(width: 8),
              Text('杯', style: TextStyle(fontSize: 16, color: isDark ? Colors.white70 : Colors.grey)),
              const SizedBox(width: 20),
              InkWell(
                onTap: () => controller.addWater(1),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _waterColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.add_circle, color: _waterColor, size: 32),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate(delay: 120.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildAddButton(String label, VoidCallback onPressed, IconData icon, bool isDark) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: _waterColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryCard(List<Map<String, dynamic>> records, bool isDark) {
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
                '历史记录',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...records.asMap().entries.map((entry) {
            final index = entry.key;
            final record = entry.value;
            final date = record['date'] as DateTime;
            final water = record['water'] as int;
            final ml = record['ml'] as int;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[800] : Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${date.month}月${date.day}日',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white60 : Colors.grey[600],
                      ),
                    ),
                  ),
                  Text(
                    '$water 杯',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _waterColor,
                    ),
                  ),
                  Text(
                    ' ($ml ml)',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white60 : Colors.grey,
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
    ).animate(delay: 180.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildTimeSlotCard(int currentWater, bool isDark) {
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
                child: Icon(Icons.access_time, color: Colors.amber),
              ),
              const SizedBox(width: 12),
              Text(
                '饮水时间表',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._timeSlots.asMap().entries.map((entry) {
            final index = entry.key;
            final completed = currentWater >= entry.key + 1;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(
                    completed ? Icons.check_circle : Icons.circle_outlined,
                    color: completed ? Colors.green : (isDark ? Colors.grey[600] : Colors.grey),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    entry.value['time']!,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      entry.value['desc']!,
                      style: TextStyle(
                        color: isDark ? Colors.white60 : Colors.grey[600],
                        fontSize: 14,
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
    ).animate(delay: 240.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildBottomButton(int currentWater, HealthController controller, bool isDark) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: 16,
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
        onTap: () {},
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: _waterColor,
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
    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0);
  }

  void _showCustomDialog(BuildContext context, HealthController controller) {
    int customCups = 1;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            backgroundColor: isDark ? _darkCardColor : _cardColor,
            title: Text(
              '自定义饮水量',
              style: TextStyle(color: isDark ? Colors.white : Colors.black87),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () {
                        if (customCups > 1) {
                          setDialogState(() => customCups--);
                        }
                      },
                      icon: Icon(Icons.remove_circle, color: _waterColor),
                    ),
                    const SizedBox(width: 20),
                    Text(
                      '$customCups',
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: _waterColor),
                    ),
                    const SizedBox(width: 20),
                    IconButton(
                      onPressed: () {
                        setDialogState(() => customCups++);
                      },
                      icon: Icon(Icons.add_circle, color: _waterColor),
                    ),
                  ],
                ),
                Text(
                  '杯',
                  style: TextStyle(color: isDark ? Colors.white70 : Colors.grey),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text('取消', style: TextStyle(color: isDark ? Colors.white70 : Colors.grey)),
              ),
              InkWell(
                onTap: () {
                  controller.addWater(customCups);
                  Navigator.pop(dialogContext);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: _waterColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('添加', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
