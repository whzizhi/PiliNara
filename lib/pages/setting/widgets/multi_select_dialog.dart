import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as prism;
import 'package:PiliPlus/prism/prism_dialog.dart';

class MultiSelectDialog<T> extends StatefulWidget {
  final Iterable<T> initValues;
  final String title;
  final Map<T, String> values;

  const MultiSelectDialog({
    super.key,
    required this.initValues,
    required this.values,
    required this.title,
  });

  @override
  State<MultiSelectDialog<T>> createState() => _MultiSelectDialogState<T>();
}

class _MultiSelectDialogState<T> extends State<MultiSelectDialog<T>> {
  late Set<T> _tempValues;

  @override
  void initState() {
    super.initState();
    _tempValues = widget.initValues.toSet();
  }

  void _toggle(T key) {
    if (_tempValues.contains(key)) {
      _tempValues.remove(key);
    } else {
      _tempValues.add(key);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (Pref.flclashStyle) {
      return prism.AlertDialog(
        title: widget.title,
        actions: [
          prism.TextButton(
            onPressed: Get.back,
            child: const Text('取消'),
          ),
          prism.TextButton(
            onPressed: () => Get.back(result: _tempValues),
            child: const Text('确定'),
          ),
        ],
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 360),
          child: SingleChildScrollView(
            child: prism.generateGroup([
              for (final i in widget.values.entries)
                prism.DecorationListItem(
                  title: Text(i.value),
                  trailing: prism.Checkbox(
                    value: _tempValues.contains(i.key),
                    onChanged: (_) => _toggle(i.key),
                  ),
                  onPressed: () => _toggle(i.key),
                ),
            ]),
          ),
        ),
      );
    }
    return PrismAlertDialog(
      clipBehavior: Clip.hardEdge,
      title: Text(widget.title),
      contentPadding: const EdgeInsets.only(top: 12),
      content: Material(
        type: .transparency,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: widget.values.entries.map((i) {
              return Builder(
                builder: (context) {
                  bool isChecked = _tempValues.contains(i.key);
                  return prism.DecorationListItem(
                    title: Text(
                      i.value,
                      style: theme.textTheme.titleMedium!,
                    ),
                    trailing: prism.Checkbox(
                      value: isChecked,
                      onChanged: (_) {
                        isChecked
                            ? _tempValues.remove(i.key)
                            : _tempValues.add(i.key);
                        (context as Element).markNeedsBuild();
                      },
                    ),
                    onPressed: () {
                      isChecked
                          ? _tempValues.remove(i.key)
                          : _tempValues.add(i.key);
                      (context as Element).markNeedsBuild();
                    },
                  );
                },
              );
            }).toList(),
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
      actions: [
        TextButton(
          onPressed: Get.back,
          child: Text(
            '取消',
            style: TextStyle(
              color: theme.colorScheme.outline,
            ),
          ),
        ),
        TextButton(
          onPressed: () => Get.back(result: _tempValues),
          child: const Text('确定'),
        ),
      ],
    );
  }
}
