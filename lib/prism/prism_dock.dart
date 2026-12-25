import 'dart:math' as math;

import 'package:PiliPlus/models/common/dynamic/dynamic_badge_mode.dart';
import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:PiliPlus/prism/prism_glyphs.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show ColorScheme, Theme;
import 'package:prism_ui/icons/glyph.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

/// PiliNara 底栏的 prism_ui 版本：FlClash 同款悬浮 Dock。
///
/// 只管外观与选中态：导航顺序、路由、Tab 保活全部仍然由 MainController 负责。
/// prism 的 NavigationDock 没有给角标留接口，动态页未读数由本组件按它固定的布局常量
/// 叠一层（布局常量见 [_PrismDockMetrics]，升级 prism_ui 后若几何变了需要同步）。
class PrismBottomDock extends StatelessWidget {
  const PrismBottomDock({
    super.key,
    required this.types,
    required this.selectedIndex,
    required this.onSelected,
    this.dynamicsCount = 0,
  });

  final List<NavigationBarType> types;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// 动态页未读数，0 表示不显示。
  final int dynamicsCount;

  static Glyph _glyphOf(NavigationBarType type) => switch (type) {
    NavigationBarType.home => PrismNavGlyphs.home,
    NavigationBarType.dynamics => PrismNavGlyphs.dynamics,
    NavigationBarType.mine => PrismNavGlyphs.mine,
  };

  @override
  Widget build(BuildContext context) {
    final destinations = <prism.NavigationDockDestination>[
      for (final type in types)
        prism.NavigationDockDestination(
          glyph: _glyphOf(type),
          label: type.label,
        ),
    ];
    final last = math.max(destinations.length - 1, 0);
    final safeIndex = selectedIndex < 0 ? 0 : math.min(selectedIndex, last);
    final dock = prism.NavigationDock(
      destinations: destinations,
      selectedIndex: safeIndex,
      onSelected: onSelected,
    );
    final badgeIndex = types.indexOf(NavigationBarType.dynamics);
    final badgeMode = Pref.dynamicBadgeMode;
    if (badgeIndex < 0 ||
        dynamicsCount <= 0 ||
        badgeMode == DynamicBadgeMode.hidden ||
        destinations.isEmpty) {
      return dock;
    }
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final metrics = _PrismDockMetrics.resolve(
          width: constraints.maxWidth,
          count: destinations.length,
          textScale: MediaQuery.textScalerOf(context)
              .scale(_PrismDockMetrics.labelSize),
          index: math.min(badgeIndex, destinations.length - 1),
        );
        return Stack(
          clipBehavior: Clip.none,
          children: [
            dock,
            Positioned(
              left: metrics.iconCenterX + 4,
              top: metrics.iconTop - 3,
              child: _DockBadge(
                count: dynamicsCount,
                showCount: badgeMode == DynamicBadgeMode.number,
                scheme: scheme,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DockBadge extends StatelessWidget {
  const _DockBadge({
    required this.count,
    required this.showCount,
    required this.scheme,
  });

  final int count;
  final bool showCount;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final side = showCount ? 16.0 : 10.0;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.error,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: scheme.surface, width: 1.5),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: side, minHeight: side),
        child: showCount
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  count > 99 ? '99+' : '$count',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: scheme.onError,
                  ),
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}

/// 复刻 prism_ui NavigationDock（提交 c661c80）的内部布局常量，用来定位角标。
///
/// 只覆盖 3 个以内的等分布局（PiliNara 底栏最多就 3 个入口）；超过 3 个时位置会偏，
/// 但不会影响点击与功能。写坏最多少画一个红点，不会崩。
class _PrismDockMetrics {
  const _PrismDockMetrics({required this.iconCenterX, required this.iconTop});

  static const double edgeMargin = 21;
  static const double shadowRoom = 8;
  static const double barHeight = 62;
  static const double barPadding = 4;
  static const double maxItemExtent = 86;
  static const double fullWidthCount = 5;
  static const double widestPhone = 440;
  static const double iconSize = 28;
  static const double labelGap = 1;
  static const double labelSize = 10;
  static const double contentLift = 1;
  static const double evenOverlap = 8;

  final double iconCenterX;
  final double iconTop;

  static _PrismDockMetrics resolve({
    required double width,
    required int count,
    required double textScale,
    required int index,
  }) {
    final safeCount = math.max(count, 1);
    final maxBar = safeCount >= fullWidthCount
        ? widestPhone - edgeMargin * 2
        : safeCount * maxItemExtent + barPadding * 4;
    final barWidth = math.min(width - edgeMargin * 2, maxBar);
    final barLeft = (width - barWidth) / 2;
    final height = barHeight + textScale - labelSize;
    final contentHeight = iconSize + labelGap + textScale;
    final iconTop = shadowRoom + (height - contentLift - contentHeight) / 2;
    final span = barWidth - barPadding * 2;
    final cell = (span - evenOverlap) / safeCount;
    final iconCenterX =
        barLeft + barPadding + evenOverlap / 2 + cell / 2 + cell * index;
    return _PrismDockMetrics(iconCenterX: iconCenterX, iconTop: iconTop);
  }
}
