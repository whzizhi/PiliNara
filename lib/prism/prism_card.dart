import 'package:PiliPlus/prism/prism_frosted.dart';
import 'package:material_ui/material_ui.dart';

/// FlClash 风格卡片（prism 液态玻璃卡面）。
///
/// 对齐 Material `Card` 的常用参数（shape / margin / color / child），
/// 里面走 [PrismFrosted]（prism 的 LiquidGlass）：玻璃开启时是折射 + 霜化，
/// 关掉时退化回同半径的素色圆角。内容垫一层透明 Material，
/// 老的 `InkWell` 点击 / 长按照常工作。
class PrismCard extends StatelessWidget {
  const PrismCard({
    super.key,
    required this.child,
    this.shape,
    this.margin,
    this.color,
    this.radius,
  });

  final Widget child;
  final ShapeBorder? shape;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final double? radius;

  double _radiusOf(BuildContext context) {
    final shape = this.shape;
    if (shape is RoundedRectangleBorder) {
      return shape.borderRadius.resolve(Directionality.of(context)).topLeft.x;
    }
    return radius ?? 16;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: PrismFrosted(
        radius: _radiusOf(context),
        fill: color,
        child: Material(type: MaterialType.transparency, child: child),
      ),
    );
  }
}
