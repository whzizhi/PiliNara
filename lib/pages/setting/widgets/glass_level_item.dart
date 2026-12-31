import 'package:PiliPlus/prism/prism_glass_level.dart';
import 'package:PiliPlus/prism/prism_glass_policy.dart';
import 'package:PiliPlus/prism/prism_settings.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

/// [prism] B3.8：设置里的「玻璃质感」三档选择，直接把三个按钮摊在设置页上
/// （跟 FlClash 的设置一样），取代原来「FlClash 玻璃质感」开关 +
/// 「玻璃质感」弹窗选择两级入口。
class GlassLevelItem extends StatefulWidget {
  const GlassLevelItem({super.key});

  @override
  State<GlassLevelItem> createState() => _GlassLevelItemState();
}

class _GlassLevelItemState extends State<GlassLevelItem> {
  PrismGlassLevel _level = Pref.prismGlassLevel;

  void _select(PrismGlassLevel level) {
    if (level == _level) return;
    setState(() => _level = level);
    GStorage.setting.put(SettingBoxKey.prismGlassLevel, level.index);
    PrismGlassPolicy.instance.refresh();
  }

  String get _desc => switch (_level) {
    PrismGlassLevel.full => '液态玻璃常驻，折射/色散/高光全开（FlClash 原版观感）',
    PrismGlassLevel.balanced => '磨砂玻璃常驻，保留模糊与边缘，少点折射，省一点 GPU',
    PrismGlassLevel.saver => '关闭玻璃，纯色圆角兜底，最省电',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PrismSettingRow(
          title: const Text('玻璃质感'),
          subtitle: Text(_desc),
          leading: const Icon(Icons.blur_on_outlined),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: prism.SegmentedControl<PrismGlassLevel>(
            segments: <(PrismGlassLevel, String)>[
              for (final level in PrismGlassLevel.values)
                (level, level.shortLabel),
            ],
            value: _level,
            onChanged: _select,
          ),
        ),
      ],
    );
  }
}
