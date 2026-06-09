import 'package:flutter/material.dart';

class SleepTimePicker extends StatefulWidget {
  final TimeOfDay initialTime;
  final String label;

  const SleepTimePicker({
    super.key,
    required this.initialTime,
    required this.label,
  });

  @override
  State<SleepTimePicker> createState() => _SleepTimePickerState();

  static Future<TimeOfDay?> show(BuildContext context, {
    required TimeOfDay initialTime,
    required String label,
  }) {
    return showModalBottomSheet<TimeOfDay>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SleepTimePicker(initialTime: initialTime, label: label),
    );
  }
}

class _SleepTimePickerState extends State<SleepTimePicker> {
  late int _selectedHour;
  late int _selectedMinute;
  late bool _isAM;
  late FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;

  @override
  void initState() {
    super.initState();
    _selectedHour = widget.initialTime.hourOfPeriod == 0 ? 12 : widget.initialTime.hourOfPeriod;
    _selectedMinute = widget.initialTime.minute;
    _isAM = widget.initialTime.period == DayPeriod.am;
    _hourController = FixedExtentScrollController(initialItem: _selectedHour - 1);
    _minuteController = FixedExtentScrollController(initialItem: _selectedMinute);
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  TimeOfDay _getTime() {
    int hour = _selectedHour;
    if (!_isAM) {
      hour = hour == 12 ? 12 : hour + 12;
    } else {
      hour = hour == 12 ? 0 : hour;
    }
    return TimeOfDay(hour: hour, minute: _selectedMinute);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0D2818),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 标题栏
          Row(
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('取消', style: TextStyle(color: Colors.white54, fontSize: 16)),
              ),
              Expanded(
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, _getTime()),
                child: const Text('确定', style: TextStyle(color: Color(0xFF4CAF50), fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // AM/PM 切换
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildPeriodButton('上午', true),
                _buildPeriodButton('下午', false),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // 滚轮选择器
          SizedBox(
            height: 200,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 小时
                SizedBox(
                  width: 80,
                  child: ListWheelScrollView.useDelegate(
                    controller: _hourController,
                    itemExtent: 50,
                    diameterRatio: 2.0,
                    perspective: 0.005,
                    onSelectedItemChanged: (index) {
                      setState(() => _selectedHour = index + 1);
                    },
                    childDelegate: ListWheelChildBuilderDelegate(
                      childCount: 12,
                      builder: (context, index) {
                        final hour = index + 1;
                        final isSelected = _selectedHour == hour;
                        return Center(
                          child: Text(
                            hour.toString().padLeft(2, '0'),
                            style: TextStyle(
                              fontSize: isSelected ? 32 : 20,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? const Color(0xFF4CAF50) : Colors.white38,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const Text(':', style: TextStyle(color: Color(0xFF4CAF50), fontSize: 32, fontWeight: FontWeight.bold)),
                // 分钟
                SizedBox(
                  width: 80,
                  child: ListWheelScrollView.useDelegate(
                    controller: _minuteController,
                    itemExtent: 50,
                    diameterRatio: 2.0,
                    perspective: 0.005,
                    onSelectedItemChanged: (index) {
                      setState(() => _selectedMinute = index);
                    },
                    childDelegate: ListWheelChildBuilderDelegate(
                      childCount: 60,
                      builder: (context, index) {
                        final isSelected = _selectedMinute == index;
                        return Center(
                          child: Text(
                            index.toString().padLeft(2, '0'),
                            style: TextStyle(
                              fontSize: isSelected ? 32 : 20,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? const Color(0xFF4CAF50) : Colors.white38,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildPeriodButton(String label, bool isAM) {
    final isActive = _isAM == isAM;
    return GestureDetector(
      onTap: () => setState(() => _isAM = isAM),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF4CAF50).withValues(alpha: 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? const Color(0xFF4CAF50) : Colors.white38,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
