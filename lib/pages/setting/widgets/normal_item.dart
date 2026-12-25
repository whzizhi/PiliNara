import 'package:PiliPlus/common/widgets/flutter/list_tile.dart';
import 'package:PiliPlus/prism/prism.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;

class NormalItem extends StatefulWidget {
  final String? title;
  final ValueGetter<String>? getTitle;
  final String? subtitle;
  final ValueGetter<String>? getSubtitle;
  final Widget? leading;
  final Widget Function(ThemeData theme)? getTrailing;
  final void Function(BuildContext context, VoidCallback setState)? onTap;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? titleStyle;

  const NormalItem({
    this.title,
    this.getTitle,
    this.subtitle,
    this.getSubtitle,
    this.leading,
    this.getTrailing,
    this.onTap,
    this.contentPadding,
    this.titleStyle,
    super.key,
  }) : assert(title != null || getTitle != null);

  @override
  State<NormalItem> createState() => _NormalItemState();
}

class _NormalItemState extends State<NormalItem> {
  @override
  Widget build(BuildContext context) {
    late final theme = Theme.of(context);
    final subtitleText = widget.subtitle ?? widget.getSubtitle?.call();
    if (Pref.flclashStyle) {
      return PrismSettingRow(
        title: Text(widget.title ?? widget.getTitle!()),
        subtitle: subtitleText == null
            ? null
            : Text(subtitleText, maxLines: 3, overflow: TextOverflow.ellipsis),
        leading: widget.leading,
        onTap: widget.onTap == null
            ? null
            : () => widget.onTap!(context, refresh),
        trailing: widget.getTrailing?.call(theme),
      );
    }
    Widget? subtitle;
    if (subtitleText != null) {
      subtitle = Text(
        subtitleText,
        style: theme.textTheme.labelMedium!.copyWith(
          color: theme.colorScheme.outline,
        ),
      );
    }
    return ListTile(
      contentPadding: widget.contentPadding,
      onTap: widget.onTap == null
          ? null
          : () => widget.onTap!(context, refresh),
      title: Text(
        widget.title ?? widget.getTitle!(),
        style: widget.titleStyle ?? theme.textTheme.titleMedium!,
      ),
      subtitle: subtitle,
      leading: widget.leading,
      trailing: widget.getTrailing?.call(theme),
    );
  }

  void refresh() {
    if (mounted) {
      setState(() {});
    }
  }
}
