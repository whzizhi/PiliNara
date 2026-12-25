import 'dart:ui' as ui;

import 'package:PiliPlus/prism/prism_glass_policy.dart';
import 'package:material_ui/material_ui.dart';

/// FlClash / iOS 式磨砂玻璃容器：BackdropFilter 模糊 + 半透明着色 + 发丝描边。
///
/// prism_ui 自己的 LiquidGlass 只负责 Dock / 按钮 / 对话框等组件；
/// 搜索胶囊、搜索框这类自绘容器套这个 [PrismFrosted] 就能拿到同样的磨砂观感。
/// 玻璃档位为「省电」或应用退后台时退化成普通半透明纯色，不跑模糊。
class PrismFrosted extends StatelessWidget {
  const PrismFrosted({
    super.key,
    required this.child,
    this.radius = 22,
    this.padding,
    this.fill,
    this.border,
    this.blur = 22,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final Color? fill;
  final Color? border;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ValueListenableBuilder<PrismGlassState>(
      valueListenable: PrismGlassPolicy.instance.state,
      builder: (context, glass, _) {
        final r = BorderRadius.circular(radius);
        Widget content = DecoratedBox(
          decoration: BoxDecoration(
            color:
                fill ??
                cs.surfaceContainerHigh.withValues(
                  alpha: glass.enabled ? 0.58 : 0.94,
                ),
            borderRadius: r,
            border: Border.all(
              color: border ?? cs.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: padding == null ? child : Padding(padding: padding!, child: child),
        );
        if (glass.enabled) {
          content = BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
            child: content,
          );
        }
        return ClipRRect(borderRadius: r, child: content);
      },
    );
  }
}
