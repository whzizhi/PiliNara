import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/color.dart';
import 'package:prism_ui/common_button.dart';
import 'package:prism_ui/context.dart';
import 'package:prism_ui/icons/icons.dart';
import 'package:prism_ui/list_leading_space.dart';
import 'package:prism_ui/liquid_glass.dart';
import 'package:prism_ui/metrics.dart';
import 'package:prism_ui/models.dart';
import 'package:prism_ui/shape.dart';
import 'package:prism_ui/surface.dart';
import 'package:prism_ui/theme_data.dart';
import 'package:prism_ui/typography.dart';

import 'fade_box.dart';
import 'list.dart';
import 'press_surface.dart';
import 'text.dart';

class Info {
  final String label;
  final Glyph? glyph;

  const Info({required this.label, this.glyph});
}

class InfoHeader extends StatelessWidget {
  final Info info;
  final List<IconButtonData> actions;
  final EdgeInsets? padding;

  const InfoHeader({
    super.key,
    required this.info,
    this.padding,
    this.actions = const [],
  });

  /// Where a header set over a page's grouped lists starts: its glyph's ink
  /// on the lists' inner inset, as a row's leading glyph, and its end where
  /// a [ListHeader]'s does.
  EdgeInsetsGeometry _pagePaddingOf(BuildContext context, Widget? glyph) {
    final insets = ListInsets.of(context);
    final inner = insets.margin + insets.leading;
    final vertical = baseInfoEdgeInsetsOf(context).vertical / 2;
    return EdgeInsetsDirectional.fromSTEB(
      inner - listLeadingFitOf(glyph, context).ink,
      vertical,
      inner,
      vertical,
    );
  }

  @override
  Widget build(BuildContext context) {
    final glyph = info.glyph == null
        ? null
        : GlyphIcon(
            info.glyph!,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          );
    return HeaderWithActions(
      padding: padding ?? _pagePaddingOf(context, glyph),
      actions: actions,
      gap: 8,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            flex: 1,
            child: Row(
              mainAxisSize: MainAxisSize.max,
              children: [
                if (glyph != null) ...[
                  glyph,
                  const SizedBox(width: infoHeaderGlyphGap),
                ],
                Flexible(
                  flex: 1,
                  child: TooltipText(
                    text: Text(
                      info.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.cardHeaderStyle,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (actions.isEmpty) const SizedBox(width: 8),
        ],
      ),
    );
  }
}

const commonCardIconSize = 20.0;

/// A pressable card or grouped row. A press highlights it as iOS 27
/// highlights a list cell; see `.agents/surfaces.md`.
class Card extends StatelessWidget {
  const Card({
    super.key,
    bool? isSelected,
    this.onPressed,
    this.radius,
    this.padding,
    this.enterAnimated = false,
    this.shape,
    this.isError = false,
    this.enterActionsOnRight = false,
    this.statesController,
    this.inert = false,
    this.fillsSelection = false,
    this.fill,
    this.glass,
    required this.child,
  }) : isSelected = isSelected ?? false;

  /// Ignores presses in the enabled colors, so toggling it animates nothing.
  final bool inert;
  final bool enterAnimated;
  final bool enterActionsOnRight;

  /// A selected card keeps its fill unless [fillsSelection]; callers mark it.
  final bool isSelected;
  final bool fillsSelection;

  /// The resting fill in place of the card's level; transparent where what
  /// the card sits on already has that color.
  final Color? fill;

  /// [prism] 卡面是否走液态玻璃。null 时跟随 [LiquidGlassScope]；
  /// 列表行、芯片这种小而密或外面已经有玻璃的卡会显式传 false。
  final bool? glass;
  final bool isError;
  final void Function()? onPressed;
  final Widget child;
  final EdgeInsets? padding;
  final double? radius;
  final OutlinedBorder? shape;
  final WidgetStatesController? statesController;

  static const minimumSize = Size(64, 40);
  static const _minimumTapTarget = 48.0;

  /// The least a card takes up, whatever it draws.
  static Size tapTargetOf(BuildContext context) =>
      _tapTargetOf(Theme.of(context));

  static Size _tapTargetOf(ThemeData theme) =>
      theme.tapTargetSize == TapTargetSize.padded
      ? const Size.square(_minimumTapTarget)
      : Size.zero;

  bool get _filled => isSelected && fillsSelection;

  ({Color text, Color icon}) _contentColorsOf(ColorScheme colorScheme) {
    if (onPressed == null && !inert) {
      final disabled = colorScheme.onSurface.opacity38;
      return (text: disabled, icon: disabled);
    }
    if (isError) {
      return (
        text: colorScheme.onErrorContainer,
        icon: colorScheme.onErrorContainer,
      );
    }
    if (_filled) {
      return (text: colorScheme.onPrimary, icon: colorScheme.onPrimary);
    }
    return (text: colorScheme.onSurfaceVariant, icon: colorScheme.primary);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final level = context.raisedSurfaceLevel;
    final content = _contentColorsOf(colorScheme);
    final restingFill = switch ((isError, _filled)) {
      (true, _) => colorScheme.errorContainer,
      (_, true) => colorScheme.primary,
      _ => fill ?? level.colorOf(colorScheme),
    };
    // [prism] FlClash 液态玻璃卡面：LiquidGlassScope 打开时把卡面交给 prism 的
    // LiquidGlass（折射 + 色散 + 高光）；关掉、选中实心、错误态，或调用方自己
    // 给了透明底（外面已经有一层玻璃）时，退回原来的不透明卡面。
    final wantGlass = glass ?? LiquidGlassScope.of(context);
    final useGlass =
        wantGlass && !_filled && !isError && restingFill.a > 0.001;
    final card = PressSurface(
      fill: useGlass ? const Color(0x00000000) : restingFill,
      shape: shape ?? AppShape.all(radius ?? AppCorner.md),
      inkColor: _filled ? content.text : null,
      ringColor: isError ? colorScheme.error : null,
      padding: padding ?? EdgeInsets.zero,
      minimum: BoxConstraints(
        minWidth: minimumSize.width,
        minHeight: minimumSize.height,
      ),
      tapTarget: _tapTargetOf(theme),
      onPressed: onPressed,
      inert: inert,
      selected: isSelected,
      statesController: statesController,
      onKeyEvent: enterActionsOnRight ? _enterActionOnRight : null,
      child: DefaultTextStyle(
        style: AppTextStyle.subheadline
            .of(context, emphasized: true)
            .copyWith(color: content.text),
        child: IconTheme(
          data: IconTheme.of(
            context,
          ).merge(IconThemeData(color: content.icon, size: commonCardIconSize)),
          child: SurfaceScope(level: level, child: child),
        ),
      ),
    );
    if (!useGlass) {
      return enterAnimated ? FadeScaleEnterBox(child: card) : card;
    }
    final glassCard = LiquidGlass(
      style: LiquidGlassStyle(
        tint: restingFill.withValues(alpha: 0.62),
        blur: 12,
        saturation: 2,
        refraction: 24,
        bevel: 12,
        rim: 0.28,
        rimWidth: 1.2,
        rimTail: 0.17,
        rimFocus: 1,
        rimAdded: 0.38,
        hairline: 0.25,
        hairlineSide: 0.75,
      ),
      borderRadius: _glassRadiusOf(context),
      child: card,
    );
    return enterAnimated ? FadeScaleEnterBox(child: glassCard) : glassCard;
  }

  BorderRadius _glassRadiusOf(BuildContext context) {
    final geometry = switch (shape) {
      RoundedSuperellipseBorder(:final borderRadius) => borderRadius,
      RoundedRectangleBorder(:final borderRadius) => borderRadius,
      CircleBorder() => const BorderRadius.all(Radius.circular(1000)),
      _ => null,
    };
    return (geometry ?? BorderRadius.circular(radius ?? AppCorner.md))
        .resolve(Directionality.of(context));
  }

  static KeyEventResult _enterActionOnRight(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.arrowRight) {
      return KeyEventResult.ignored;
    }
    final focusNode = FocusManager.instance.primaryFocus;
    final context = focusNode?.context;
    if (focusNode == null || context == null) {
      return KeyEventResult.ignored;
    }
    final action = focusNode.descendants
        .where((node) => node.skipTraversal && node.canRequestFocus)
        .firstOrNull;
    if (action != null) {
      action.requestFocus();
      return KeyEventResult.handled;
    }
    if (focusNode.skipTraversal ||
        context.findAncestorWidgetOfExactType<IconButton>() != null) {
      return KeyEventResult.ignored;
    }
    return focusNode.nextFocus()
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }
}

/// A focus node left out of the traversal that walks between cards: a card
/// that must not be a stop, or an action inside a card reached by arrow right.
class SkipTraversalFocusNode extends FocusNode {
  @override
  bool get skipTraversal => true;
}
