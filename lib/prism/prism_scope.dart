import 'package:PiliPlus/prism/prism_glass_policy.dart';
import 'package:PiliPlus/prism/prism_theme.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Theme;
import 'package:prism_ui/prism_ui.dart' as prism;

/// 挂在 MaterialApp.builder 里的 prism 桥接层。
///
/// 打开「FlClash 风格外观」时补齐 prism 组件依赖的 Scope（ViewScope / MeasureScope /
/// ListTextScope / LiquidGlassScope + Host），并把 Material 配色单向派生给 prism。
/// 关掉开关时原样返回，不产生任何额外 widget 与开销。
class PrismScope extends StatelessWidget {
  const PrismScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // 全量 prism 化后：页面组件已经是 prism，主题必须常驻，
    // 否则关掉「FlClash 风格外观」会直接抛 prism Theme 找不到。
    // 这个开关现在只控制玻璃质感档位（PrismGlassPolicy）。
    final materialScheme = Theme.of(context).colorScheme;
    final size = MediaQuery.sizeOf(context);
    final textScaler = MediaQuery.textScalerOf(context);
    // prism 用 Measure 预量文字高度；这里按 PiliNara 自己的 textScaler 折算成它的文字因子。
    final factor = textScaler.scale(14) / 14;
    return prism.Theme(
      data: PrismThemeBridge.of(materialScheme),
      child: prism.ViewScope(
        size: size,
        isMobile: size.width < 600,
        child: prism.MeasureScope(
          measure: prism.Measure.of(context, factor),
          child: prism.ListTextScope(
            scale: prism.ListTextScale.regular,
            child: ValueListenableBuilder<PrismGlassState>(
              valueListenable: PrismGlassPolicy.instance.state,
              builder: (context, glass, child) => prism.LiquidGlassScope(
                enabled: glass.enabled,
                quality: glass.ultra
                    ? prism.LiquidGlassQuality.ultra
                    : prism.LiquidGlassQuality.standard,
                child: prism.LiquidGlassHost(
                  enabled: glass.enabled,
                  child: child!,
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
