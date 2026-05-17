import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/health_data_service.dart';
import 'package:huangjing_health_v2/widgets/loading_indicator.dart';

/// 心率监测页 - 使用 huangjing-rules 设计规范
class HeartRatePage extends StatefulWidget {
  const HeartRatePage({super.key});

  @override
  State<HeartRatePage> createState() => _HeartRatePageState();
}

class _HeartRatePageState extends State<HeartRatePage> {
  final HealthDataService _healthService = HealthDataService();
  int _currentHeartRate = 72;
  bool _isLoading = true;
  bool _isMonitoring = false;
  Timer? _timer;
  final List<int> _heartRateHistory = [];

  // huangjing-rules 颜色系统
  Color get _primaryColor => const Color(0xFF4CAF50);
  Color get _heartColor => const Color(0xFFE91E63);
  Color get _cardColor => const Color(0xFFFFFFFF);
  Color get _darkCardColor => const Color(0xFF1A2E1F);
  Color get _bgColor => const Color(0xFFF5F7FA);
  Color get _darkBgColor => const Color(0xFF0D2818);

  // 静态建议文本
  static const List<String> _tips = [
    '静息心率正常范围：60-100次/分钟',
    '经常运动者静息心率可能低于60次/分钟',
    '情绪波动、咖啡因、剧烈运动会导致心率升高',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    await _healthService.init();
    final data = await _healthService.getTodayData();
    if (mounted) {
      setState(() {
        _currentHeartRate = data.heartRate;
        _heartRateHistory.add(data.heartRate);
        _isLoading = false;
      });
    }
  }

  Future<void> _updateHeartRate(int rate) async {
    await _healthService.updateHeartRate(rate);
    if (mounted) {
      setState(() {
        _currentHeartRate = rate;
        _heartRateHistory.add(rate);
        if (_heartRateHistory.length > 10) {
          _heartRateHistory.removeAt(0);
        }
      });
    }
  }

  void _startMonitoring() {
    setState(() {
      _isMonitoring = true;
    });
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      final newRate = _currentHeartRate + (DateTime.now().millisecond % 10 - 5);
      _updateHeartRate(newRate.clamp(50, 120));
    });
  }

  void _stopMonitoring() {
    _timer?.cancel();
    setState(() {
      _isMonitoring = false;
    });
  }

  Color _getHeartRateColor(int rate) {
    if (rate < 60) return Colors.blue;
    if (rate <= 100) return _primaryColor;
    if (rate <= 120) return Colors.orange;
    return _heartColor;
  }

  String _getHeartRateStatus(int rate) {
    if (rate < 60) return '偏低';
    if (rate <= 100) return '正常';
    if (rate <= 120) return '稍高';
    return '过高';
  }

  String _getAdvice(int rate) {
    if (rate < 60) return '心率偏低，建议适当运动增强心肺功能';
    if (rate <= 100) return '心率正常，保持良好的生活习惯';
    if (rate <= 120) return '心率稍高，注意休息，避免剧烈运动';
    return '心率过高，请保持冷静，必要时就医';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: isDark ? _darkBgColor : _bgColor,
        appBar: AppBar(
          title: const Text('心率监测'),
          backgroundColor: isDark ? _darkBgColor : _heartColor,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: LoadingIndicator(),
        ),
      );
    }

    final rateColor = _getHeartRateColor(_currentHeartRate);

    return Scaffold(
      backgroundColor: isDark ? _darkBgColor : _bgColor,
      appBar: AppBar(
        title: const Text('心率监测'),
        backgroundColor: isDark ? _darkBgColor : _heartColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeartRateHeader(rateColor, isDark),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildMonitorCard(isDark),
                  const SizedBox(height: 16),
                  _buildManualInputCard(isDark),
                  const SizedBox(height: 16),
                  _buildHistoryCard(isDark),
                  const SizedBox(height: 16),
                  _buildAdviceCard(isDark),
                  const SizedBox(height: 16),
                  _buildRangeCard(isDark),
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

  Widget _buildHeartRateHeader(Color rateColor, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [rateColor.withValues(alpha: 0.3), _darkBgColor]
              : [rateColor, rateColor.withValues(alpha: 0.7)],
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
                    value: (_currentHeartRate / 120).clamp(0.0, 1.0),
                    strokeWidth: 8,
                    backgroundColor: isDark ? Colors.white12 : Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 1.0, end: 1.1),
                      duration: Duration(milliseconds: _isMonitoring ? 60000 ~/ _currentHeartRate : 1000),
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: _isMonitoring ? value : 1.0,
                          child: const Icon(
                            Icons.favorite,
                            color: Colors.white,
                            size: 28,
                          ),
                        );
                      },
                      onEnd: () {
                        if (_isMonitoring && mounted) setState(() {});
                      },
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$_currentHeartRate',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'BPM',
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
          // 状态标签
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _getHeartRateStatus(_currentHeartRate),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildMonitorCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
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
          InkWell(
            onTap: _isMonitoring ? _stopMonitoring : _startMonitoring,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              decoration: BoxDecoration(
                color: _isMonitoring ? _heartColor : _primaryColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_isMonitoring ? Icons.stop : Icons.play_arrow, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    _isMonitoring ? '停止监测' : '开始监测',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isMonitoring) ...[
            const SizedBox(height: 12),
            Text(
              '实时监测中...每3秒更新一次',
              style: TextStyle(color: isDark ? Colors.white60 : Colors.grey[600]),
            ),
          ],
        ],
      ),
    ).animate(delay: 120.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildManualInputCard(bool isDark) {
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
            '手动记录',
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
                onTap: () => _updateHeartRate((_currentHeartRate - 1).clamp(30, 200)),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _heartColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.remove_circle, color: _heartColor, size: 32),
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: _heartColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.favorite, color: _heartColor),
                    const SizedBox(width: 8),
                    Text(
                      '$_currentHeartRate',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: _heartColor,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text('BPM', style: TextStyle(color: _heartColor)),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              InkWell(
                onTap: () => _updateHeartRate((_currentHeartRate + 1).clamp(30, 200)),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _heartColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.add_circle, color: _heartColor, size: 32),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate(delay: 180.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildHistoryCard(bool isDark) {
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
          if (_heartRateHistory.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  '暂无历史记录',
                  style: TextStyle(color: isDark ? Colors.white60 : Colors.grey[600]),
                ),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _heartRateHistory.reversed.take(8).toList().asMap().entries.map((entry) {
                final index = entry.key;
                final rate = entry.value;
                final color = _getHeartRateColor(rate);

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$rate BPM',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ).animate(delay: Duration(milliseconds: 60 * index))
                    .fadeIn(duration: 300.ms)
                    .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1));
              }).toList(),
            ),
        ],
      ),
    ).animate(delay: 240.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildAdviceCard(bool isDark) {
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
                '健康建议',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _heartColor.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: _heartColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _getAdvice(_currentHeartRate),
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ..._tips.map((tip) => _buildTip(tip, isDark)),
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

  Widget _buildRangeCard(bool isDark) {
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
            '心率参考范围',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          _buildRangeItem('< 60', '偏低', Colors.blue, isDark),
          _buildRangeItem('60-100', '正常', _primaryColor, isDark),
          _buildRangeItem('100-120', '稍高', Colors.orange, isDark),
          _buildRangeItem('> 120', '过高', _heartColor, isDark),
        ],
      ),
    ).animate(delay: 360.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildRangeItem(String range, String status, Color color, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            range,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            status,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            ' BPM',
            style: TextStyle(color: isDark ? Colors.white60 : Colors.grey),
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
        onTap: () => _updateHeartRate(_currentHeartRate),
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: _heartColor,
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
}
