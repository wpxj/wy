import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/health_data_service.dart';
import 'package:huangjing_health_v2/widgets/loading_indicator.dart';

/// 睡眠分析页 - 使用 huangjing-rules 设计规范
class SleepPage extends StatefulWidget {
  const SleepPage({super.key});

  @override
  State<SleepPage> createState() => _SleepPageState();
}

class _SleepPageState extends State<SleepPage> {
  final HealthDataService _healthService = HealthDataService();
  late double _sleepHours;
  late double _sleepGoal;
  bool _isLoading = true;
  TimeOfDay _bedtime = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay _wakeTime = const TimeOfDay(hour: 6, minute: 0);

  // huangjing-rules 颜色系统
  Color get _primaryColor => const Color(0xFF4CAF50);
  Color get _sleepColor => const Color(0xFF673AB7);
  Color get _cardColor => const Color(0xFFFFFFFF);
  Color get _darkCardColor => const Color(0xFF1A2E1F);
  Color get _bgColor => const Color(0xFFF5F7FA);
  Color get _darkBgColor => const Color(0xFF0D2818);

  // 模拟历史记录
  List<Map<String, dynamic>> _getHistoryRecords() {
    final now = DateTime.now();
    return List.generate(5, (i) {
      final date = now.subtract(Duration(days: i));
      final hours = _sleepHours * (0.7 + 0.3 * (i % 3));
      return {
        'date': date,
        'hours': hours,
        'quality': _getSleepQuality(hours),
      };
    });
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _healthService.init();
    final data = await _healthService.getTodayData();
    setState(() {
      _sleepHours = data.sleepHours;
      _sleepGoal = data.sleepGoal;
      _isLoading = false;
    });
  }

  Future<void> _updateSleep(double hours) async {
    await _healthService.updateSleep(hours);
    setState(() {
      _sleepHours = hours;
    });
  }

  double _calculateSleepDuration() {
    int bedMinutes = _bedtime.hour * 60 + _bedtime.minute;
    int wakeMinutes = _wakeTime.hour * 60 + _wakeTime.minute;
    int duration;
    if (wakeMinutes > bedMinutes) {
      duration = wakeMinutes - bedMinutes;
    } else {
      duration = (24 * 60 - bedMinutes) + wakeMinutes;
    }
    return duration / 60.0;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: isDark ? _darkBgColor : _bgColor,
        appBar: AppBar(
          title: const Text('睡眠分析'),
          backgroundColor: isDark ? _darkBgColor : _sleepColor,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: LoadingIndicator(),
        ),
      );
    }

    final progress = _sleepHours / _sleepGoal;
    final quality = _getSleepQuality(_sleepHours);
    final qualityColor = _getQualityColor(quality);
    final historyRecords = _getHistoryRecords();

    return Scaffold(
      backgroundColor: isDark ? _darkBgColor : _bgColor,
      appBar: AppBar(
        title: const Text('睡眠分析'),
        backgroundColor: isDark ? _darkBgColor : _sleepColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildSleepHeader(progress, quality, qualityColor, isDark),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildTimeSelectorSection(isDark),
                  const SizedBox(height: 16),
                  _buildManualAdjustSection(isDark),
                  const SizedBox(height: 16),
                  _buildHistorySection(historyRecords, isDark),
                  const SizedBox(height: 16),
                  _buildSuggestionSection(isDark),
                  const SizedBox(height: 16),
                  _buildSleepStageSection(isDark),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomButton(isDark),
    );
  }

  Widget _buildSleepHeader(double progress, String quality, Color qualityColor, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF2D1F47), _darkBgColor]
              : [_sleepColor, _sleepColor.withValues(alpha: 0.7)],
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
                    const Icon(Icons.bedtime, color: Colors.white, size: 24),
                    const SizedBox(height: 4),
                    Text(
                      _sleepHours.toStringAsFixed(1),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '/ ${_sleepGoal.toStringAsFixed(1)}h',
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
          // 睡眠质量标签
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: qualityColor.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star, color: qualityColor, size: 18),
                const SizedBox(width: 8),
                Text(
                  '睡眠质量: $quality',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '完成: ${(progress * 100).toStringAsFixed(0)}%',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildTimeSelectorSection(bool isDark) {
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
          Text(
            '设置睡眠时间',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildTimeSelector('入睡时间', _bedtime, Icons.nightlight_round, isDark)),
              const SizedBox(width: 16),
              Expanded(child: _buildTimeSelector('起床时间', _wakeTime, Icons.wb_sunny, isDark)),
            ],
          ),
        ],
      ),
    ).animate(delay: 120.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildTimeSelector(String label, TimeOfDay time, IconData icon, bool isDark) {
    return InkWell(
      onTap: () async {
        final selected = await showTimePicker(
          context: context,
          initialTime: time,
        );
        if (selected != null) {
          setState(() {
            if (label == '入睡时间') {
              _bedtime = selected;
            } else {
              _wakeTime = selected;
            }
            _updateSleep(_calculateSleepDuration());
          });
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _sleepColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: _sleepColor),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: isDark ? Colors.white60 : Colors.grey[600],
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _sleepColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManualAdjustSection(bool isDark) {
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
          Text(
            '手动调整时长',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              InkWell(
                onTap: () {
                  final newHours = (_sleepHours - 0.5).clamp(0.0, 24.0);
                  _updateSleep(newHours);
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _sleepColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.remove_circle, color: _sleepColor, size: 32),
                ),
              ),
              const SizedBox(width: 20),
              Text(
                '${_sleepHours.toStringAsFixed(1)}h',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: _sleepColor,
                ),
              ),
              const SizedBox(width: 20),
              InkWell(
                onTap: () {
                  final newHours = (_sleepHours + 0.5).clamp(0.0, 24.0);
                  _updateSleep(newHours);
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _sleepColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.add_circle, color: _sleepColor, size: 32),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate(delay: 180.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildHistorySection(List<Map<String, dynamic>> records, bool isDark) {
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
            final hours = record['hours'] as double;
            final quality = record['quality'] as String;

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
                    '${hours.toStringAsFixed(1)}h',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _sleepColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _getQualityColor(quality).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      quality,
                      style: TextStyle(
                        fontSize: 12,
                        color: _getQualityColor(quality),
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
    ).animate(delay: 240.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildSuggestionSection(bool isDark) {
    final tips = [
      '成年人建议每天睡眠7-9小时',
      '保持规律的作息时间有助于提高睡眠质量',
      '睡前避免使用电子设备，减少蓝光影响',
      '睡前避免摄入咖啡因和重餐',
    ];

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
                child: const Icon(Icons.tips_and_updates, color: Colors.amber),
              ),
              const SizedBox(width: 12),
              Text(
                '睡眠建议',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...tips.map((tip) => _buildTip(tip, isDark)),
        ],
      ),
    ).animate(delay: 300.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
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

  Widget _buildSleepStageSection(bool isDark) {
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
          Text(
            '健康睡眠结构参考',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          _buildSleepStage('浅睡眠', '20-30%', '约1.5-2小时', isDark),
          _buildSleepStage('深睡眠', '20-25%', '约1.5-2小时', isDark),
          _buildSleepStage('快速眼动期', '20-25%', '约1.5-2小时', isDark),
        ],
      ),
    ).animate(delay: 360.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildSleepStage(String stage, String percent, String duration, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              stage,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
          Expanded(
            child: Text(
              percent,
              style: TextStyle(color: isDark ? Colors.white60 : Colors.grey[600]),
            ),
          ),
          Expanded(
            child: Text(
              duration,
              style: TextStyle(color: isDark ? Colors.white60 : Colors.grey[600]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton(bool isDark) {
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
        onTap: () {},
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: _sleepColor,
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

  String _getSleepQuality(double hours) {
    if (hours >= 9) return '过多';
    if (hours >= 7 && hours < 9) return '优秀';
    if (hours >= 6 && hours < 7) return '良好';
    if (hours >= 5 && hours < 6) return '偏少';
    return '不足';
  }

  Color _getQualityColor(String quality) {
    switch (quality) {
      case '优秀':
        return Colors.green;
      case '良好':
        return Colors.lightGreen;
      case '偏少':
        return Colors.orange;
      case '过多':
        return Colors.amber;
      default:
        return Colors.red;
    }
  }
}
