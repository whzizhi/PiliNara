import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// [prism] B3：Material 3 Expressive（下称 M3E）的样式 token + 局部主题。
///
/// B3 只收拾两处「本来就套不了 prism 玻璃」的二级界面——播放器设置面板、
/// 评论 / 内容页——统一按 M3E 规范来：更大的圆角、按组的容器色、
/// Expressive 按钮变体（[StyleVariant.material3Expressive]）、
/// 以及 [Springs] 里的 M3E 弹簧驱动的按压缩放。
abstract final class M3eStyle {
  // ── 形状 token ────────────────────────────────────────────────
  /// 面板 / 底部面板的大圆角。
  static const double panelRadius = 28;

  /// 分组卡片的圆角。
  static const double groupRadius = 24;

  /// 行 / 列表项圆角。
  static const double rowRadius = 20;

  /// 小控件（输入域、缩略图、工具格）圆角。
  static const double fieldRadius = 16;

  static const BorderRadius panel = BorderRadius.all(
    Radius.circular(panelRadius),
  );
  static const BorderRadius group = BorderRadius.all(
    Radius.circular(groupRadius),
  );
  static const BorderRadius row = BorderRadius.all(Radius.circular(rowRadius));
  static const BorderRadius field = BorderRadius.all(
    Radius.circular(fieldRadius),
  );

  /// 底部面板的上方双圆角。
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(panelRadius),
  );

  static const RoundedRectangleBorder rowShape = RoundedRectangleBorder(
    borderRadius: row,
  );
  static const RoundedRectangleBorder groupShape = RoundedRectangleBorder(
    borderRadius: group,
  );
  static const RoundedRectangleBorder panelShape = RoundedRectangleBorder(
    borderRadius: panel,
  );
  static const StadiumBorder stadium = StadiumBorder();

  /// 面板里的行内边距。
  static const EdgeInsets rowPadding = EdgeInsets.symmetric(horizontal: 16);

  /// 组与组之间的间距。
  static const double gap = 8;

  /// 面板承载色：M3E 的 bottom sheet 用 surfaceContainerHigh。
  static Color panelColor(ColorScheme cs) => cs.surfaceContainerHigh;

  /// 分组承载色。
  static Color groupColor(ColorScheme cs) => cs.surfaceContainer;

  /// M3E 空间弹簧（位移 / 尺寸 / 圆角这类可以过冲的属性）。
  static const SpringDescription spatialSpring = Springs.expressiveFastSpatial;

  /// M3E 效果弹簧（颜色 / 透明度这类不该过冲的属性）。
  static const SpringDescription effectsSpring = Springs.expressiveFastEffects;

  static const Duration effectsDuration = Duration(milliseconds: 200);

  /// 把子树切到 M3E：四种按钮主题都换成 expressive 变体。
  /// [base] 传了就用它当底（播放器暗色页那种局部 Theme）。
  static ThemeData themeOf(BuildContext context, [ThemeData? base]) {
    final t = base ?? Theme.of(context);
    return t.copyWith(
      // [prism] B3.2：M3E 面板里的滑块不再画刻度点（divisions 仍负责吸附分段）；
      // 默认刻度点直径 4 比细轨道还粗，会在轨道两端鼓出珠子。
      sliderTheme: t.sliderTheme.copyWith(
        tickMarkShape: SliderTickMarkShape.noTickMark,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: t.filledButtonTheme.style,
        variant: StyleVariant.material3Expressive,
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: t.outlinedButtonTheme.style,
        variant: StyleVariant.material3Expressive,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: t.elevatedButtonTheme.style,
        variant: StyleVariant.material3Expressive,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: t.iconButtonTheme.style,
        variant: StyleVariant.material3Expressive,
      ),
    );
  }
}

/// 把子树切到 M3E 主题（[M3eStyle.themeOf]）。
class M3eTheme extends StatelessWidget {
  const M3eTheme({super.key, required this.child, this.base});

  final Widget child;

  /// 局部底色主题（比如播放器暗色页的 `ThemeUtils.darkTheme`）。
  final ThemeData? base;

  @override
  Widget build(BuildContext context) =>
      Theme(data: M3eStyle.themeOf(context, base), child: child);
}

/// M3E 底部面板顶部的拖拽把手。
class M3eSheetHandle extends StatelessWidget {
  const M3eSheetHandle({super.key, this.width = 32, this.height = 4});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final cs = ColorScheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 8),
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: cs.onSurfaceVariant.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(height),
          ),
          child: SizedBox(width: width, height: height),
        ),
      ),
    );
  }
}

/// M3E 弹簧按压缩放：按下贴到 [pressedScale]，松手用
/// [M3eStyle.spatialSpring] 弹回。只做视觉层的缩放，点击照常走回调。
class M3ePressable extends StatefulWidget {
  const M3ePressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = 0.94,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double pressedScale;

  @override
  State<M3ePressable> createState() => _M3ePressableState();
}

class _M3ePressableState extends State<M3ePressable>
    with SingleTickerProviderStateMixin {
  /// 0 = 松开，1 = 按下。
  late final _press = AnimationController.unbounded(vsync: this);

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  void _down(TapDownDetails _) {
    _press.animateTo(
      1,
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOut,
    );
  }

  void _up() {
    if (_press.value == 0) {
      return;
    }
    _press.animateWith(
      SpringSimulation(
        M3eStyle.spatialSpring,
        _press.value,
        0,
        _press.velocity,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _down,
      onTapUp: (_) => _up(),
      onTapCancel: _up,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: AnimatedBuilder(
        animation: _press,
        builder: (context, child) => Transform.scale(
          scale: 1 - (1 - widget.pressedScale) * _press.value.clamp(0.0, 1.0),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}
