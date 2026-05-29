import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/health_report_service.dart';

class ReportPreviewPage extends StatefulWidget {
  final String type;

  const ReportPreviewPage({super.key, required this.type});

  @override
  State<ReportPreviewPage> createState() => _ReportPreviewPageState();
}

class _ReportPreviewPageState extends State<ReportPreviewPage> {
  final _service = HealthReportService.instance;
  Map<String, dynamic>? _data;
  bool _isLoading = true;
  bool _isSharing = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final days = widget.type == 'weekly' ? 7 : 1;
    final data = await _service.aggregateHealthData(days);
    if (mounted) {
      setState(() {
        _data = data;
        _isLoading = false;
      });
    }
  }

  Future<void> _shareReport() async {
    if (_data == null || _data!.isEmpty) return;
    setState(() => _isSharing = true);

    try {
      final token = await _service.generateReport(widget.type);
      if (token != null) {
        final url = _service.getShareUrl(token);
        final text = _service.getShareText(widget.type);
        await Clipboard.setData(ClipboardData(text: '$text\n$url'));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('链接已复制，请粘贴发送给家人，在浏览器中打开即可查看'),
              duration: Duration(seconds: 3),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('生成报告失败，请稍后重试')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('分享失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  String _fmt(dynamic n) {
    if (n == null) return '--';
    if (n is double) return n.toStringAsFixed(1);
    return n.toString();
  }

  @override
  Widget build(BuildContext context) {
    final typeLabel = widget.type == 'weekly' ? '一周' : '每日';

    return Scaffold(
      backgroundColor: const Color(0xFF0D2818),
      appBar: AppBar(
        title: Text('$typeLabel健康报告预览'),
        backgroundColor: const Color(0xFF0D2818),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _data == null || _data!.isEmpty
              ? const Center(
                  child: Text('暂无健康数据', style: TextStyle(color: Colors.white54)))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text('$typeLabel健康报告',
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Colors.white)),
                      const SizedBox(height: 8),
                      Text('${DateTime.now().subtract(Duration(days: widget.type == 'weekly' ? 7 : 1)).toString().split(' ').first} ~ ${DateTime.now().toString().split(' ').first}',
                          style: const TextStyle(fontSize: 14, color: Colors.white38)),
                      const SizedBox(height: 20),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: 1.0,
                        crossAxisSpacing: 6,
                        mainAxisSpacing: 6,
                        children: [
                          _buildCard('👣', '日均步数', _fmt(_data!['steps']), '步', _data!['stepsTrend'] ?? '--'),
                          _buildCard('💧', '日均饮水', _fmt(_data!['water']), 'ml', '完成率 ${_data!['waterPercent'] ?? '--'}%'),
                          _buildCard('🌙', '日均睡眠', _fmt(_data!['sleep']), '小时', _data!['sleepQuality'] ?? '--'),
                          _buildCard('❤️', '平均心率', _fmt(_data!['heartRate']), 'bpm', _data!['heartRateRange'] ?? '--'),
                          _buildCard('⚖️', '当前体重', _fmt(_data!['weight']), 'kg', _data!['weightChange'] ?? '--'),
                          _buildCard('⭐', '综合评分', _fmt(_data!['score']), '分', _data!['scoreLevel'] ?? '--'),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: _isSharing ? null : _shareReport,
                          icon: _isSharing
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Icon(Icons.copy),
                          label: Text(_isSharing ? '生成中...' : '复制报告链接'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4CAF50),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text('黄精健康 · 守护家人',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 13)),
                    ],
                  ),
                ),
    );
  }

  Widget _buildCard(String icon, String label, String value, String unit, String trend) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.white38)),
            const SizedBox(height: 2),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF4CAF50))),
            Text(unit, style: const TextStyle(fontSize: 10, color: Colors.white30)),
            Text(trend, style: const TextStyle(fontSize: 10, color: Colors.white38)),
          ],
        ),
      ),
    );
  }
}