import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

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
    // [prism] B2 起单轨：恒为 prism 玻璃选择弹窗（generateGroup + DecorationListItem）；
    // 旧的 PrismAlertDialog / PrismSettingRow 回退分支已删除。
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
                    // [prism] B2：对齐旧 Material 分支的 toggleable 语义：
                    // 再点已选项返回 null（调用方视为无变更/取消）。
                    onPressed: () => Navigator.of(context).pop(
                      toggleable && selected ? null : item.$1,
                    ),
                  );
                },
              ),
          ]),
        ),
      ),
    );
  }
}
