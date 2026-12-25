import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/models/common/setting_type.dart';
import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

class CommonSetting extends StatefulWidget {
  const CommonSetting({
    super.key,
    required this.settingType,
    this.showAppBar = true,
  });

  final bool showAppBar;
  final SettingType settingType;

  @override
  State<CommonSetting> createState() => _CommonSettingState();
}

class _CommonSettingState extends State<CommonSetting> {
  late EdgeInsets padding;
  late List<SettingsModel> settings;

  /// 每组最多多少行（FlClash 的分组卡片不宜太长）。
  static const _maxRowsPerGroup = 6;

  void _initSetting() {
    settings = widget.settingType.settings;
  }

  @override
  void initState() {
    super.initState();
    _initSetting();
  }

  @override
  void didUpdateWidget(CommonSetting oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.settingType != oldWidget.settingType) {
      _initSetting();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    padding = MediaQuery.viewPaddingOf(context);
  }

  /// FlClash 风：长列表按「每 ~6 行一张卡片」重新分组，
  /// WidgetModel（说明 / 自定义块）单独成组不混卡片。
  List<List<SettingsModel>> _groupModels() {
    final groups = <List<SettingsModel>>[];
    var current = <SettingsModel>[];
    void flush() {
      if (current.isNotEmpty) {
        groups.add(current);
        current = <SettingsModel>[];
      }
    }

    for (final model in settings) {
      if (model is WidgetModel) {
        flush();
        groups.add([model]);
        continue;
      }
      current.add(model);
      if (current.length >= _maxRowsPerGroup) {
        flush();
      }
    }
    flush();
    return groups;
  }

  Widget _buildPrismList(bool showAppBar) {
    final groups = _groupModels();
    return prism.SectionsView(
      bottom: padding.bottom + 100,
      children: [
        for (var i = 0; i < groups.length; i++)
          prism.generateSection(
            items: groups[i].map((e) => e.widget).toList(),
            last: i == groups.length - 1,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final showAppBar = widget.showAppBar;
    return SimpleScaffold(
      appBar: showAppBar ? AppBar(title: Text(widget.settingType.title)) : null,
      body: Pref.flclashStyle
          ? _buildPrismList(showAppBar)
          : ListView.builder(
              key: ValueKey(widget.settingType),
              padding: EdgeInsets.only(
                left: showAppBar ? padding.left : 0,
                right: showAppBar ? padding.right : 0,
                bottom: padding.bottom + 100,
              ),
              itemCount: settings.length,
              itemBuilder: (context, index) => settings[index].widget,
            ),
    );
  }
}
