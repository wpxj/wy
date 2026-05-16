import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import '../services/open_meteo_service.dart';

/// 天气控制器
class WeatherController extends GetxController {
  static WeatherController get to => Get.find();

  final OpenMeteoService _weatherService = OpenMeteoService.instance;

  // 天气数据
  final RxDouble temperature = 0.0.obs;
  final RxInt weatherCode = 0.obs;
  final RxString weatherText = '未知'.obs;
  final RxDouble windSpeed = 0.0.obs;
  final RxInt windDirection = 0.obs;
  final RxBool isDay = true.obs;

  // 位置信息
  final RxDouble latitude = 0.0.obs;
  final RxDouble longitude = 0.0.obs;
  final RxString cityName = ''.obs;

  // 加载状态
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;

  // 错误信息
  final RxString errorMessage = ''.obs;
  
  // 定位状态
  final RxBool hasLocation = false.obs;

  // 防抖时间戳
  DateTime? _lastFetchTime;

  /// 获取当前天气数据
  CurrentWeatherData? get currentWeather =>
      temperature.value != 0.0 || weatherCode.value != 0
          ? CurrentWeatherData(
              temperature: temperature.value,
              weatherCode: weatherCode.value,
              weatherText: weatherText.value,
              windSpeed: windSpeed.value,
              windDirection: windDirection.value,
              isDay: isDay.value,
            )
          : null;

  @override
  void onInit() {
    super.onInit();
    initializeWeather();
  }

  /// 初始化天气（首次加载）
  Future<void> initializeWeather() async {
    debugPrint('[WeatherController] 开始初始化天气');

    if (isLoading.value) {
      debugPrint('[WeatherController] 已在加载中，跳过');
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      await fetchWeather();
    } catch (e) {
      debugPrint('[WeatherController] 异常: $e');
      errorMessage.value = '获取天气失败: $e';
    } finally {
      debugPrint('[WeatherController] 初始化完成');
      isLoading.value = false;
    }
  }

  /// 异步获取城市名（静默失败）
  Future<void> _fetchCityName(double lat, double lon) async {
    try {
      final city = await _weatherService.getCityNameFromCoordinates(lat, lon);
      cityName.value = city.isNotEmpty ? city : '未知位置';
      debugPrint('[WeatherController] 城市名获取成功: $city');
    } catch (e) {
      debugPrint('[WeatherController] 获取城市名失败: $e');
      // 静默失败，cityName 保持 '--'
      cityName.value = '--';
    }
  }

  /// 获取天气数据
  Future<void> fetchWeather() async {
    // 防抖检查：如果上次请求在3秒内，跳过
    final now = DateTime.now();
    if (_lastFetchTime != null && now.difference(_lastFetchTime!).inSeconds < 3) {
      debugPrint('[WeatherController] 防抖跳过，上次请求时间: $_lastFetchTime');
      return;
    }
    _lastFetchTime = now;

    // 清除错误信息和定位状态
    errorMessage.value = '';
    hasLocation.value = false;
    
    // 检查定位权限
    final hasPermission = await checkAndRequestLocationPermission();
    if (!hasPermission) {
      errorMessage.value = '无法获取位置，请手动选择城市';
      debugPrint('[WeatherController] 定位权限被拒绝');
      return;
    }
    
    // 获取当前位置
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
      latitude.value = position.latitude;
      longitude.value = position.longitude;
      hasLocation.value = true;
      debugPrint('[WeatherController] 当前位置: ${position.latitude}, ${position.longitude}');
    } catch (e) {
      errorMessage.value = '无法获取位置，请手动选择城市';
      debugPrint('[WeatherController] 获取位置失败: $e');
      return;
    }
    
    // 调用 Open-Meteo API
    try {
      final weatherData = await _weatherService.getCurrentWeather(
        latitude.value,
        longitude.value,
      );

      temperature.value = (weatherData['temperature'] ?? 0).toDouble();
      weatherCode.value = (weatherData['weathercode'] ?? 0).toInt();
      weatherText.value = OpenMeteoService.weatherCodeToText(weatherCode.value);
      windSpeed.value = (weatherData['windspeed'] ?? 0).toDouble();
      windDirection.value = (weatherData['winddirection'] ?? 0).toInt();
      isDay.value = (weatherData['is_day'] ?? 1) == 1;

      // 异步获取城市名（不阻塞主流程）
      _fetchCityName(latitude.value, longitude.value);

      debugPrint('[WeatherController] 天气获取成功: ${temperature.value}°C, ${weatherText.value}');
    } catch (e) {
      debugPrint('[WeatherController] API 请求失败: $e');
      errorMessage.value = '获取天气失败: $e';
      rethrow;
    }
  }

  /// 更新位置并获取天气（用于城市选择）
  Future<void> updateLocation(double lat, double lon) async {
    debugPrint('[WeatherController] 更新位置: $lat, $lon');
    
    isLoading.value = true;
    errorMessage.value = '';
    hasLocation.value = true;
    
    try {
      latitude.value = lat;
      longitude.value = lon;
      
      // 调用 Open-Meteo API
      final weatherData = await _weatherService.getCurrentWeather(lat, lon);

      temperature.value = (weatherData['temperature'] ?? 0).toDouble();
      weatherCode.value = (weatherData['weathercode'] ?? 0).toInt();
      weatherText.value = OpenMeteoService.weatherCodeToText(weatherCode.value);
      windSpeed.value = (weatherData['windspeed'] ?? 0).toDouble();
      windDirection.value = (weatherData['winddirection'] ?? 0).toInt();
      isDay.value = (weatherData['is_day'] ?? 1) == 1;

      // 异步获取城市名（不阻塞主流程）
      _fetchCityName(lat, lon);

      debugPrint('[WeatherController] 天气更新成功: ${temperature.value}°C, ${weatherText.value}');
    } catch (e) {
      debugPrint('[WeatherController] API 请求失败: $e');
      errorMessage.value = '获取天气失败: $e';
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  /// 刷新天气数据
  Future<void> refreshWeather() async {
    if (isRefreshing.value) return;

    isRefreshing.value = true;
    errorMessage.value = '';

    try {
      await fetchWeather();
    } catch (e) {
      errorMessage.value = '刷新天气失败';
    } finally {
      isRefreshing.value = false;
    }
  }

  /// 检查并请求定位权限
  Future<bool> checkAndRequestLocationPermission() async {
    // 先检查定位服务是否启用
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint('[WeatherController] 定位服务未启用');
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      return permission != LocationPermission.denied &&
          permission != LocationPermission.deniedForever;
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint('[WeatherController] 定位权限被永久拒绝');
      return false;
    }

    return true;
  }

  /// 定位服务是否启用
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }
}

/// 当前天气数据模型
class CurrentWeatherData {
  final double temperature;
  final int weatherCode;
  final String weatherText;
  final double windSpeed;
  final int windDirection;
  final bool isDay;

  CurrentWeatherData({
    required this.temperature,
    required this.weatherCode,
    required this.weatherText,
    required this.windSpeed,
    required this.windDirection,
    required this.isDay,
  });

  /// 获取天气 emoji
  String get weatherEmoji => OpenMeteoService.weatherCodeToEmoji(weatherCode);
}
