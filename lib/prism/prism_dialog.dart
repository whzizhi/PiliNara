import 'package:PiliPlus/prism/prism_glass_policy.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

/// FlClash 风格确认框（prism AlertDialog）。
///
/// 均衡档下会临时申请一次标准玻璃，弹窗关闭后立刻归还，不常驻模糊。
Future<bool> showPrismConfirmDialog({
  required BuildContext context,
  required String title,
  Widget? content,
  String confirmText = '确认',
  String cancelText = '取消',
  bool destructive = false,
  bool dismissible = true,
  VoidCallback? onConfirm,
}) async {
  final lease = PrismGlassPolicy.instance.leaseTransient();
  try {
    final result = await prism.showFloatingDialog<bool>(
      context: context,
      dismissible: dismissible,
      child: prism.AlertDialog(
        title: title,
        destructive: destructive,
        actions: [
          prism.TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelText),
          ),
          prism.TextButton(
            onPressed: () {
              Navigator.of(context).pop(true);
              onConfirm?.call();
            },
            child: Text(confirmText),
          ),
        ],
        child: content,
      ),
    );
    return result ?? false;
  } finally {
    lease?.release();
  }
}

/// [prism] Material `AlertDialog` 的 FlClash 版（prism 的玻璃弹窗）。
///
/// 参数对齐 Material `AlertDialog` 常用的那些，真正渲染交给
/// `prism.AlertDialog`（玻璃、iOS 风按钮排布）；标题是 Widget 时会直接
/// 传给 prism 的 `titleWidget`，不是 Text 也不丢内容。
class PrismAlertDialog extends StatelessWidget {
  const PrismAlertDialog({
    super.key,
    this.title,
    this.content,
    this.actions,
    this.actionsPadding,
    this.titlePadding,
    this.contentPadding,
    this.shape,
    this.backgroundColor,
    this.elevation,
    this.surfaceTintColor,
    this.semanticLabel,
    this.insetPadding,
    this.icon,
    this.iconColor,
    this.titleTextStyle,
    this.contentTextStyle,
    this.clipBehavior,
    this.actionsAlignment,
    this.actionsOverflowAlignment,
    this.actionsOverflowDirection,
    this.actionsOverflowButtonSpacing,
    this.scrollable,
    this.alignment,
    this.constraints,
    this.destructive = false,
  });

  final Widget? title;
  final Widget? content;
  final List<Widget>? actions;
  final EdgeInsetsGeometry? actionsPadding;
  final EdgeInsetsGeometry? titlePadding;
  final EdgeInsetsGeometry? contentPadding;
  final ShapeBorder? shape;
  final Color? backgroundColor;
  final double? elevation;
  final Color? surfaceTintColor;
  final String? semanticLabel;
  final EdgeInsetsGeometry? insetPadding;
  final Widget? icon;
  final Color? iconColor;
  final TextStyle? titleTextStyle;
  final TextStyle? contentTextStyle;
  final Clip? clipBehavior;
  final MainAxisAlignment? actionsAlignment;
  final OverflowBarAlignment? actionsOverflowAlignment;
  final VerticalDirection? actionsOverflowDirection;
  final double? actionsOverflowButtonSpacing;
  final bool? scrollable;
  final AlignmentGeometry? alignment;
  final BoxConstraints? constraints;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    var titleText = '';
    Widget? titleWidget;
    if (title is Text) {
      titleText = title.data ?? title.textSpan?.toPlainText() ?? '';
      if (titleText.isEmpty) {
        titleWidget = title;
      }
    } else if (title != null) {
      titleWidget = title;
    }
    Widget? body = content;
    if (body != null) {
      body = _MaterialBox(child: body);
    }
    if (titleWidget != null) {
      titleWidget = _MaterialBox(child: titleWidget);
    }
    final wrappedActions = actions
        ?.map<Widget>((action) => _MaterialBox(child: action))
        .toList();
    return prism.AlertDialog(
      title: titleText,
      titleWidget: titleWidget,
      destructive: destructive,
      actions: wrappedActions,
      child: body,
    );
  }
}

/// [prism] Material `showDialog` 的 FlClash 版：开着 FlClash 风格时走
/// prism 的悬浮弹窗路由（玻璃 + 自然动画），否则原样回退 Material。
Future<T?> prismShowDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  Color? barrierColor,
  String? barrierLabel,
  bool useSafeArea = true,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  Offset? anchorPoint,
  TraversalEdgeBehavior? traversalEdgeBehavior,
  bool? requestFocus,
}) {
  if (!Pref.flclashStyle) {
    return showDialog<T>(
      context: context,
      builder: builder,
      barrierDismissible: barrierDismissible,
      barrierColor: barrierColor,
      barrierLabel: barrierLabel,
      useSafeArea: useSafeArea,
      useRootNavigator: useRootNavigator,
      routeSettings: routeSettings,
      anchorPoint: anchorPoint,
      traversalEdgeBehavior: traversalEdgeBehavior,
      requestFocus: requestFocus,
    );
  }
  final lease = PrismGlassPolicy.instance.leaseTransient();
  return prism
      .showFloatingDialog<T>(
        context: context,
        dismissible: barrierDismissible,
        child: Builder(builder: builder),
      )
      .whenComplete(() => lease?.release());
}


/// 给 Material 部件（TextField / TextButton / ListTile 等）垫一层透明 Material，
/// 不然它们放在 prism 弹窗里会抱「No Material widget found」。
class _MaterialBox extends StatelessWidget {
  const _MaterialBox({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(type: MaterialType.transparency, child: child);
  }
}
