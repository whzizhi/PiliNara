import 'package:PiliPlus/prism/prism_frosted.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/icons/glyph_icon.dart' show GlyphIcon;
import 'package:prism_ui/icons/glyphs.dart' show Glyphs;
import 'package:prism_ui/prism_ui.dart' as prism;

/// FlClash 风格的「点一下就跳搜索页」搜索胶囊（磨砂玻璃底）。
class PrismSearchCapsule extends StatelessWidget {
  const PrismSearchCapsule({
    super.key,
    required this.hint,
    required this.onTap,
    this.trailing,
    this.height = 44,
  });

  final String hint;
  final VoidCallback onTap;
  final Widget? trailing;
  final double height;

  @override
  Widget build(BuildContext context) {
    final cs = prism.Theme.of(context).colorScheme;
    return PrismFrosted(
      radius: height / 2,
      pill: true,
      child: prism.Card(
        radius: height / 2,
        fill: Colors.transparent,
        padding: EdgeInsets.zero,
        onPressed: onTap,
        child: SizedBox(
          height: height,
          child: Row(
            children: [
              const SizedBox(width: 14),
              GlyphIcon(Glyphs.search, size: 20, color: cs.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 15, color: cs.onSurfaceVariant),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
                const SizedBox(width: 8),
              ] else
                const SizedBox(width: 14),
            ],
          ),
        ),
      ),
    );
  }
}

/// prism 的输入框搜索框（磨砂玻璃底；搜索页 / 设置搜索页 / 弹层内搜索用）。
class PrismSearchField extends StatelessWidget {
  const PrismSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.trailing,
    this.height = 44,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;
  final Widget? trailing;
  final double height;

  @override
  Widget build(BuildContext context) {
    return PrismFrosted(
      radius: height / 2,
      pill: true,
      child: prism.SearchField(
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        height: height,
        fill: Colors.transparent,
        hintText: hintText,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        trailing: trailing,
      ),
    );
  }
}
