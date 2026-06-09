import 'dart:convert';
import 'package:http/http.dart' as http;

/// Open-Meteo 天气服务
/// API 文档: https://open-meteo.com/en/docs
class OpenMeteoService {
  static final OpenMeteoService _instance = OpenMeteoService._internal();
  static OpenMeteoService get instance => _instance;

  OpenMeteoService._internal();

  /// API 基础地址
  static const String _baseUrl = 'https://fmdhjgnyilcoaifcbabh.supabase.co/functions/v1/weather-proxy';
  
  /// 地理编码 API 地址（正向搜索）
  static const String _geocodingBaseUrl = 'https://geocoding-api.open-meteo.com/v1/search';
  /// Nominatim 反向地理编码 API 地址
  static const String _nominatimBaseUrl = 'https://nominatim.openstreetmap.org/reverse';

  /// 获取当前天气
  ///
  /// [latitude] 纬度
  /// [longitude] 经度
  ///
  /// 返回包含当前天气数据的 Map，包含:
  /// - temperature (温度)
  /// - windspeed (风速)
  /// - winddirection (风向)
  /// - weathercode (天气代码)
  /// - is_day (是否白天)
  /// - time (时间)
  Future<Map<String, dynamic>> getCurrentWeather(
    double latitude,
    double longitude,
  ) async {
    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current_weather': 'true',
        'timezone': 'auto',
      },
    );

    http.Response response;
    try {
      response = await http.get(uri).timeout(const Duration(seconds: 10));
    } on http.ClientException {
      response = await http.get(uri).timeout(const Duration(seconds: 10));
    }

    try {
      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['current_weather'] != null) {
          return Map<String, dynamic>.from(data['current_weather']);
        } else {
          throw OpenMeteoException('返回数据格式错误，缺少 current_weather 字段');
        }
      } else {
        throw OpenMeteoException(
          '请求失败，状态码: ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }
    } on http.ClientException catch (e) {
      throw OpenMeteoException('网络请求失败: ${e.message}');
    } catch (e) {
      if (e is OpenMeteoException) rethrow;
      throw OpenMeteoException('解析天气数据失败: $e');
    }
  }

  /// 将 WMO 天气代码转换为中文描述
  ///
  /// WMO 天气代码参考: https://open-meteo.com/en/docs (Weather codes section)
  ///
  /// [code] WMO 天气代码
  ///
  /// 返回中文天气描述
  static String weatherCodeToText(int code) {
    switch (code) {
      case 0:
        return '晴天';
      case 1:
        return '少云';
      case 2:
        return '多云';
      case 3:
        return '阴天';
      case 45:
      case 48:
        return '雾';
      case 51:
      case 53:
      case 55:
        return '小雨';
      case 61:
      case 63:
      case 65:
        return '雨';
      case 71:
      case 73:
      case 75:
        return '雪';
      case 77:
        return '冰粒';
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
        return '雷暴伴冰雹';
      default:
        return '未知';
    }
  }

  /// 将天气代码转换为 emoji 图标
  static String weatherCodeToEmoji(int code) {
    switch (code) {
      case 0:
        return '☀️';   // 晴天
      case 1:
        return '🌤️';  // 少云
      case 2:
        return '⛅';   // 多云
      case 3:
        return '☁️';   // 阴天
      case 45:
      case 48:
        return '🌫️';  // 雾
      case 51:
      case 53:
      case 55:
        return '🌧️';  // 小雨
      case 61:
      case 63:
      case 65:
        return '🌧️';   // 雨
      case 71:
      case 73:
      case 75:
        return '🌨️';   // 雪
      case 77:
        return '🌨️';   // 冰粒
      case 80:
      case 81:
      case 82:
        return '🌦️';   // 阵雨
      case 85:
      case 86:
        return '🌨️';   // 阵雪
      case 95:
        return '⛈️';   // 雷暴
      case 96:
      case 99:
        return '⛈️';   // 雷暴伴冰雹
      default:
        return '❓';   // 未知
    }
  }
  
  /// 搜索城市
  ///
  /// [cityName] 城市名称（中文或英文）
  ///
  /// 返回包含城市信息的列表，每个 Map 包含:
  /// - name (城市名称)
  /// - latitude (纬度)
  /// - longitude (经度)
  /// - country (国家)
  Future<List<Map<String, dynamic>>> searchCity(String cityName) async {
    final uri = Uri.parse(_geocodingBaseUrl).replace(
      queryParameters: {
        'name': cityName,
        'count': '5',
        'language': 'zh',
      },
    );

    http.Response response;
    try {
      response = await http.get(uri).timeout(const Duration(seconds: 10));
    } on http.ClientException {
      response = await http.get(uri).timeout(const Duration(seconds: 10));
    }

    try {
      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['results'] != null) {
          final results = List<Map<String, dynamic>>.from(data['results']);
          return results.map((result) {
            return {
              'name': result['name'] ?? '',
              'latitude': (result['latitude'] ?? 0).toDouble(),
              'longitude': (result['longitude'] ?? 0).toDouble(),
              'country': result['country'] ?? '',
            };
          }).toList();
        } else {
          return [];
        }
      } else {
        throw OpenMeteoException(
          '城市搜索失败，状态码: ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }
    } on http.ClientException catch (e) {
      throw OpenMeteoException('网络请求失败: ${e.message}');
    } catch (e) {
      if (e is OpenMeteoException) rethrow;
      throw OpenMeteoException('解析城市数据失败: $e');
    }
  }

  /// 根据经纬度获取城市名
  ///
  /// [latitude] 纬度
  /// [longitude] 经度
  ///
  /// 返回城市名称（如果可用），否则返回空字符串
  Future<String> getCityNameFromCoordinates(double latitude, double longitude) async {
    final uri = Uri.parse(_nominatimBaseUrl).replace(
      queryParameters: {
        'lat': latitude.toString(),
        'lon': longitude.toString(),
        'format': 'json',
        'accept-language': 'zh',
      },
    );

    http.Response response;
    try {
      response = await http.get(uri, headers: {
        'User-Agent': 'HuangjingHealthApp/1.0',
      }).timeout(const Duration(seconds: 10));
    } on http.ClientException {
      response = await http.get(uri, headers: {
        'User-Agent': 'HuangjingHealthApp/1.0',
      }).timeout(const Duration(seconds: 10));
    }

    try {
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final address = data['address'] ?? {};
        final city = address['city'] ?? address['town'] ?? address['village'] ?? address['county'] ?? '';
        return city.isNotEmpty ? city : (address['state'] ?? '');
      }
      throw Exception('反向地理编码失败: ${response.statusCode}');
    } catch (e) {
      throw Exception('获取城市名失败: $e');
    }
  }
}

/// Open-Meteo 服务异常
class OpenMeteoException implements Exception {
  final String message;
  final int? statusCode;

  OpenMeteoException(this.message, {this.statusCode});

  @override
  String toString() {
    if (statusCode != null) {
      return 'OpenMeteoException: $message (状态码: $statusCode)';
    }
    return 'OpenMeteoException: $message';
  }
}