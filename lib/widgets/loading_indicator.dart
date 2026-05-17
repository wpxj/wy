import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// 自定义加载指示器 - 旋转叶片设计
/// 
/// 替代默认的 CircularProgressIndicator，使用绿色渐变的叶片图标，
/// 持续旋转动画，大小为 40px。
class LoadingIndicator extends StatelessWidget {
  /// 叶片颜色，默认为浅绿到深绿的线性渐变
  final Gradient? gradient;

  /// 大小，默认为 40px
  final double size;

  /// 动画持续时间（完整旋转一圈），默认为 1 秒
  final Duration duration;

  /// 是否显示背景圆环，默认为 false
  final bool showBackground;

  const LoadingIndicator({
    super.key,
    this.gradient,
    this.size = 40,
    this.duration = const Duration(seconds: 1),
    this.showBackground = false,
  });

  /// 默认的绿色渐变
  static Gradient get defaultGradient => const LinearGradient(
        colors: [
          Color(0xFF4CAF50), // 浅绿
          Color(0xFF81C784), // 中绿
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  @override
  Widget build(BuildContext context) {
    final effectiveGradient = gradient ?? defaultGradient;

    Widget leaf = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: effectiveGradient,
        shape: BoxShape.circle,
        boxShadow: showBackground
            ? [
                BoxShadow(
                  color: Colors.green.withValues(alpha: 51), // 0.2 * 255 ≈ 51
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Center(
        child: Icon(
          Icons.eco,
          size: size * 0.6,
          color: Colors.white,
        ),
      ),
    );

    // 应用旋转动画
    return leaf
        .animate(
          onPlay: (controller) => controller.repeat(),
        )
        .rotate(
          duration: duration,
          curve: Curves.linear,
        );
  }
}