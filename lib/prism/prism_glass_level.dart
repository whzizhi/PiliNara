import 'package:PiliPlus/models/common/enum_with_label.dart';

/// 玻璃质感档位：决定 prism_ui 的 LiquidGlass 是否真的上模糊 / 着色器。
enum PrismGlassLevel with EnumWithLabel {
  /// 真实液态玻璃（最费电，Dock 与弹层全程带着色器）。
  full('完整'),

  /// 默认。Dock 用无模糊的半透明纯色 + 描边，只有弹窗这类短暂浮层临时开一次标准玻璃。
  balanced('均衡'),

  /// 一律不跑模糊和着色器，只保留纯色与圆角。
  saver('省电');

  const PrismGlassLevel(this.label);

  @override
  final String label;
}
