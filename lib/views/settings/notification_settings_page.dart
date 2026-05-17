import 'package:flutter/material.dart';
import '../../services/settings_service.dart';
import 'package:huangjing_health_v2/widgets/loading_indicator.dart';

/// 通知设置页面
class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() => _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> with TickerProviderStateMixin {
  final SettingsService _settings = SettingsService.instance;
  
  // 通知开关状态
  bool _pushEnabled = true;
  bool _dailyAnalysis = true;
  bool _weeklyReport = true;
  bool _waterReminder = false;
  bool _exerciseReminder = false;
  
  // 提醒设置
  int _waterInterval = 2;
  TimeOfDay _exerciseStartTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _exerciseEndTime = const TimeOfDay(hour: 22, minute: 0);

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

  Future<void> _loadSettings() async {
    await _settings.init();
    if (mounted) {
      setState(() {
        _pushEnabled = _settings.pushNotificationsEnabled;
        _dailyAnalysis = _settings.dailyAnalysisReminder;
        _weeklyReport = _settings.weeklyReportPush;
        _waterReminder = _settings.waterReminder;
        _exerciseReminder = _settings.exerciseReminder;
        _waterInterval = _settings.waterReminderInterval;
        
        // 解析运动提醒时间
        final startParts = _settings.exerciseReminderStartTime.split(':');
        final endParts = _settings.exerciseReminderEndTime.split(':');
        _exerciseStartTime = TimeOfDay(
          hour: int.parse(startParts[0]),
          minute: int.parse(startParts[1]),
        );
        _exerciseEndTime = TimeOfDay(
          hour: int.parse(endParts[0]),
          minute: int.parse(endParts[1]),
        );
        
        _isLoading = false;
      });
    }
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
  Color get _iconBgColor => _primaryColor.withValues(alpha: 0.1);

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: LoadingIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: _isDark ? NotifColors.backgroundDark : NotifColors.backgroundLight,
      appBar: AppBar(
        title: const Text('通知设置'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: _textPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 通知总开关
            _buildSectionAnimated(0, '推送通知', [
              _buildSwitchTile(
                icon: Icons.notifications_active,
                iconColor: Colors.green,
                title: '启用推送通知',
                subtitle: '接收健康提醒和报告',
                value: _pushEnabled,
                onChanged: (value) async {
                  await _settings.setPushNotificationsEnabled(value);
                  setState(() => _pushEnabled = value);
                },
              ),
            ]),
            const SizedBox(height: 16),
            
            // 健康分析通知
            _buildSectionAnimated(1, '健康分析通知', [
              _buildSwitchTile(
                icon: Icons.psychology,
                iconColor: Colors.purple,
                title: '每日健康分析',
                subtitle: '每天自动生成健康分析报告',
                value: _dailyAnalysis,
                enabled: _pushEnabled,
                onChanged: (value) async {
                  await _settings.setDailyAnalysisReminder(value);
                  setState(() => _dailyAnalysis = value);
                },
              ),
              Divider(height: 1, color: _isDark ? Colors.white12 : Colors.grey.shade200),
              _buildSwitchTile(
                icon: Icons.analytics,
                iconColor: Colors.orange,
                title: '每周健康周报',
                subtitle: '每周日推送健康周报',
                value: _weeklyReport,
                enabled: _pushEnabled,
                onChanged: (value) async {
                  await _settings.setWeeklyReportPush(value);
                  setState(() => _weeklyReport = value);
                },
              ),
            ]),
            const SizedBox(height: 16),
            
            // 饮水提醒
            _buildSectionAnimated(2, '饮水提醒', [
              _buildSwitchTile(
                icon: Icons.water_drop,
                iconColor: Colors.cyan,
                title: '饮水提醒',
                subtitle: '定时提醒您喝水',
                value: _waterReminder,
                enabled: _pushEnabled,
                onChanged: (value) async {
                  await _settings.setWaterReminder(value);
                  setState(() => _waterReminder = value);
                },
              ),
              if (_waterReminder && _pushEnabled) ...[
                Divider(height: 1, color: _isDark ? Colors.white12 : Colors.grey.shade200),
                _buildWaterIntervalTile(),
              ],
            ]),
            const SizedBox(height: 16),
            
            // 运动提醒
            _buildSectionAnimated(3, '运动提醒', [
              _buildSwitchTile(
                icon: Icons.directions_walk,
                iconColor: Colors.blue,
                title: '运动提醒',
                subtitle: '提醒您保持运动习惯',
                value: _exerciseReminder,
                enabled: _pushEnabled,
                onChanged: (value) async {
                  await _settings.setExerciseReminder(value);
                  setState(() => _exerciseReminder = value);
                },
              ),
              if (_exerciseReminder && _pushEnabled) ...[
                Divider(height: 1, color: _isDark ? Colors.white12 : Colors.grey.shade200),
                _buildExerciseTimeTile(),
              ],
            ]),
            const SizedBox(height: 24),
            
            // 提示文字
            _buildInfoBoxAnimated(4),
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

  Widget _buildInfoBoxAnimated(int index) {
    return FadeTransition(
      opacity: _fadeAnimations[index],
      child: SlideTransition(
        position: _slideAnimations[index],
        child: _buildInfoBox(),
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
    bool enabled = true,
  }) {
    return InkWell(
      onTap: enabled ? () => onChanged(!value) : null,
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
                      color: enabled ? _textPrimary : _textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: enabled ? _textSecondary : _textSecondary.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: enabled ? onChanged : null,
              activeThumbColor: _primaryColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWaterIntervalTile() {
    return InkWell(
      onTap: () async {
        final newInterval = await _showWaterIntervalPicker();
        if (newInterval != null) {
          await _settings.setWaterReminderInterval(newInterval);
          setState(() => _waterInterval = newInterval);
        }
      },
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
              child: Icon(Icons.timer, color: _primaryColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '提醒间隔',
                style: TextStyle(color: _textPrimary),
              ),
            ),
            Text(
              '每 $_waterInterval 小时',
              style: TextStyle(color: _textSecondary, fontWeight: FontWeight.w500),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, color: _textSecondary),
          ],
        ),
      ),
    );
  }

  Future<int?> _showWaterIntervalPicker() async {
    int selected = _waterInterval;
    return showDialog<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('选择提醒间隔'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(8, (index) {
              final interval = index + 1;
              return RadioListTile<int>(
                title: Text('每 $interval 小时'),
                value: interval,
                groupValue: selected,
                activeColor: _primaryColor,
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() => selected = value);
                  }
                },
              );
            }),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('取消', style: TextStyle(color: _textSecondary)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, selected),
              style: ElevatedButton.styleFrom(backgroundColor: _primaryColor),
              child: const Text('确定', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExerciseTimeTile() {
    return InkWell(
      onTap: () async {
        final result = await showTimeRangePicker();
        if (result != null) {
          await _settings.setExerciseReminderStartTime(
            '${result.start.hour.toString().padLeft(2, '0')}:${result.start.minute.toString().padLeft(2, '0')}',
          );
          await _settings.setExerciseReminderEndTime(
            '${result.end.hour.toString().padLeft(2, '0')}:${result.end.minute.toString().padLeft(2, '0')}',
          );
          setState(() {
            _exerciseStartTime = result.start;
            _exerciseEndTime = result.end;
          });
        }
      },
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
              child: Icon(Icons.access_time, color: _primaryColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '提醒时段',
                    style: TextStyle(color: _textPrimary),
                  ),
                  Text(
                    '${_exerciseStartTime.format(context)} - ${_exerciseEndTime.format(context)}',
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

  Widget _buildInfoBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: _isDark ? 0.15 : 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.blue),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '您可以在系统设置中管理应用的推送权限，包括声音、徽章等选项。',
              style: TextStyle(color: Colors.blue.shade700, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Future<({TimeOfDay start, TimeOfDay end})?> showTimeRangePicker() async {
    TimeOfDay startTime = _exerciseStartTime;
    TimeOfDay endTime = _exerciseEndTime;

    return showDialog<({TimeOfDay start, TimeOfDay end})>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('设置提醒时段'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text('开始时间', style: TextStyle(color: _textPrimary)),
                trailing: TextButton(
                  onPressed: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: startTime,
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: ColorScheme.light(primary: _primaryColor),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (time != null) {
                      setDialogState(() => startTime = time);
                    }
                  },
                  child: Text(startTime.format(context), style: TextStyle(color: _primaryColor)),
                ),
              ),
              ListTile(
                title: Text('结束时间', style: TextStyle(color: _textPrimary)),
                trailing: TextButton(
                  onPressed: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: endTime,
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: ColorScheme.light(primary: _primaryColor),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (time != null) {
                      setDialogState(() => endTime = time);
                    }
                  },
                  child: Text(endTime.format(context), style: TextStyle(color: _primaryColor)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('取消', style: TextStyle(color: _textSecondary)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, (start: startTime, end: endTime)),
              style: ElevatedButton.styleFrom(backgroundColor: _primaryColor),
              child: const Text('确定', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

// Notification settings colors
class NotifColors {
  static const Color primary = Color(0xFF4CAF50);
  static const Color backgroundLight = Color(0xFFF5F7FA);
  static const Color backgroundDark = Color(0xFF0D2818);
  static const Color cardDark = Color(0xFF1A2E1F);
}
