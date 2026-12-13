import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Apple Music 风格动效工具集。

/// iOS 弹簧曲线：用于页面/面板/歌词滚动，模拟 UIKit spring damping。
class IOSSpringCurve extends Curve {
  final double damping;
  final double stiffness;
  const IOSSpringCurve({this.damping = 0.82, this.stiffness = 210});

  @override
  double transform(double t) {
    // 欠阻尼弹簧近似：末端轻微回弹后收敛到 1
    if (t >= 1) return 1;
    final w = stiffness / 100.0;
    final decay = math.exp(-w * t);
    return 1 - (damping * decay) * (1.0 - t);
  }
}

/// 按压弹性缩放：模仿 iOS 按钮高亮回弹。
class PressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale; // 按下缩放比例，如 0.94
  const PressScale({
    Key? key,
    required this.child,
    this.onTap,
    this.scale = 0.94,
  }) : super(key: key);

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 260));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) => _ctrl.reverse(),
      onTapCancel: () => _ctrl.reverse(),
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, child) => Transform.scale(
          scale: 1 - (1 - widget.scale) * _ctrl.value,
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

/// 弹性滑入转场：从底部上滑 + 轻微缩放 + 圆角收放（Apple Music 播放页风格）。
class AppleSheetRoute<T> extends PageRoute<T> {
  final WidgetBuilder builder;
  AppleSheetRoute({required this.builder, super.settings});

  @override
  Color? get barrierColor => Colors.black54;

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => '关闭';

  @override
  bool get maintainState => true;

  @override
  bool get opaque => false;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 520);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    return builder(context);
  }

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    final curve = CurvedAnimation(parent: animation, curve: const IOSSpringCurve(damping: 0.8, stiffness: 220));
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(curve),
      child: ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28 * (1 - animation.value)),
          topRight: Radius.circular(28 * (1 - animation.value)),
        ),
        child: child,
      ),
    );
  }
}

/// 数字/图标切换的弹性淡入。
class AppleFadeSwap extends StatefulWidget {
  final Widget child;
  const AppleFadeSwap({Key? key, required this.child}) : super(key: key);

  @override
  State<AppleFadeSwap> createState() => _AppleFadeSwapState();
}

class _AppleFadeSwapState extends State<AppleFadeSwap>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
    _ctrl.forward();
  }

  @override
  void didUpdateWidget(AppleFadeSwap old) {
    super.didUpdateWidget(old);
    _ctrl.forward(from: 0);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
      child: ScaleTransition(
        scale: Tween(begin: 0.96, end: 1.0).animate(
          CurvedAnimation(parent: _ctrl, curve: const IOSSpringCurve()),
        ),
        child: widget.child,
      ),
    );
  }
}
