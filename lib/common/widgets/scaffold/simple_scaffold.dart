import 'dart:math' as math;

import 'package:PiliPlus/common/widgets/slotted_layout_helper.dart';
import 'package:flutter/rendering.dart' show ChildLayoutHelper;
import 'package:PiliPlus/prism/prism_frosted.dart';
import 'package:PiliPlus/prism/prism_page.dart';
import 'package:material_ui/material_ui.dart';

class SimpleScaffold extends StatelessWidget {
  const SimpleScaffold({
    super.key,
    this.backgroundColor,
    this.fab,
    this.appBar,
    required this.body,
    this.glass = true,
    this.glassMargin,
  });

  final Color? backgroundColor;
  final Widget? fab;
  final Widget? appBar;
  final Widget body;

  /// [prism] B3.2：二级页内容区是否套磨砂玻璃壳（[PrismGlassBody]）。
  /// 默认开；整页本身就是媒体/视频那种不想要大玻璃板的页可传 false。
  final bool glass;

  /// [prism] B3.7：整页玻璃板的外边距覆盖（不传沿用 PrismGlassBody 默认的
  /// `(10, 0, 10, 10)`）。顶部默认为 0 时玻璃顶边会顶到悬浮栏的 overhang
  /// 渐变里，需要让内容让开栏的页面（如空降助手）在这里加 16dp 顶部留白。
  final EdgeInsetsGeometry? glassMargin;

  /// 能直接映射到 prism 页面壳的 Material AppBar。
  ///
  /// 带 bottom / flexibleSpace / fab 的复杂头部不强行转换，保持 Material（后面按页拆）。
  AppBar? _prismBar() {
    final bar = appBar;
    if (bar is! AppBar) return null;
    if (fab != null) return null;
    if (bar.bottom != null || bar.flexibleSpace != null) return null;
    // [prism] B2：带 shape（如底部分割线）的头部 PrismPage 无法承载，保留原样，
    // 避免静默丢掉分割线。实际命中 5 处 SimpleScaffold 调用：common_dyn_page、
    // main_reply、match_info、search_result 的字面量 AppBar，以及搜索页
    // search/view.dart 的 _buildAppBar（shape: Border(bottom: …)）。
    if (bar.shape != null) return null;
    return bar;
  }

  @override
  Widget build(BuildContext context) {
    // [prism] B2 起单轨：简单头部恒走 PrismPage，不再按 Pref.flclashStyle 回退 Material；
    // 复杂头部（fab / bottom / flexibleSpace / shape / helper 返回）仍用 ScaffoldLayout，
    // 属页面级改造，留待 B3+ 页面批次。
    final bar = _prismBar();
    final content = glass
        ? PrismGlassBody(
            margin: glassMargin ?? const EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: body,
          )
        : body;
    if (bar != null) {
      return PrismPage(
        title: bar.title,
        leading: bar.leading,
        actions: bar.actions ?? const <Widget>[],
        backgroundColor: backgroundColor,
        body: content,
      );
    }
    return Material(
      color: backgroundColor,
      child: ScaffoldLayout(
        fab: fab,
        appBar: appBar,
        body: content,
      ),
    );
  }
}

enum ScaffoldType { fab, appBar, body }

class ScaffoldLayout
    extends SlottedMultiChildRenderObjectWidget<ScaffoldType, RenderBox> {
  const ScaffoldLayout({
    super.key,
    this.fab,
    this.appBar,
    required this.body,
    this.glass = true,
  });

  final Widget? fab;
  final Widget? appBar;
  final Widget body;

  /// [prism] B3.2：二级页内容区是否套磨砂玻璃壳（[PrismGlassBody]）。
  /// 默认开；整页本身就是媒体/视频那种不想要大玻璃板的页可传 false。
  final bool glass;

  @override
  Iterable<ScaffoldType> get slots => ScaffoldType.values;

  @override
  Widget? childForSlot(slot) => switch (slot) {
    .fab => fab,
    .appBar => appBar,
    .body => body,
  };

  @override
  SlottedContainerRenderObjectMixin<ScaffoldType, RenderBox> createRenderObject(
    BuildContext context,
  ) {
    return _RenderScaffoldLayout();
  }
}

class _RenderScaffoldLayout extends RenderBox
    with
        SlottedContainerRenderObjectMixin<ScaffoldType, RenderBox>,
        SlottedLayoutMixin {
  RenderBox? get fab => childForSlot(.fab);
  RenderBox? get appBar => childForSlot(.appBar);
  RenderBox get body => childForSlot(.body)!;

  @override
  Iterable<ScaffoldType> get slots => ScaffoldType.values;

  @override
  void performLayout() {
    final constraints = this.constraints;
    size = constraints.biggest;

    final Offset bodyOffset;
    final BoxConstraints bodyConstraints;

    final appBar = this.appBar;
    if (appBar != null) {
      final appBarHeight = ChildLayoutHelper.layoutChild(
        appBar,
        BoxConstraints.tightFor(width: constraints.maxWidth),
      ).height;
      setOffset(appBar, .zero);

      bodyOffset = Offset(0, appBarHeight);
      bodyConstraints = BoxConstraints.tightFor(
        width: constraints.maxWidth,
        height: math.max(constraints.maxHeight - appBarHeight, 0.0),
      );
    } else {
      bodyOffset = .zero;
      bodyConstraints = constraints;
    }

    final body = this.body..layout(bodyConstraints);
    setOffset(body, bodyOffset);

    final fab = this.fab;
    if (fab != null) {
      final fabSize = ChildLayoutHelper.layoutChild(fab, constraints.loosen());
      setOffset(
        fab,
        Offset(
          constraints.maxWidth - fabSize.width,
          constraints.maxHeight - fabSize.height,
        ),
      );
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    void doPaint(RenderBox? child) {
      if (child != null) {
        context.paintChild(child, getOffset(child) + offset);
      }
    }

    doPaint(body);
    doPaint(appBar);
    doPaint(fab);
  }
}
