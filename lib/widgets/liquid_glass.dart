import 'package:flutter/material.dart';
import 'dart:ui';

/// iOS 26 风格液态玻璃材质：背景折射模糊 + 双层高光描边 + 顶部高光 + 内阴影。
/// 可包裹任意 child，用于迷你播放器、播放控制条、面板、胶囊按钮。
class LiquidGlass extends StatelessWidget {
  final Widget child;
  final double blur;
  final double opacity;
  final Color tint;
  final BorderRadius borderRadius;
  final double borderWidth;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;

  const LiquidGlass({
    Key? key,
    required this.child,
    this.blur = 22,
    this.opacity = 0.14,
    this.tint = Colors.white,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.borderWidth = 1.2,
    this.padding,
    this.width,
    this.height,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(borderRadius: borderRadius),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              // 主体玻璃层
              color: tint.withOpacity(opacity),
              // 边缘高光：顶部亮、底部暗，模拟折射
              border: Border.all(color: Colors.white.withOpacity(0.22), width: borderWidth),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.18), blurRadius: 24, offset: const Offset(0, 8)),
                BoxShadow(color: Colors.white.withOpacity(0.06), blurRadius: 2, offset: const Offset(0, -1)),
              ],
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(0.16),
                  Colors.white.withOpacity(0.03),
                  Colors.black.withOpacity(0.06),
                ],
                stops: const [0, 0.45, 1],
              ),
            ),
            child: Stack(
              children: [
                // 顶部细高光线（液态玻璃的折射亮边）
                Positioned(
                  left: 18, right: 18, top: 0,
                  child: Container(height: 1, color: Colors.white.withOpacity(0.30)),
                ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 液态玻璃胶囊按钮（带按压弹性反馈在外部 PressScale 里做）。
class LiquidPill extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final double size;
  const LiquidPill({
    Key? key,
    required this.icon,
    required this.color,
    this.onTap,
    this.size = 44,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LiquidGlass(
      width: size,
      height: size,
      borderRadius: BorderRadius.circular(size / 2),
      opacity: 0.12,
      child: Center(child: Icon(icon, color: color, size: size * 0.45)),
    );
  }
}
