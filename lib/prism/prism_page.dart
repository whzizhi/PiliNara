import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/icons/glyph_icon.dart' show GlyphIcon;
import 'package:prism_ui/icons/glyphs.dart' show Glyphs;
import 'package:prism_ui/prism_ui.dart' as prism;

/// 页面栏不用外部状态驱动，固定一个永不 loading 的 notifier。
final ValueNotifier<bool> _kNotLoading = ValueNotifier<bool>(false);

/// FlClash 风格的页面壳：`prism.PrismScaffold` + 悬浮 `prism.AppBar`。
///
/// 关键点（之前顶部一大片空白的根因）：`PrismScaffold` 会把 body 的
/// `MediaQuery.padding.top` 改写成「状态栏 + pageToolbarHeight」，
/// 而 prism 的 `SectionsView` 又按 `context.contentTopPadding` 让位，
/// 两边说的是同一个值，所以**不会**像「Material AppBar + prism 列表」
/// 那样叠加两次 inset。
///
/// 页面一律用这个壳（或 prism 的 sheet 体系），不要再自己拼
/// `SimpleScaffold(appBar: AppBar(...), body: prism.SectionsView(...))`。
class PrismPage extends StatelessWidget {
  const PrismPage({
    super.key,
    this.title,
    this.leading,
    this.actions = const <Widget>[],
    this.body,
    this.foot,
    this.backgroundColor,
    this.resizeToAvoidBottomInset,
    this.showAppBar = true,
    this.centerTitle = false,
    this.onBack,
  });

  /// 字符串或 Widget 标题。
  final Object? title;
  final Widget? leading;
  final List<Widget> actions;
  final Widget? body;
  final Widget? foot;
  final Color? backgroundColor;
  final bool? resizeToAvoidBottomInset;
  final bool showAppBar;
  final bool centerTitle;
  final VoidCallback? onBack;

  Widget? _titleWidget() {
    final t = title;
    if (t == null) return null;
    if (t is Widget) return t;
    return Text('$t');
  }

  @override
  Widget build(BuildContext context) {
    final body = this.body ?? const SizedBox.shrink();
    if (!showAppBar) {
      // 内嵌页（嵌在别的 prism 页 body 里）：不要第二层货架。
      return body;
    }
    Widget? back = leading;
    if (back == null && (ModalRoute.of(context)?.canPop ?? false)) {
      back = prism.IconButton(
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        icon: GlyphIcon(Glyphs.backFor(Theme.of(context).platform), size: 22),
        onPressed: onBack ?? () => Navigator.of(context).maybePop(),
      );
    }
    return prism.PrismScaffold(
      bar: prism.ScaffoldBar(
        isCompact: false,
        listenable: _kNotLoading,
        loading: _kNotLoading,
        builder: (context) => prism.AppBar(
          leading: back,
          title: _titleWidget(),
          actions: actions,
          centerTitle: centerTitle,
        ),
      ),
      // body 固定让开悬浮 app bar：原来 Material Scaffold 的语义（body 从 bar 下面开始）。
      // 这样既有页面里的 ListView/Column 不调 padding 也不会钻到 bar 下面；
      // 同时 AppBarClearance 会把 MediaQuery top padding 清 0 / FloatingBarScope 设 0，
      // prism 的 SectionsView 只会补一个 appBarContentGap(12)，不再叠出一大片空白。
      body: prism.AppBarClearance(child: body),
      foot: foot,
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
    );
  }
}
