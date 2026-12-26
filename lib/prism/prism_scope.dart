import 'package:PiliPlus/prism/prism_glass_policy.dart';
import 'package:PiliPlus/prism/prism_theme.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Theme;
import 'package:prism_ui/prism_ui.dart' as prism;

/// 挂在 MaterialApp.builder 里的 prism 桥接层。
///
/// [prism] B2 起单轨：始终补齐 prism 组件依赖的 Scope（ViewScope / MeasureScope /
/// ListTextScope / LiquidGlassScope + Host），并把 Material 配色单向派生给 prism。
/// Pref.flclashStyle 只决定 LiquidGlassScope/Host 是否启用玻璃层（关=纯色圆角兜底），
/// 不再使本组件原样返回。
class PrismScope extends StatelessWidget {
  const PrismScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // [prism] 全量 prism 化后页面组件已经是 prism，主题必须常驻；
    // Pref.flclashStyle 现在只控制玻璃质感（由 PrismGlassPolicy 计算后传给下方 Scope/Host）。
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
