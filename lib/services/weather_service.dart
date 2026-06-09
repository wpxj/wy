import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

/// 天气数据模型
class WeatherData {
  final String cityName;
  final String country;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final String weatherCode;
  final String weatherIcon;
  final int aqi;
  final List<HourlyForecast> hourlyForecast;
  final List<DailyForecast> dailyForecast;
  final bool isCurrentLocation;
  final DateTime updateTime;

  WeatherData({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.weatherCode,
    required this.weatherIcon,
    required this.aqi,
    required this.hourlyForecast,
    required this.dailyForecast,
    required this.isCurrentLocation,
    required this.updateTime,
  });

  factory WeatherData.fromOpenMeteo(
    Map<String, dynamic> currentData,
    Map<String, dynamic> hourlyData,
    Map<String, dynamic> dailyData,
    String cityName,
    String country, {
    bool isCurrentLocation = true,
  }) {
    final current = currentData['current'] ?? {};
    final hourly = hourlyData['hourly'] ?? {};
    final daily = dailyData['daily'] ?? {};

    return WeatherData(
      cityName: cityName,
      country: country,
      temperature: (current['temperature_2m'] ?? 0).toDouble(),
      feelsLike: (current['apparent_temperature'] ?? 0).toDouble(),
      humidity: (current['relative_humidity_2m'] ?? 0).toInt(),
      windSpeed: (current['wind_speed_10m'] ?? 0).toDouble(),
      weatherCode: _getWeatherDescription(current['weather_code'] ?? 0),
      weatherIcon: _getWeatherIcon(current['weather_code'] ?? 0),
      aqi: 0,
      hourlyForecast: _parseHourlyForecast(hourly),
      dailyForecast: _parseDailyForecast(daily),
      isCurrentLocation: isCurrentLocation,
      updateTime: DateTime.now(),
    );
  }

  static List<HourlyForecast> _parseHourlyForecast(Map<String, dynamic> hourly) {
    final times = hourly['time'] as List? ?? [];
    final temps = hourly['temperature_2m'] as List? ?? [];
    final codes = hourly['weather_code'] as List? ?? [];
    
    final now = DateTime.now();
    final forecasts = <HourlyForecast>[];
    
    for (int i = 0; i < times.length && forecasts.length < 24; i++) {
      final time = DateTime.tryParse(times[i] ?? '');
      if (time != null && time.isAfter(now)) {
        forecasts.add(HourlyForecast(
          time: time,
          temperature: (temps.length > i ? temps[i] : 0).toDouble(),
          weatherCode: _getWeatherDescription(codes.length > i ? codes[i] : 0),
          weatherIcon: _getWeatherIcon(codes.length > i ? codes[i] : 0),
        ));
      }
    }
    return forecasts;
  }

  static List<DailyForecast> _parseDailyForecast(Map<String, dynamic> daily) {
    final times = daily['time'] as List? ?? [];
    final maxTemps = daily['temperature_2m_max'] as List? ?? [];
    final minTemps = daily['temperature_2m_min'] as List? ?? [];
    final codes = daily['weather_code'] as List? ?? [];
    
    final forecasts = <DailyForecast>[];
    
    for (int i = 0; i < times.length && forecasts.length < 7; i++) {
      final date = DateTime.tryParse(times[i] ?? '');
      if (date != null) {
        forecasts.add(DailyForecast(
          date: date,
          maxTemperature: (maxTemps.length > i ? maxTemps[i] : 0).toDouble(),
          minTemperature: (minTemps.length > i ? minTemps[i] : 0).toDouble(),
          weatherCode: _getWeatherDescription(codes.length > i ? codes[i] : 0),
          weatherIcon: _getWeatherIcon(codes.length > i ? codes[i] : 0),
        ));
      }
    }
    return forecasts;
  }

  static String _getWeatherDescription(int code) {
    switch (code) {
      case 0:
        return '晴';
      case 1:
      case 2:
      case 3:
        return '多云';
      case 45:
      case 48:
        return '雾';
      case 51:
      case 53:
      case 55:
        return '毛毛雨';
      case 56:
      case 57:
        return '冻毛毛雨';
      case 61:
      case 63:
      case 65:
        return '小雨';
      case 66:
      case 67:
        return '冻雨';
      case 71:
      case 73:
      case 75:
        return '雪';
      case 77:
        return '雪粒';
      case 80:
      case 81:
      case 82:
        return '阵雨';
      case 85:
      case 86:
        return '阵雪';
      case 95:
        return '雷暴';
      case 96:
      case 99:
        return '雷暴加冰雹';
      default:
        return '未知';
    }
  }

  static String _getWeatherIcon(int code) {
    switch (code) {
      case 0:
        return '☀️';
      case 1:
      case 2:
      case 3:
        return '⛅';
      case 45:
      case 48:
        return '🌫️';
      case 51:
      case 53:
      case 55:
      case 56:
      case 57:
        return '🌧️';
      case 61:
      case 63:
      case 65:
      case 66:
      case 67:
        return '🌧️';
      case 71:
      case 73:
      case 75:
      case 77:
        return '❄️';
      case 80:
      case 81:
      case 82:
        return '🌧️';
      case 85:
      case 86:
        return '🌨️';
      case 95:
      case 96:
      case 99:
        return '⛈️';
      default:
        return '🌤️';
    }
  }

  WeatherData copyWith({
    String? cityName,
    String? country,
    double? temperature,
    double? feelsLike,
    int? humidity,
    double? windSpeed,
    String? weatherCode,
    String? weatherIcon,
    int? aqi,
    List<HourlyForecast>? hourlyForecast,
    List<DailyForecast>? dailyForecast,
    bool? isCurrentLocation,
    DateTime? updateTime,
  }) {
    return WeatherData(
      cityName: cityName ?? this.cityName,
      country: country ?? this.country,
      temperature: temperature ?? this.temperature,
      feelsLike: feelsLike ?? this.feelsLike,
      humidity: humidity ?? this.humidity,
      windSpeed: windSpeed ?? this.windSpeed,
      weatherCode: weatherCode ?? this.weatherCode,
      weatherIcon: weatherIcon ?? this.weatherIcon,
      aqi: aqi ?? this.aqi,
      hourlyForecast: hourlyForecast ?? this.hourlyForecast,
      dailyForecast: dailyForecast ?? this.dailyForecast,
      isCurrentLocation: isCurrentLocation ?? this.isCurrentLocation,
      updateTime: updateTime ?? this.updateTime,
    );
  }
}

class HourlyForecast {
  final DateTime time;
  final double temperature;
  final String weatherCode;
  final String weatherIcon;

  HourlyForecast({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    required this.weatherIcon,
  });
}

class DailyForecast {
  final DateTime date;
  final double maxTemperature;
  final double minTemperature;
  final String weatherCode;
  final String weatherIcon;

  DailyForecast({
    required this.date,
    required this.maxTemperature,
    required this.minTemperature,
    required this.weatherCode,
    required this.weatherIcon,
  });
}

/// 天气服务 - 使用 Open-Meteo 免费API
class WeatherService {
  static WeatherService get instance => _instance ??= WeatherService._();
  static WeatherService? _instance;

  WeatherService._();

  static const String _baseUrl = 'https://fmdhjgnyilcoaifcbabh.supabase.co/functions/v1/weather-proxy';
  static const String _geoUrl = 'https://geocoding-api.open-meteo.com/v1';

  /// 获取当前位置天气
  Future<WeatherData?> getCurrentLocationWeather() async {
    try {
      // 获取位置
      final position = await _getCurrentPosition();
      if (position == null) return null;

      // 获取城市名称
      final locationInfo = await _getLocationName(
        position.latitude,
        position.longitude,
      );

      // 获取天气数据
      return await _getWeatherByCoordinates(
        position.latitude,
        position.longitude,
        locationInfo['city'] ?? '未知',
        locationInfo['country'] ?? '',
        isCurrentLocation: true,
      );
    } catch (e) {
      return null;
    }
  }

  /// 根据城市名称搜索天气
  Future<WeatherData?> getWeatherByCity(String cityName) async {
    try {
      // 搜索城市坐标
      final locationInfo = await _searchCity(cityName);
      if (locationInfo == null) return null;

      return await _getWeatherByCoordinates(
        locationInfo['latitude'],
        locationInfo['longitude'],
        locationInfo['name'] ?? cityName,
        locationInfo['country'] ?? '',
        isCurrentLocation: false,
      );
    } catch (e) {
      return null;
    }
  }

  /// 获取当前位置
  Future<Position?> _getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return null;
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 10),
      ),
    );
  }

  /// 获取位置名称（反向地理编码）
  Future<Map<String, String>> _getLocationName(double lat, double lon) async {
    try {
      final url = Uri.parse(
        '$_geoUrl/search?name=current&count=1&latitude=$lat&longitude=$lon&format=json',
      );
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final results = data['results'] as List?;
        if (results != null && results.isNotEmpty) {
          return {
            'city': results[0]['name'] ?? '未知',
            'country': results[0]['country'] ?? '',
          };
        }
      }
    } catch (e) {
      // 忽略错误
    }
    return {'city': '未知', 'country': ''};
  }

  /// 搜索城市
  Future<Map<String, dynamic>?> _searchCity(String cityName) async {
    try {
      final url = Uri.parse(
        '$_geoUrl/search?name=${Uri.encodeComponent(cityName)}&count=1&language=zh&format=json',
      );
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final results = data['results'] as List?;
        if (results != null && results.isNotEmpty) {
          return {
            'name': results[0]['name'] ?? cityName,
            'country': results[0]['country'] ?? '',
            'latitude': results[0]['latitude'],
            'longitude': results[0]['longitude'],
          };
        }
      }
    } catch (e) {
      // 忽略错误
    }
    return null;
  }

  /// 根据坐标获取天气
  Future<WeatherData?> _getWeatherByCoordinates(
    double lat,
    double lon,
    String cityName,
    String country, {
    bool isCurrentLocation = true,
  }) async {
    try {
      final url = Uri.parse(
        '$_baseUrl?latitude=$lat&longitude=$lon'
        '&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m'
        '&hourly=temperature_2m,weather_code'
        '&daily=temperature_2m_max,temperature_2m_min,weather_code'
        '&timezone=auto'
        '&forecast_days=7',
      );

      final response = await http.get(url).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return WeatherData.fromOpenMeteo(
          data,
          data['hourly'] ?? {},
          data['daily'] ?? {},
          cityName,
          country,
          isCurrentLocation: isCurrentLocation,
        );
      }
    } catch (e) {
      // 忽略错误
    }
    return null;
  }

  /// 检查定位权限状态
  Future<LocationPermission> checkLocationPermission() async {
    return await Geolocator.checkPermission();
  }

  /// 请求定位权限
  Future<LocationPermission> requestLocationPermission() async {
    return await Geolocator.requestPermission();
  }

  /// 检查定位服务是否启用
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }
}
