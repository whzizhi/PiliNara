import 'package:PiliPlus/prism/prism_glass_policy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

/// FlClash 同款液态玻璃容器（落在 prism 的 LiquidGlass 面板上）。
///
/// 和 prism 自己的 Dock / 按钮 / 对话框共用同一个 `LiquidGlassHost`：
/// Impeller 下走着色器（折射 + 色散 + 高光），兜底环境自动降级成磨砂。
/// 玻璃关掉时退化成不透明纯色圆角，不参与任何捕获与模糊。
class PrismFrosted extends StatelessWidget {
  const PrismFrosted({
    super.key,
    required this.child,
    this.radius = 22,
    this.padding,
    this.fill,
    this.pill = false,
    this.blur = 12,
    this.rim = 0.28,
    this.hairline = 0.25,
    this.refraction = 24,
    this.bevel = 12,
    this.tintAlpha = 0.62,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final Color? fill;

  /// 胶囊形（搜索框/搜索胶囊等）：用 prism 的 pill 玻璃样式（带 haze）。
  final bool pill;

  /// 霜化强度（dp）。
  final double blur;

  /// [prism] B3.1：以下四项可调，供「浮层面板」用无亮边档（rim / hairline 置 0）。
  /// 磨砂只靠 blur + tint，边缘不画高光，避免弹出首帧边缘亮一下。
  final double rim;
  final double hairline;
  final double refraction;
  final double bevel;
  final double tintAlpha;

  @override
  Widget build(BuildContext context) {
    final cs = prism.Theme.of(context).colorScheme;
    return ValueListenableBuilder<PrismGlassState>(
      valueListenable: PrismGlassPolicy.instance.state,
      builder: (context, glass, _) {
        final content = padding == null
            ? child
            : Padding(padding: padding!, child: child);
        if (!glass.enabled) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: fill ?? cs.surfaceContainerHigh.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(
                  color: cs.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: content,
            ),
          );
        }
        final style = pill
            ? prism.LiquidGlassStyle.pill(cs)
            : prism.LiquidGlassStyle(
                tint: (fill ?? cs.surfaceContainerHigh).withValues(
                  alpha: tintAlpha,
                ),
                blur: blur,
                saturation: 2.0,
                refraction: refraction,
                bevel: bevel,
                rim: rim,
                rimWidth: 1.2,
                rimTail: 0.17,
                rimFocus: 1,
                rimAdded: 0.38,
                hairline: hairline,
                hairlineSide: 0.75,
              );
        return prism.LiquidGlass(
          style: style,
          borderRadius: BorderRadius.circular(radius),
          child: content,
        );
      },
    );
  }
}
