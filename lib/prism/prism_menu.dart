import 'dart:async';

import 'package:PiliPlus/common/widgets/flutter/popup_menu.dart'
    show CustomPopupMenuDivider, CustomPopupMenuItem;
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart' show Obx, ObxValue;
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

/// FlClash 风格的弹出菜单。
///
/// 开 flclashStyle 时把调用方给的 Material `PopupMenuEntry` 列表映射成 prism 的
/// `PopupMenu`，蹭 prism 自己的锚点弹出路由（液态玻璃 platter + 弹开动画 + 滚动）。
/// 碰到映射不了的条目（自定义整块面板、拿不到文字的 child）就整单退回 Material
/// `showMenu`，但把 elevation 压成 0，不走 Material 的浮层阴影。
Future<T?> showPrismMenu<T>({
  required BuildContext context,
  RelativeRect? position,
  PopupMenuPositionBuilder? positionBuilder,
  required List<PopupMenuEntry<T>> items,
  T? initialValue,
  double? elevation,
  Color? shadowColor,
  Color? surfaceTintColor,
  String? semanticLabel,
  ShapeBorder? shape,
  EdgeInsetsGeometry? menuPadding,
  Color? color,
  bool useRootNavigator = false,
  BoxConstraints? constraints,
  Clip clipBehavior = Clip.none,
  RouteSettings? routeSettings,
  AnimationStyle? popUpAnimationStyle,
  bool? requestFocus,
}) {
  Future<T?> materialMenu() => showMenu<T>(
    context: context,
    position: position,
    positionBuilder: positionBuilder,
    items: items,
    initialValue: initialValue,
    elevation: Pref.flclashStyle ? 0 : elevation,
    shadowColor: shadowColor,
    surfaceTintColor: surfaceTintColor,
    semanticLabel: semanticLabel,
    shape: shape,
    menuPadding: Pref.flclashStyle && menuPadding == null
        ? const EdgeInsets.symmetric(vertical: 6)
        : menuPadding,
    color: color,
    useRootNavigator: useRootNavigator,
    constraints: constraints,
    clipBehavior: clipBehavior,
    routeSettings: routeSettings,
    popUpAnimationStyle: popUpAnimationStyle,
    requestFocus: requestFocus,
  );

  if (!Pref.flclashStyle) {
    return materialMenu();
  }
  final anchor = position == null
      ? null
      : _anchorOf(context, position, useRootNavigator);
  final data = anchor == null
      ? null
      : _collectEntries<T>(context, items, initialValue);
  if (anchor == null || data == null || data.isEmpty) {
    return materialMenu();
  }

  final navigator = useRootNavigator
      ? Navigator.of(context, rootNavigator: true)
      : prism.sheetNavigatorOf(context);
  final completer = Completer<T?>();
  final anySelected = data.any((e) => e.selected);
  final pItems = <prism.PopupMenuItem>[
    for (final e in data)
      prism.PopupMenuItem(
        label: e.label,
        detail: e.detail,
        danger: e.danger,
        checked: anySelected ? e.selected : null,
        section: e.section ? const prism.PopupMenuSection() : null,
        onPressed: e.enabled
            ? () {
                if (!completer.isCompleted) {
                  completer.complete(e.value as T?);
                }
                e.onTap?.call();
              }
            : null,
      ),
  ];
  final route = prism.AnchoredPopupRoute<T>(
    barrierLabel: prism.UiLocalizations.of(context).close,
    builder: (_) => prism.PopupMenu(items: pItems),
    anchorOf: () => anchor,
    placement: prism.PopupPlacement.belowPoint,
    elevated: prism.ElevatedSurfaceTheme.isIn(context),
  );
  navigator.push<T>(route).whenComplete(() {
    if (!completer.isCompleted) {
      completer.complete(null);
    }
  });
  return completer.future;
}

/// 把 Material 的 `RelativeRect`（相对 overlay 左上角）换算成 prism 路由要的
/// 锚点矩形——就一个点，跟 prism 自己的 `ContextMenuRegion` 一样在 navigator
/// 坐标系里给 `belowPoint` 用。
Rect? _anchorOf(BuildContext context, RelativeRect position, bool root) {
  final navigator = root
      ? Navigator.of(context, rootNavigator: true)
      : prism.sheetNavigatorOf(context);
  final box = navigator.context.findRenderObject();
  if (box is! RenderBox || !box.hasSize) {
    return null;
  }
  final size = box.size;
  final x = position.left.clamp(0.0, size.width);
  final y = position.top.clamp(0.0, size.height);
  return Rect.fromLTWH(x, y, 0, 0);
}

class _MenuEntryData {
  const _MenuEntryData({
    required this.label,
    this.detail,
    this.danger = false,
    this.enabled = true,
    this.onTap,
    this.value,
    this.selected = false,
    this.section = false,
  });

  final String label;
  final String? detail;
  final bool danger;
  final bool enabled;
  final VoidCallback? onTap;
  final Object? value;
  final bool selected;
  final bool section;
}

List<_MenuEntryData>? _collectEntries<T>(
  BuildContext context,
  List<PopupMenuEntry<T>> items,
  T? initialValue,
) {
  final errorColor = Theme.of(context).colorScheme.error;
  final out = <_MenuEntryData>[];
  var pendingSection = false;
  for (final entry in items) {
    if (entry is CustomPopupMenuDivider || entry is PopupMenuDivider) {
      if (out.isNotEmpty) {
        pendingSection = true;
      }
      continue;
    }
    final Widget? child;
    final bool enabled;
    final VoidCallback? onTap;
    final Object? value;
    final bool selected;
    if (entry is CustomPopupMenuItem) {
      final item = entry as CustomPopupMenuItem;
      child = item.child;
      enabled = item.enabled;
      onTap = item.onTap;
      value = item.value;
      selected = item.selected;
    } else if (entry is PopupMenuItem) {
      final item = entry as PopupMenuItem;
      child = item.child;
      enabled = item.enabled;
      onTap = item.onTap;
      value = item.value;
      selected = false;
    } else {
      // 认不出来的条目（自定义 PopupMenuEntry 子类等），整单交回 Material。
      return null;
    }
    final extracted = _extractLabel(child, errorColor);
    if (extracted == null) {
      return null;
    }
    out.add(
      _MenuEntryData(
        label: extracted.$1,
        detail: extracted.$2,
        danger: extracted.$3,
        enabled: enabled,
        onTap: onTap,
        value: value,
        selected: selected || (initialValue != null && value == initialValue),
        section: pendingSection,
      ),
    );
    pendingSection = false;
  }
  return out;
}

/// 从条目 child 里扒出能当菜单标签的文字。只认常见的 Text / RichText / Row /
/// Column 以及包一层的 Padding 之类；扒不出文字就返回 null（整单退回 Material）。
(String, String?, bool)? _extractLabel(Widget? child, Color errorColor) {
  final parts = <String>[];
  var danger = false;

  void visit(Widget? w) {
    if (w == null) {
      return;
    }
    if (w is Text) {
      final t = (w.data ?? w.textSpan?.toPlainText() ?? '').trim();
      if (t.isNotEmpty) {
        parts.add(t);
      }
      if (w.style?.color == errorColor) {
        danger = true;
      }
      return;
    }
    if (w is RichText) {
      final t = w.text.toPlainText().trim();
      if (t.isNotEmpty) {
        parts.add(t);
      }
      return;
    }
    if (w is Obx) {
      try {
        visit(w.builder());
      } catch (_) {}
      return;
    }
    if (w is ObxValue) {
      try {
        visit(w.build());
      } catch (_) {}
      return;
    }
    if (w is Flex) {
      for (final c in w.children) {
        visit(c);
      }
      return;
    }
    if (w is Padding) {
      visit(w.child);
      return;
    }
    if (w is Align) {
      visit(w.child);
      return;
    }
    if (w is Center) {
      visit(w.child);
      return;
    }
    if (w is SizedBox) {
      visit(w.child);
      return;
    }
    if (w is ConstrainedBox) {
      visit(w.child);
      return;
    }
    if (w is Flexible) {
      visit(w.child);
      return;
    }
    if (w is DefaultTextStyle) {
      visit(w.child);
      return;
    }
    if (w is IconTheme) {
      visit(w.child);
      return;
    }
    if (w is Theme) {
      visit(w.child);
      return;
    }
    if (w is Opacity) {
      visit(w.child);
      return;
    }
  }

  visit(child);
  if (parts.isEmpty) {
    return null;
  }
  return (
    parts.first,
    parts.length > 1 ? parts.sublist(1).join(' ') : null,
    danger,
  );
}
