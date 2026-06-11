import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import '../../services/health_data_hub.dart';

class ReportPreviewPage extends StatefulWidget {
  final String type;

  const ReportPreviewPage({super.key, required this.type});

  @override
  State<ReportPreviewPage> createState() => _ReportPreviewPageState();
}

class _ReportPreviewPageState extends State<ReportPreviewPage> {
  final _hub = HealthDataHub.instance;
  final GlobalKey _repaintKey = GlobalKey();
  Map<String, dynamic>? _data;
  bool _isLoading = true;
  bool _isSharing = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      await _hub.syncFromController(force: true);
    } catch (_) {}
    final days = widget.type == 'weekly' ? 7 : 1;
    final data = await _hub.aggregateData(days);
    if (mounted) {
      setState(() {
        _data = data;
        _isLoading = false;
      });
    }
  }

  Future<void> _shareAsImage() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);

    try {
      final boundary = _repaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/health_report.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());

      await Share.shareXFiles(
        [XFile(file.path)],
        text: _hub.getShareText(widget.type),
      );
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

  String _formatNumber(dynamic n) {
    if (n == null) return '--';
    if (n is double) return n.toStringAsFixed(1);
    return n.toString();
  }

  @override
  Widget build(BuildContext context) {
    final typeLabel = widget.type == 'weekly' ? '一周' : '每日';
    final now = DateTime.now();
    final startDate = now.subtract(Duration(days: widget.type == 'weekly' ? 7 : 1));
    final dateRange = '${startDate.toString().split(' ').first} ~ ${now.toString().split(' ').first}';

    return Scaffold(
      backgroundColor: const Color(0xFF0D2818),
      appBar: AppBar(
        title: Text('$typeLabel健康报告预览'),
        backgroundColor: const Color(0xFF0D2818),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _data == null || _data!.isEmpty
              ? const Center(child: Text('暂无健康数据', style: TextStyle(color: Colors.white54)))
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      RepaintBoundary(
                        key: _repaintKey,
                        child: Container(
                          decoration: const BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage('assets/images/health_report_bg.png'),
                              fit: BoxFit.cover,
                            ),
                          ),
                          padding: const EdgeInsets.fromLTRB(48, 64, 48, 64),
                          child: Column(
                            children: [
                              // 顶部标题区域
                              Text(
                                '$typeLabel健康报告',
                                style: const TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                dateRange,
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: Color(0xFF9CA3AF),
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 48),
                              // 核心数据区：2×3 网格
                              GridView.count(
                                crossAxisCount: 2,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                childAspectRatio: 300 / 250,
                                crossAxisSpacing: 42,
                                mainAxisSpacing: 32,
                                children: [
                                  _buildCard('👣', '日均步数', _formatNumber(_data!['steps']), '步', _data!['stepsTrend'] ?? '--'),
                                  _buildCard('💧', '日均饮水', _formatNumber(_data!['water']), 'ml', '完成率 ${_data!['waterPercent'] ?? '--'}%'),
                                  _buildCard('🌙', '日均睡眠', _formatNumber(_data!['sleep']), '小时', _data!['sleepQuality'] ?? '--'),
                                  _buildCard('❤️', '平均心率', _formatNumber(_data!['heartRate']), 'bpm', _data!['heartRateRange'] ?? '--'),
                                  _buildCard('⚖️', '当前体重', _formatNumber(_data!['weight']), 'kg', _data!['weightChange'] ?? '--'),
                                  _buildCard('⭐', '综合评分', _formatNumber(_data!['score']), '分', _data!['scoreLevel'] ?? '--'),
                                ],
                              ),
                              const SizedBox(height: 48),
                              // 底部品牌区域
                              const Text(
                                '黄精健康 · 守护家人',
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Color(0xFF9CA3AF),
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${now.toString().substring(0, 16).replaceAll('T', ' ')} 生成',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF6B7280),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: _isSharing ? null : _shareAsImage,
                          icon: _isSharing
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Icon(Icons.share),
                          label: Text(_isSharing ? '生成中...' : '分享报告图片'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4CAF50),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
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
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: const TextStyle(fontSize: 28)),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4CAF50),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            unit,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF9CA3AF),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.bottomRight,
            child: Text(
              trend,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF9CA3AF),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
