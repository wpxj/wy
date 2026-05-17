
import 'package:get/get.dart';
import '../services/health_data_service.dart';
import '../models/health_data.dart';

/// 全局健康数据控制器 - 管理所有健康数据的响应式状态
class HealthController extends GetxController {
  static HealthController get to => Get.find();

  final HealthDataService _healthService = HealthDataService();
  
  // 响应式健康数据
  final _todayData = Rxn<DailyHealthData>();
  final _isLoading = true.obs;
  final _isInitialized = false.obs;
  
  // 独立的目标 observable 变量，用于实时同步
  final stepsGoalRx = 10000.obs;
  final waterGoalRx = 8.obs;
  final sleepGoalRx = 8.0.obs;
  final caloriesGoalRx = 2000.obs;

  // Getters
  DailyHealthData? get todayData => _todayData.value;
  bool get isLoading => _isLoading.value;
  bool get isInitialized => _isInitialized.value;
  
  // 便捷访问
  int get steps => _todayData.value?.steps ?? 0;
  int get stepsGoal => stepsGoalRx.value;
  int get water => _todayData.value?.water ?? 0;
  int get waterGoal => waterGoalRx.value;
  double get sleepHours => _todayData.value?.sleepHours ?? 0;
  double get sleepGoal => sleepGoalRx.value;
  int get calories => _todayData.value?.calories ?? 0;
  int get heartRate => _todayData.value?.heartRate ?? 0;
  int get caloriesGoal => caloriesGoalRx.value;

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    await _healthService.init();
    _isInitialized.value = true;
    await refreshData();
  }

  /// 刷新今日数据（通用方法，供所有页面调用）
  Future<void> refreshData() async {
    _isLoading.value = true;
    try {
      final data = await _healthService.getTodayData();
      _todayData.value = data;
      // 同步更新独立的目标 Rx 变量
      stepsGoalRx.value = data.stepsGoal;
      waterGoalRx.value = data.waterGoal;
      sleepGoalRx.value = data.sleepGoal;
      caloriesGoalRx.value = data.caloriesGoal;
    } catch (e) {
      // 忽略错误
    } finally {
      _isLoading.value = false;
    }
  }

  /// 更新步数
  Future<void> updateSteps(int steps) async {
    final updated = await _healthService.updateSteps(steps);
    _todayData.value = updated;
  }

  /// 增加饮水
  Future<void> addWater([int cups = 1]) async {
    final updated = await _healthService.addWater(cups);
    _todayData.value = updated;
  }

  /// 减少饮水
  Future<void> reduceWater([int cups = 1]) async {
    final updated = await _healthService.reduceWater(cups);
    _todayData.value = updated;
  }

  /// 更新睡眠
  Future<void> updateSleep(double hours) async {
    final updated = await _healthService.updateSleep(hours);
    _todayData.value = updated;
  }

  /// 更新心率
  Future<void> updateHeartRate(int rate) async {
    final updated = await _healthService.updateHeartRate(rate);
    _todayData.value = updated;
  }

  /// 更新卡路里
  Future<void> updateCalories(int cal) async {
    final updated = await _healthService.updateCalories(cal);
    _todayData.value = updated;
  }
}
