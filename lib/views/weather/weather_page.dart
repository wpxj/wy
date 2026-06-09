import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:liquid_glass_ui/liquid_glass_ui.dart';
import '../../controllers/weather_controller.dart';
import 'city_picker.dart';
import 'package:huangjing_health_v2/widgets/loading_indicator.dart';

/// 天气详情页 - 使用 huangjing-rules 设计规范
class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final WeatherController controller = WeatherController.to;

  // huangjing-rules 颜色系统
  Color get _primaryColor => const Color(0xFF4CAF50);
  Color get _cardColor => const Color(0xFFFFFFFF);
  Color get _darkCardColor => const Color(0xFF1A2E1F);
  Color get _darkBgColor => const Color(0xFF0D2818);
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  @override
  void initState() {
    super.initState();
    _initializeWeather();
  }

  Future<void> _initializeWeather() async {
    await controller.checkAndRequestLocationPermission();
    await controller.fetchWeather();
  }

  Future<void> _openCityPicker() async {
    final city = await Get.to<Map<String, dynamic>>(() => const CityPicker());
    if (city != null) {
      final lat = city['latitude'] as double;
      final lon = city['longitude'] as double;
      await controller.updateLocation(lat, lon);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (controller.isLoading.value) {
          return _buildLoadingState();
        }

        if (controller.errorMessage.value.isNotEmpty && controller.temperature.value == 0) {
          return _buildErrorState();
        }

        return _buildWeatherContent();
      }),
    );
  }

  Widget _buildLoadingState() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _isDark
              ? [const Color(0xFF1B3A2D), _darkBgColor]
              : [const Color(0xFF4A90D9), const Color(0xFF7FB3E0)],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LoadingIndicator(),
            const SizedBox(height: 16),
            Text(
              '正在获取天气...',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: () async {
                try {
                  if (kIsWeb) {
                    // Web 平台不支持 openLocationSettings，显示提示
                    Get.snackbar(
                      '提示',
                      '请在浏览器设置中启用定位权限',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  } else {
                    await Geolocator.openLocationSettings();
                  }
                } catch (e) {
                  // 兜底处理
                  Get.snackbar(
                    '提示',
                    '无法打开定位设置：$e',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                }
              },
              child: const Text(
                '打开定位设置',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _isDark
              ? [const Color(0xFF2D3A2E), _darkBgColor]
              : [const Color(0xFF5C6BC0), const Color(0xFF7986CB)],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off, size: 80, color: Colors.white54),
              const SizedBox(height: 16),
              Text(
                controller.errorMessage.value.isNotEmpty ? controller.errorMessage.value : '获取天气失败',
                style: const TextStyle(color: Colors.white, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => controller.fetchWeather(),
                icon: const Icon(Icons.refresh),
                label: const Text('重试'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: _primaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherContent() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _isDark
              ? [const Color(0xFF1B3A2D), _darkBgColor]
              : _getGradientColors(controller.weatherCode.value),
        ),
      ),
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => controller.fetchWeather(),
          color: _primaryColor,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                _buildAppBar(),
                _buildMainWeather(),
                _buildHourlyForecast(),
                _buildDailyForecast(),
                _buildWeatherDetails(),
                const SizedBox(height: 50),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_back, color: Colors.white),
            ),
          ),
          // 城市选择器
          InkWell(
            onTap: _openCityPicker,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.location_on, color: Colors.white, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    '选择城市',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_drop_down, color: Colors.white, size: 18),
                ],
              ),
            ),
          ),
          InkWell(
            onTap: () => controller.fetchWeather(),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.refresh, color: Colors.white),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.2, end: 0);
  }

  Widget _buildMainWeather() {
    // LiquidGlassContainer (blur=8) 包裹顶部主天气区
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: LiquidGlassContainer(
        blur: 8,
        opacity: _isDark ? 0.2 : 0.15,
        borderRadius: BorderRadius.circular(20),
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // 天气图标 - 48px
            Text(
              _getWeatherEmoji(controller.weatherCode.value),
              style: const TextStyle(fontSize: 48),
            )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .moveY(begin: 0, end: -8, duration: const Duration(milliseconds: 2000), curve: Curves.easeInOut)
                .then(delay: const Duration(milliseconds: 500))
                .moveY(begin: -8, end: 0, duration: const Duration(milliseconds: 2000), curve: Curves.easeInOut),
            const SizedBox(height: 16),
            // 温度 - 64px bold
            Text(
              '${controller.temperature.value.toInt()}°',
              style: const TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 1,
              ),
            ).animate().fadeIn(delay: const Duration(milliseconds: 200), duration: const Duration(milliseconds: 600)),
            const SizedBox(height: 8),
            // 天气描述 - 18px
            Text(
              controller.weatherText.value,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white70,
              ),
            ).animate().fadeIn(delay: const Duration(milliseconds: 400), duration: const Duration(milliseconds: 600)),
            const SizedBox(height: 16),
            // 位置信息
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.location_on, color: Colors.white70, size: 16),
                const SizedBox(width: 4),
                Text(
                  '当前位置',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ).animate().fadeIn(delay: const Duration(milliseconds: 500), duration: const Duration(milliseconds: 600)),
            const SizedBox(height: 8),
            // 更新时间
            Text(
              '最后更新: ${_formatTime(DateTime.now())}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ).animate().fadeIn(delay: const Duration(milliseconds: 600), duration: const Duration(milliseconds: 600)),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 100.ms, duration: 500.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildHourlyForecast() {
    // 模拟小时预报数据
    final hours = List.generate(8, (i) {
      final hour = (DateTime.now().hour + i) % 24;
      final temp = controller.temperature.value.toInt() + (i % 5) - 2;
      return {
        'hour': '${hour.toString().padLeft(2, '0')}:00',
        'temp': temp,
        'code': (controller.weatherCode.value + i) % 10,
      };
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            '24小时预报',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: _isDark ? Colors.white70 : Colors.white,
            ),
          ),
        ),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: hours.length,
            itemBuilder: (context, index) {
              final hour = hours[index];
              return Container(
                width: 72,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _isDark ? _darkCardColor : _cardColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        hour['hour'] as String,
                        style: TextStyle(
                          fontSize: 12,
                          color: _isDark ? Colors.white70 : Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _getWeatherEmoji(hour['code'] as int),
                        style: const TextStyle(fontSize: 24),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${hour['temp']}°',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ).animate(delay: Duration(milliseconds: 60 * index))
                  .fadeIn(duration: 300.ms)
                  .slideX(begin: 0.2, end: 0);
            },
          ),
        ),
      ],
    ).animate().fadeIn(delay: 300.ms, duration: 500.ms);
  }

  Widget _buildDailyForecast() {
    // 模拟每日预报数据
    final days = ['今天', '明天', '周三', '周四', '周五', '周六', '周日'];
    final dayTemps = List.generate(7, (i) {
      final baseTemp = controller.temperature.value.toInt();
      return {
        'day': days[i],
        'high': baseTemp + (i % 3) + 2,
        'low': baseTemp - (i % 4) - 1,
        'code': (controller.weatherCode.value + i) % 10,
      };
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            '7日预报',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: _isDark ? Colors.white70 : Colors.white,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _isDark ? _darkCardColor : _cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: dayTemps.asMap().entries.map((entry) {
              final index = entry.key;
              final day = entry.value;
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  border: index < dayTemps.length - 1
                      ? Border(
                          bottom: BorderSide(
                            color: _isDark ? Colors.grey[800]! : Colors.grey[200]!,
                            width: 0.5,
                          ),
                        )
                      : null,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 50,
                      child: Text(
                        day['day'] as String,
                        style: TextStyle(
                          fontSize: 14,
                          color: _isDark ? Colors.white70 : Colors.grey[600],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _getWeatherEmoji(day['code'] as int),
                      style: const TextStyle(fontSize: 20),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '${day['low']}°',
                            style: TextStyle(
                              fontSize: 14,
                              color: _isDark ? Colors.white54 : Colors.grey[500],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 60,
                            height: 4,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(2),
                              gradient: LinearGradient(
                                colors: [Colors.blue, Colors.orange],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${day['high']}°',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate(delay: Duration(milliseconds: 60 * index))
                  .fadeIn(duration: 300.ms)
                  .slideX(begin: 0.1, end: 0);
            }).toList(),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 400.ms, duration: 500.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildWeatherDetails() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Text(
              '天气详情',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _isDark ? Colors.white70 : Colors.white,
              ),
            ),
          ),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.3,
            children: [
              _buildDetailCard(Icons.air, '风速', '${controller.windSpeed.value.toInt()} km/h'),
              _buildDetailCard(Icons.explore, '风向', _getWindDirection(controller.windDirection.value)),
              _buildDetailCard(
                controller.isDay.value ? Icons.wb_sunny : Icons.nightlight,
                '时段',
                controller.isDay.value ? '白天' : '夜间',
              ),
              _buildDetailCard(Icons.location_city, '数据源', 'Open-Meteo'),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms, duration: 500.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildDetailCard(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _isDark ? _darkCardColor : _cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _primaryColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: _primaryColor, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: _isDark ? Colors.white60 : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 辅助方法
  List<Color> _getGradientColors(int weatherCode) {
    if (weatherCode == 0) {
      return controller.isDay.value
          ? [const Color(0xFF4A90D9), const Color(0xFF7FB3E0)]
          : [const Color(0xFF2C3E50), const Color(0xFF3498DB)];
    } else if (weatherCode >= 51 && weatherCode <= 82) {
      return [const Color(0xFF5C6BC0), const Color(0xFF7986CB)];
    } else if (weatherCode >= 71 && weatherCode <= 77) {
      return [const Color(0xFF78909C), const Color(0xFFB0BEC5)];
    } else {
      return [const Color(0xFF42A5F5), const Color(0xFF64B5F6)];
    }
  }

  String _getWeatherEmoji(int code) {
    if (code == 0) return controller.isDay.value ? '☀️' : '🌙';
    if (code == 1 || code == 2) return '⛅';
    if (code == 3) return '☁️';
    if (code == 45 || code == 48) return '🌫️';
    if (code >= 51 && code <= 55) return '🌧️';
    if (code >= 61 && code <= 65) return '🌧️';
    if (code >= 71 && code <= 77) return '🌨️';
    if (code >= 80 && code <= 82) return '🌦️';
    if (code >= 95) return '⛈️';
    return '🌤️';
  }

  String _getWindDirection(num degree) {
    const directions = ['北', '东北', '东', '东南', '南', '西南', '西', '西北'];
    final index = ((degree + 22.5) / 45).floor() % 8;
    return directions[index];
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}
