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
    this.borderRadius,
    this.border = true,
  });

  final Widget child;
  final double radius;

  /// [prism] B3.6：圆角覆盖（默认按 [radius] 四角同圆）。
  /// 底部 Sheet 面板由外层超级椭圆裁角，自己不再重复裁切。
  final BorderRadius? borderRadius;

  /// [prism] B3.6：玻璃关闭时要不要画描边；Sheet 面板不需要额外描边。
  final bool border;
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
    final shape = borderRadius ?? BorderRadius.circular(radius);
    return ValueListenableBuilder<PrismGlassState>(
      valueListenable: PrismGlassPolicy.instance.state,
      builder: (context, glass, _) {
        final content = padding == null
            ? child
            : Padding(padding: padding!, child: child);
        if (!glass.enabled) {
          return ClipRRect(
            borderRadius: shape,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: fill ?? cs.surfaceContainerHigh.withValues(alpha: 0.94),
                borderRadius: shape,
                border: border
                    ? Border.all(
                        color: cs.outlineVariant.withValues(alpha: 0.5),
                      )
                    : null,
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
        // [prism] B3.5：LiquidGlass 只画玻璃底，不剪子级；页面滚动时内容
        // 会从圆角/边缘溢出去（评论区滚一下就“出边”），这里按同半径剪掉。
        return prism.LiquidGlass(
          style: style,
          borderRadius: shape,
          child: ClipRRect(borderRadius: shape, child: content),
        );
      },
    );
  }
}

/// [prism] B3.2：二级页面内容区的磨砂玻璃壳。
///
/// 把走 `SimpleScaffold` 的整页 body 收进一张 prism 列表组同款的磨砂面板
/// （blur + tint + rim），让「空降助手 / 历史 / 收藏 …」这些还在用 Material 列表的
/// 二级界面也有和首页 / 设置页一致的玻璃质感。玻璃总开关关掉时 [PrismFrosted]
/// 自动退化回素色圆角，不参与捕获。
class PrismGlassBody extends StatelessWidget {
  const PrismGlassBody({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.fromLTRB(10, 0, 10, 10),
    this.radius = 28,
  });

  final Widget child;
  final EdgeInsetsGeometry margin;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: PrismFrosted(
        radius: radius,
        // 透明 Material：页内 ListTile / InkWell 的水波纹照常画在玻璃之上。
        child: Material(type: MaterialType.transparency, child: child),
      ),
    );
  }
}
