import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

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
    // [prism] B2 起单轨：恒为 prism 玻璃弹窗 + generateGroup/DecorationListItem；
    // 旧的 PrismAlertDialog 回退分支已删除。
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
}
