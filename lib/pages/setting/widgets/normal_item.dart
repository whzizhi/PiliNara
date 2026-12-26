import 'package:PiliPlus/prism/prism.dart';
import 'package:material_ui/material_ui.dart';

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
    final theme = Theme.of(context);
    final subtitleText = widget.subtitle ?? widget.getSubtitle?.call();
    return PrismSettingRow(
      title: Text(widget.title ?? widget.getTitle!()),
      subtitle: subtitleText == null
          ? null
          : Text(subtitleText, maxLines: 3, overflow: TextOverflow.ellipsis),
      leading: widget.leading,
      onTap: widget.onTap == null ? null : () => widget.onTap!(context, refresh),
      trailing: widget.getTrailing?.call(theme),
    );
  }

  void refresh() {
    if (mounted) {
      setState(() {});
    }
  }
}
