import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as prism;
import 'package:PiliPlus/prism/prism_dialog.dart';
import 'package:PiliPlus/prism/prism_settings.dart';
import 'package:prism_ui/icons/glyph_icon.dart' show GlyphIcon;
import 'package:prism_ui/icons/glyphs.dart' show Glyphs;

class SelectDialog<T> extends StatelessWidget {
  final T? value;
  final String title;
  final List<(T, String)> values;
  final Widget? Function(BuildContext context, int index, T value)?
  subtitleBuilder;
  final bool toggleable;

  const SelectDialog({
    super.key,
    this.value,
    required this.values,
    required this.title,
    this.subtitleBuilder,
    this.toggleable = false,
  });

  @override
  Widget build(BuildContext context) {
    final titleMedium = TextTheme.of(context).titleMedium!;
    if (Pref.flclashStyle) {
      final cs = prism.Theme.of(context).colorScheme;
      return prism.AlertDialog(
        title: title,
        actions: [
          prism.TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
        ],
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 360),
          child: SingleChildScrollView(
            child: prism.generateGroup([
              for (var index = 0; index < values.length; index++)
                Builder(
                  builder: (context) {
                    final item = values[index];
                    final selected = item.$1 == value;
                    return prism.DecorationListItem(
                      title: Text(item.$2),
                      subtitle: subtitleBuilder?.call(context, index, item.$1),
                      isSelected: selected,
                      trailing: selected
                          ? Icon(Icons.check, size: 20, color: cs.primary)
                          : null,
                      onPressed: () => Navigator.of(context).pop(item.$1),
                    );
                  },
                ),
            ]),
          ),
        ),
      );
    }
    return PrismAlertDialog(
      clipBehavior: Clip.hardEdge,
      title: Text(title),
      constraints: subtitleBuilder != null
          ? const BoxConstraints.tightFor(width: 320)
          : null,
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      content: Material(
        type: .transparency,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              values.length,
              (index) {
                final item = values[index];
                return PrismSettingRow(
                  title: Text(item.$2, style: titleMedium),
                  subtitle: subtitleBuilder?.call(context, index, item.$1),
                  isSelected: value == item.$1,
                  trailing: value == item.$1
                      ? const GlyphIcon(Glyphs.check, size: 18)
                      : null,
                  onTap: () => Navigator.of(context).pop(
                    toggleable && value == item.$1 ? null : item.$1,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
