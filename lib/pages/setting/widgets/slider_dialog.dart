import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

class SliderDialog extends StatefulWidget {
  const SliderDialog({
    super.key,
    required this.value,
    required this.title,
    required this.min,
    required this.max,
    this.divisions,
    this.suffix = '',
    this.precise = 1,
  });

  final double value;
  final Widget title;
  final double min;
  final double max;
  final int? divisions;
  final String suffix;
  final int precise;

  @override
  State<SliderDialog> createState() => _SliderDialogState();
}

class _SliderDialogState extends State<SliderDialog> {
  late double _tempValue;

  @override
  void initState() {
    super.initState();
    _tempValue = widget.value;
  }

  static String _titleText(Widget title) =>
      title is Text ? (title.data ?? '') : '';

  @override
  Widget build(BuildContext context) {
    // [prism] B2 起单轨：恒为 prism 玻璃弹窗 + prism.Slider；
    // 旧的 PrismAlertDialog 回退分支已删除。
    return prism.AlertDialog(
      title: _titleText(widget.title),
      actions: [
        prism.TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        prism.TextButton(
          onPressed: () => Navigator.pop(context, _tempValue),
          child: const Text('确定'),
        ),
      ],
      child: SizedBox(
        height: 48,
        child: prism.Slider(
          value: _tempValue,
          min: widget.min,
          max: widget.max,
          divisions: widget.divisions,
          label:
              '${_tempValue.toStringAsFixed(widget.precise)}${widget.suffix}',
          onChanged: (double value) {
            setState(() {
              _tempValue = value.toPrecision(widget.precise);
            });
          },
        ),
      ),
    );
  }
}
