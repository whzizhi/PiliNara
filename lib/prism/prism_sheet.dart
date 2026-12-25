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
          child,
        ],
      ),
    );
  }
}
