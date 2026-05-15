import 'health_data_service.dart';
import 'weight_data_service.dart';
import 'health_remote_service.dart';
import 'weight_remote_service.dart';
import '../models/health_data.dart';
import '../models/weight_data.dart';

/// 数据同步服务 - 管理本地与远程数据的同步
class DataSyncService {
  static DataSyncService? _instance;
  static DataSyncService get instance => _instance ??= DataSyncService._();

  DataSyncService._();

  final HealthDataService _localHealthService = HealthDataService();
  final WeightDataService _localWeightService = WeightDataService();
  final HealthRemoteService _remoteHealthService = HealthRemoteService();
  final WeightRemoteService _remoteWeightService = WeightRemoteService();

  bool _isInitialized = false;

  /// 初始化
  Future<void> init() async {
    if (_isInitialized) return;

    await _localHealthService.init();
    await _localWeightService.init();
    _isInitialized = true;
  }

  /// 同步健康数据到远程
  Future<void> syncHealthDataToRemote() async {
    await init();

    final localData = await _localHealthService.getTodayData();
    await _remoteHealthService.saveHealthRecord(
      steps: localData.steps,
      stepsGoal: localData.stepsGoal,
      water: localData.water,
      waterGoal: localData.waterGoal,
      sleepHours: localData.sleepHours,
      sleepGoal: localData.sleepGoal,
      heartRate: localData.heartRate,
      calories: localData.calories,
      caloriesGoal: localData.caloriesGoal,
    );
  }

  /// 从远程同步健康数据到本地
  Future<void> syncHealthDataFromRemote() async {
    await init();

    final remoteData = await _remoteHealthService.getTodayHealthRecord();
    if (remoteData != null) {
      final localData = DailyHealthData(
        date: DateTime.parse(remoteData['record_date']),
        steps: remoteData['steps'] ?? 0,
        stepsGoal: remoteData['steps_goal'] ?? 10000,
        water: remoteData['water'] ?? 0,
        waterGoal: remoteData['water_goal'] ?? 8,
        sleepHours: (remoteData['sleep_hours'] ?? 0).toDouble(),
        sleepGoal: (remoteData['sleep_goal'] ?? 8).toDouble(),
        heartRate: remoteData['heart_rate'] ?? 0,
        calories: remoteData['calories'] ?? 0,
        caloriesGoal: remoteData['calories_goal'] ?? 2000,
      );
      await _localHealthService.saveTodayData(localData);
    }
  }

  /// 同步体重数据到远程
  Future<void> syncWeightDataToRemote() async {
    await init();

    final localData = await _localWeightService.getTodayWeight();
    await _remoteWeightService.saveWeightRecord(
      weight: localData.weight,
      height: localData.height,
      bodyFat: localData.bodyFat,
      note: localData.note,
    );
  }

  /// 从远程同步体重数据到本地
  Future<void> syncWeightDataFromRemote() async {
    await init();

    final remoteData = await _remoteWeightService.getTodayWeightRecord();
    if (remoteData != null) {
      final localData = WeightRecord(
        date: DateTime.parse(remoteData['record_date']),
        weight: (remoteData['weight'] ?? 0).toDouble(),
        height: remoteData['height']?.toDouble(),
        bodyFat: remoteData['body_fat']?.toDouble(),
        note: remoteData['note'],
      );
      await _localWeightService.saveWeightRecord(localData);
    }
  }

  /// 双向同步（优先使用远程数据更新本地）
  Future<void> syncAll() async {
    await syncHealthDataFromRemote();
    await syncWeightDataFromRemote();
  }

  /// 完整上传（使用本地数据覆盖远程）
  Future<void> uploadAll() async {
    await syncHealthDataToRemote();
    await syncWeightDataToRemote();
  }

  /// 获取同步状态
  Future<Map<String, bool>> getSyncStatus() async {
    await init();

    final localHealth = await _localHealthService.getTodayData();
    final remoteHealth = await _remoteHealthService.getTodayHealthRecord();

    final localWeight = await _localWeightService.getTodayWeight();
    final remoteWeight = await _remoteWeightService.getTodayWeightRecord();

    return {
      'healthSynced': remoteHealth != null,
      'healthMatch': remoteHealth != null &&
          remoteHealth['steps'] == localHealth.steps &&
          remoteHealth['water'] == localHealth.water,
      'weightSynced': remoteWeight != null,
      'weightMatch': remoteWeight != null &&
          (remoteWeight['weight'] - localWeight.weight).abs() < 0.1,
    };
  }
}
