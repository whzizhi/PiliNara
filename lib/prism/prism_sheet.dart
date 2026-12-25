import 'package:PiliPlus/prism/prism_glass_policy.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

/// FlClash 风格底部 Sheet（prism showSheet / SnapSheet）。
///
/// 内容建议保持「自然高度」（Column、shrinkWrap 列表）；要滚动就自己给高度。
/// 均衡档下同样只在 Sheet 打开期间临时开一次标准玻璃。
Future<T?> showPrismSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
  List<double> detents = prism.snapSheetDetents,
}) {
  final lease = PrismGlassPolicy.instance.leaseTransient();
  return prism
      .showSheet<T>(
        context: context,
        props: prism.SheetProps(detents: detents),
        builder: (sheetContext) => PrismSheetFrame(
          title: title,
          child: Builder(builder: builder),
        ),
      )
      .whenComplete(() => lease?.release());
}

/// 与 Material `showModalBottomSheet` 参数对齐的兼容壳。
///
/// - 开启「FlClash 风格外观」时：走 prism 的 SnapSheet（FlClash 底部弹层，含拖拽手柄、
///   分段停靠、键盘避让）；
/// - 关闭时：原样回退 Material 的 `showModalBottomSheet`。
Future<T?> prismModalSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Color? backgroundColor,
  String? barrierLabel,
  double? elevation,
  ShapeBorder? shape,
  Clip? clipBehavior,
  BoxConstraints? constraints,
  Color? barrierColor,
  bool isScrollControlled = false,
  double scrollControlDisabledMaxHeightRatio = 9.0 / 16.0,
  bool useRootNavigator = false,
  bool isDismissible = true,
  bool enableDrag = true,
  bool? showDragHandle,
  bool useSafeArea = false,
  RouteSettings? routeSettings,
  AnimationController? transitionAnimationController,
  Offset? anchorPoint,
  AnimationStyle? sheetAnimationStyle,
  bool? requestFocus,
}) {
  if (!Pref.flclashStyle) {
    return showModalBottomSheet<T>(
      context: context,
      builder: builder,
      backgroundColor: backgroundColor,
      barrierLabel: barrierLabel,
      elevation: elevation,
      shape: shape,
      clipBehavior: clipBehavior,
      constraints: constraints,
      barrierColor: barrierColor,
      isScrollControlled: isScrollControlled,
      scrollControlDisabledMaxHeightRatio: scrollControlDisabledMaxHeightRatio,
      useRootNavigator: useRootNavigator,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      showDragHandle: showDragHandle,
      useSafeArea: useSafeArea,
      routeSettings: routeSettings,
      transitionAnimationController: transitionAnimationController,
      anchorPoint: anchorPoint,
      sheetAnimationStyle: sheetAnimationStyle,
      requestFocus: requestFocus,
    );
  }
  final lease = PrismGlassPolicy.instance.leaseTransient();
  final detents = isScrollControlled
      ? const <double>[0.55, 0.92]
      : prism.snapSheetDetents;
  return prism
      .showSheet<T>(
        context: context,
        props: prism.SheetProps(detents: detents),
        builder: (sheetContext) => _PrismModalSheetBody(builder: builder),
      )
      .whenComplete(() => lease?.release());
}

/// 把老的 Material 弹层内容塞进 prism 的 SnapSheet：
/// 补上拖拽手柄、Material 透明层（让老内容里的 ListTile / InkWell 照常工作）、
/// 底部安全区。
class _PrismModalSheetBody extends StatelessWidget {
  const _PrismModalSheetBody({required this.builder});

  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const prism.SheetDragHandle(),
          Flexible(
            child: SafeArea(
              top: false,
              child: Builder(builder: builder),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sheet 的最小外壳：拖拽条 + 可选标题 + 内容。
class PrismSheetFrame extends StatelessWidget {
  const PrismSheetFrame({super.key, this.title, required this.child});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = prism.Theme.of(context).colorScheme;
    final titleText = title;
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const prism.SheetDragHandle(),
          if (titleText != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
              child: Text(
                titleText,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
            ),
          Flexible(child: child),
        ],
      ),
    );
  }
}
