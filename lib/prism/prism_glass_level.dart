import 'package:PiliPlus/models/common/enum_with_label.dart';

/// 玻璃质感档位：决定 prism_ui 的 LiquidGlass 是否真的上模糊 / 着色器。
enum PrismGlassLevel with EnumWithLabel {
  /// 完整（默认）：液态玻璃常驻，ultra 质量（折射、光晕、高光全开），最接近 FlClash 原版。
  full('完整（液态玻璃）', '完整'),

  /// 标准：磨砂玻璃常驻，standard 质量（保留模糊与边缘，少一些折射细节，省一点 GPU）。
  balanced('标准（磨砂）', '标准'),

  /// 省电：一律不跑模糊和着色器，只保留纯色与圆角。
  saver('省电（关闭）', '省电');

  const PrismGlassLevel(this.label, this.shortLabel);

  @override
  final String label;

  /// 做分段按钮（设置页三档选择）时的短标签。
  final String shortLabel;
}
