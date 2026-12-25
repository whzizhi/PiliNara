import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:material_ui/material_ui.dart' show ColorScheme;
import 'package:prism_ui/prism_ui.dart' as prism;

/// 把 PiliNara 现有的 Material 配色单向派生为 prism 主题。
///
/// 配色仍以 Material 那份为唯一数据源（动态取色 / 主题色 / 明暗都在那边决定），
/// 这里只做「主色 → prism 配色」，不反向影响 Material。
abstract final class PrismThemeBridge {
  static ColorScheme? _source;
  static prism.ThemeData? _cached;

  static prism.ThemeData of(ColorScheme materialScheme) {
    final cached = _cached;
    if (cached != null &&
        _source?.primary == materialScheme.primary &&
        _source?.brightness == materialScheme.brightness) {
      return cached;
    }
    final prismTheme = prism.ThemeData(
      colorScheme: prism.ColorScheme.fromSeed(
        seedColor: materialScheme.primary,
        brightness: materialScheme.brightness,
        style: prism.ColorStyle.vivid,
      ),
      fontFamily: Pref.appFont,
    );
    _source = materialScheme;
    _cached = prismTheme;
    return prismTheme;
  }
}
