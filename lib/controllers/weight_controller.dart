import 'package:get/get.dart';
import '../models/weight_data.dart';
import '../services/weight_data_service.dart';
import 'user_controller.dart';

/// 体重数据控制器 - 管理体重数据的响应式状态
class WeightController extends GetxController {
  static WeightController get to => Get.find();

  final WeightDataService _weightService = WeightDataService();

  // 响应式体重数据
  final _currentWeight = 0.0.obs;
  final _currentHeight = Rxn<double>();
  final _weightGoal = Rxn<WeightGoal>();
  final _historyRecords = <WeightRecord>[].obs;
  final _isLoading = true.obs;

  // Getters
  double get currentWeight => _currentWeight.value;
  double? get currentHeight => _currentHeight.value;
  WeightGoal? get weightGoal => _weightGoal.value;
  List<WeightRecord> get historyRecords => _historyRecords;
  bool get isLoading => _isLoading.value;

  /// 计算当前BMI
  double? get currentBmi {
    if (_currentWeight.value <= 0 || _currentHeight.value == null || _currentHeight.value! <= 0) {
      return null;
    }
    final heightInMeter = _currentHeight.value! / 100;
    return _currentWeight.value / (heightInMeter * heightInMeter);
  }

  /// BMI分类
  String get bmiCategory {
    final bmi = currentBmi;
    if (bmi == null) return '未知';
    if (bmi < 18.5) return '偏瘦';
    if (bmi < 24) return '正常';
    if (bmi < 28) return '偏胖';
    return '肥胖';
  }

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    _isLoading.value = true;
    try {
      await _weightService.init();
      await _loadUserHeight();
      await refreshData();
    } finally {
      _isLoading.value = false;
    }
  }

  /// 加载用户身高
  Future<void> _loadUserHeight() async {
    try {
      final userController = Get.find<UserController>();
      final height = userController.height;
      if (height != null && height > 0) {
        _currentHeight.value = height;
      }
    } catch (e) {
      // 用户控制器可能还没初始化
    }
  }

  /// 刷新体重数据
  Future<void> refreshData() async {
    try {
      // 获取最新体重
      final latest = await _weightService.getLatestRecord();
      if (latest != null) {
        _currentWeight.value = latest.weight;
        if (latest.height != null) {
          _currentHeight.value = latest.height;
        }
      }

      // 获取体重目标
      final goal = await _weightService.getWeightGoal();
      _weightGoal.value = goal;

      // 获取历史记录
      final history = await _weightService.getHistoryRecords(days: 30);
      _historyRecords.assignAll(history);
    } catch (e) {
      // 忽略错误
    }
  }

  /// 更新体重
  Future<void> updateWeight(double weight, {String? note}) async {
    try {
      final record = await _weightService.updateWeight(
        weight,
        height: _currentHeight.value,
        note: note,
      );
      _currentWeight.value = record.weight;

      // 如果有目标，更新目标中的当前体重
      if (_weightGoal.value != null) {
        _weightGoal.value = _weightGoal.value!.copyWith(
          currentWeight: weight,
        );
        await _weightService.saveWeightGoal(_weightGoal.value!);
      }

      // 刷新历史记录
      await refreshData();
    } catch (e) {
      Get.snackbar('错误', '保存体重失败');
    }
  }

  /// 设置体重目标
  Future<void> setWeightGoal(double targetWeight) async {
    try {
      final goal = await _weightService.setWeightGoal(
        targetWeight,
        _currentWeight.value > 0 ? _currentWeight.value : targetWeight,
      );
      _weightGoal.value = goal;
    } catch (e) {
      Get.snackbar('错误', '设置目标失败');
    }
  }

  /// 更新身高
  Future<void> updateHeight(double height) async {
    _currentHeight.value = height;
  }

  /// 获取体重趋势（近7天）
  List<Map<String, dynamic>> getWeightTrend() {
    final now = DateTime.now();
    final List<Map<String, dynamic>> trend = [];

    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateKey = '${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}';

      // 查找对应日期的记录
      final record = _historyRecords.firstWhereOrNull((r) {
        final rKey = '${r.date.year}${r.date.month.toString().padLeft(2, '0')}${r.date.day.toString().padLeft(2, '0')}';
        return rKey == dateKey;
      });

      if (record != null) {
        trend.add({
          'date': record.date,
          'weight': record.weight,
        });
      }
    }

    return trend;
  }

  /// 获取周统计信息
  Future<Map<String, dynamic>> getWeeklyStats() async {
    return await _weightService.getWeeklyStats();
  }

  /// 删除体重记录
  Future<void> deleteRecord(DateTime date) async {
    await _weightService.deleteRecord(date);
    await refreshData();
  }
}
