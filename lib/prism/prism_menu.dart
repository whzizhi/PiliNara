import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:material_ui/material_ui.dart';

/// FlClash 风格的弹出菜单。
///
/// 菜单面板本身已经是 FlClash 那套（`_flclashStyle` 里的 popupMenuTheme：
/// surfaceContainerHigh + 圆角 20 + hairline 边 + 无 elevation），这里只负责：
/// - 开 flclashStyle 时强制 elevation 0 / 无阴影，避免 Material 默认浮层味；
/// - 关掉开关时原样回退 Material `showMenu`。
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
  if (!Pref.flclashStyle) {
    return showMenu<T>(
      context: context,
      position: position,
      positionBuilder: positionBuilder,
      items: items,
      initialValue: initialValue,
      elevation: elevation,
      shadowColor: shadowColor,
      surfaceTintColor: surfaceTintColor,
      semanticLabel: semanticLabel,
      shape: shape,
      menuPadding: menuPadding,
      color: color,
      useRootNavigator: useRootNavigator,
      constraints: constraints,
      clipBehavior: clipBehavior,
      routeSettings: routeSettings,
      popUpAnimationStyle: popUpAnimationStyle,
      requestFocus: requestFocus,
    );
  }
  return showMenu<T>(
    context: context,
    position: position,
    positionBuilder: positionBuilder,
    items: items,
    initialValue: initialValue,
    elevation: 0,
    shadowColor: Colors.transparent,
    surfaceTintColor: Colors.transparent,
    semanticLabel: semanticLabel,
    shape: shape,
    menuPadding: menuPadding ?? const EdgeInsets.symmetric(vertical: 6),
    color: color,
    useRootNavigator: useRootNavigator,
    constraints: constraints,
    clipBehavior: clipBehavior,
    routeSettings: routeSettings,
    popUpAnimationStyle: popUpAnimationStyle,
    requestFocus: requestFocus,
  );
}
