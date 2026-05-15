import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// 生物识别认证服务
class BiometricService {
  static BiometricService? _instance;
  static BiometricService get instance => _instance ??= BiometricService._();

  BiometricService._();

  final LocalAuthentication _localAuth = LocalAuthentication();

  /// 检查设备是否支持生物识别
  Future<bool> isDeviceSupported() async {
    try {
      return await _localAuth.isDeviceSupported();
    } on PlatformException {
      return false;
    }
  }

  /// 检查是否可以检测到生物识别方式
  Future<bool> canCheckBiometrics() async {
    try {
      return await _localAuth.canCheckBiometrics;
    } on PlatformException {
      return false;
    }
  }

  /// 获取可用的生物识别方式
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } on PlatformException {
      return [];
    }
  }

  /// 执行生物识别认证
  Future<bool> authenticate({
    String reason = '请使用指纹或面容进行身份验证',
  }) async {
    try {
      final isAvailable = await canCheckBiometrics();
      final isSupported = await isDeviceSupported();
      
      if (!isAvailable || !isSupported) {
        return false;
      }

      return await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );
    } on PlatformException {
      return false;
    }
  }

  /// 获取生物识别类型名称
  Future<String> getBiometricTypeName() async {
    final biometrics = await getAvailableBiometrics();
    if (biometrics.contains(BiometricType.face)) {
      return '面容ID';
    } else if (biometrics.contains(BiometricType.fingerprint)) {
      return '指纹';
    } else if (biometrics.contains(BiometricType.iris)) {
      return '虹膜';
    }
    return '生物识别';
  }
}
