import 'package:prism_ui/icons/glyph.dart';

/// prism_ui 只带了「通用」图标，PiliNara 底栏的「首页 / 动态 / 我的」按 24 网格手绘。
///
/// 约定与 prism 的 Glyphs 一致：路径描的是笔画中心线，`detail` 角色在选中态会被镂空。
abstract final class PrismNavGlyphs {
  /// 首页：一栋房子。
  static const home = Glyph([
    GlyphPath('M4 11 L12 4.4 L20 11 L20 19.4 L4 19.4 Z'),
    GlyphPath(
      'M10 19.4 L10 14.8 L14 14.8 L14 19.4',
      role: GlyphRole.detail,
    ),
  ]);

  /// 动态：圆里一个播放三角（对应原来的 motion_photos_on）。
  static const dynamics = Glyph([
    GlyphCircle(12, 12, 8.4),
    GlyphPath(
      'M10.3 8.7 L15.9 12 L10.3 15.3 Z',
      role: GlyphRole.detail,
    ),
  ]);

  /// 我的：头像 + 肩膀（两块实心 body，选中态合成一个人形剪影）。
  static const mine = Glyph([
    GlyphCircle(12, 8.2, 3.8),
    GlyphPath(
      'M4.9 19.6 C4.9 16.3 8.1 14.5 12 14.5 C15.9 14.5 19.1 16.3 19.1 19.6 '
      'C19.1 20.2 18.6 20.6 18 20.6 L6 20.6 C5.4 20.6 4.9 20.2 4.9 19.6 Z',
    ),
  ]);
}
