import 'package:get/get.dart';
import '../services/doubao_service.dart';
import '../services/deepseek_service.dart';
import '../services/settings_service.dart';

/// AI状态控制器 - 全局共享AI配置状态
class AIStatusController extends GetxController {
  static AIStatusController get to => Get.find();

  final DoubaoService _doubaoService = DoubaoService.instance;
  final DeepSeekService _deepSeekService = DeepSeekService.instance;
  final SettingsService _settingsService = SettingsService.instance;

  // AI可用状态
  final RxBool doubaoAvailable = false.obs;
  final RxBool deepseekAvailable = false.obs;

  // 余额不足状态
  final RxBool doubaoBalanceInsufficient = false.obs;
  final RxBool deepseekBalanceInsufficient = false.obs;

  // 加载状态
  final RxBool isChecking = false.obs;

  @override
  void onInit() {
    super.onInit();
    checkAllAIStatus();
  }

  /// 刷新所有AI状态
  Future<void> checkAllAIStatus() async {
    await _settingsService.init();
    await _checkDoubaoStatus();
    await _checkDeepseekStatus();
  }

  Future<void> _checkDoubaoStatus() async {
    final doubaoConfigured = _doubaoService.isConfigured;
    final allowDoubao = _settingsService.allowDoubaoAI;

    if (!allowDoubao || !doubaoConfigured) {
      doubaoAvailable.value = false;
      doubaoBalanceInsufficient.value = false;
      return;
    }

    // 检查余额
    isChecking.value = true;
    try {
      final hasBalance = await _doubaoService.checkBalance();
      doubaoBalanceInsufficient.value = !hasBalance;
      doubaoAvailable.value = hasBalance;
    } catch (e) {
      doubaoBalanceInsufficient.value = true;
      doubaoAvailable.value = false;
    } finally {
      isChecking.value = false;
    }
  }

  Future<void> _checkDeepseekStatus() async {
    final deepseekConfigured = _deepSeekService.isConfigured;
    final allowDeepseek = _settingsService.allowDeepSeekAI;

    if (!allowDeepseek || !deepseekConfigured) {
      deepseekAvailable.value = false;
      deepseekBalanceInsufficient.value = false;
      return;
    }

    // 检查余额
    try {
      final hasBalance = await _deepSeekService.checkBalance();
      deepseekBalanceInsufficient.value = !hasBalance;
      deepseekAvailable.value = hasBalance;
    } catch (e) {
      deepseekBalanceInsufficient.value = true;
      deepseekAvailable.value = false;
    }
  }

  /// 重新检测豆包AI余额
  Future<bool> checkDoubaoBalance() async {
    try {
      final hasBalance = await _doubaoService.checkBalance();
      doubaoBalanceInsufficient.value = !hasBalance;
      doubaoAvailable.value = hasBalance;
      return hasBalance;
    } catch (e) {
      doubaoBalanceInsufficient.value = true;
      doubaoAvailable.value = false;
      return false;
    }
  }

  /// 重新检测DeepSeek余额
  Future<bool> checkDeepseekBalance() async {
    try {
      final hasBalance = await _deepSeekService.checkBalance();
      deepseekBalanceInsufficient.value = !hasBalance;
      deepseekAvailable.value = hasBalance;
      return hasBalance;
    } catch (e) {
      deepseekBalanceInsufficient.value = true;
      deepseekAvailable.value = false;
      return false;
    }
  }

  /// 从隐私设置页面调用，刷新状态
  Future<void> refreshFromSettings() async {
    await checkAllAIStatus();
  }
}
