import 'package:PiliPlus/prism/prism_glass_policy.dart';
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
/// [prism] B2 起单轨：恒走 prism 的 SnapSheet（FlClash 底部弹层，含拖拽手柄、
/// 分段停靠、键盘避让）；Pref.flclashStyle 只控制玻璃质感，不再回退 Material。
/// 保留原参数以兼容调用方签名。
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
  // [prism] B2 起单轨：恒走 prism SnapSheet，不再按 Pref.flclashStyle 回退 Material。
  final lease = PrismGlassPolicy.instance.leaseTransient();
  final detents = isScrollControlled
      ? const <double>[0.55, 0.92]
      : prism.snapSheetDetents;
  // [prism] PiliNara B3.3：老 Material 弹层默认不带拖拽手柄；
  // 只有调用方明确要（或允许拖拽）时才画，避免分享面板顶上多一条空白。
  final showHandle = showDragHandle ?? enableDrag;
  return prism
      .showSheet<T>(
        context: context,
        props: prism.SheetProps(detents: detents),
        builder: (sheetContext) => _PrismModalSheetBody(
          builder: builder,
          showHandle: showHandle,
        ),
      )
      .whenComplete(() => lease?.release());
}

/// 把老的 Material 弹层内容塞进 prism 的 SnapSheet：
/// 补上拖拽手柄、Material 透明层（让老内容里的 ListTile / InkWell 照常工作）、
/// 底部安全区。
class _PrismModalSheetBody extends StatelessWidget {
  const _PrismModalSheetBody({required this.builder, this.showHandle = true});

  final WidgetBuilder builder;
  final bool showHandle;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // [prism] B3.4：外层 Column 是 stretch，直接放手柄会把 28dp 的
          // 小药丸拉成整条白边（分享页/听视频的「大白边」就是这么来的）；
          // 包一层 Align 让它保持自身宽度。
          if (showHandle) const Align(child: prism.SheetDragHandle()),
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
          const Align(child: prism.SheetDragHandle()),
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
