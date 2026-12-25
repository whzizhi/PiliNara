import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/icons/glyph_icon.dart' show GlyphIcon;
import 'package:prism_ui/icons/glyphs.dart' show Glyphs;
import 'package:prism_ui/prism_ui.dart' as prism;

/// 设置页（及类似列表）的 prism 行：
/// 放在分组卡片里的 [DecorationListItem]，带可选副标题、尾部和点击。
class PrismSettingRow extends StatelessWidget {
  const PrismSettingRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.enabled = true,
    this.isSelected = false,
  });

  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return prism.DecorationListItem(
      leading: leading,
      isSelected: isSelected,
      onPressed: enabled ? (onTap ?? () {}) : null,
      title: title,
      subtitle: subtitle,
      trailing: trailing,
    );
  }
}

/// prism 列表行右侧的小箭头。
Widget prismChevron(BuildContext context) {
  final cs = prism.Theme.of(context).colorScheme;
  return GlyphIcon(
    Glyphs.chevronForward,
    size: 16,
    color: cs.onSurfaceVariant.opacity80,
  );
}

/// prism 的开关控件（FlClash 圆角胶囊形）。
class PrismSettingSwitch extends StatelessWidget {
  const PrismSettingSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return prism.Switch(value: value, onChanged: onChanged);
  }
}
