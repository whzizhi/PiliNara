import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/view_insets_safe_area.dart';
import 'package:PiliPlus/pages/search/controller.dart' show DebounceStreamState;
import 'package:PiliPlus/pages/setting/models/dm_settings.dart';
import 'package:PiliPlus/pages/setting/models/dynamics_settings.dart';
import 'package:PiliPlus/pages/setting/models/extra_settings.dart';
import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:PiliPlus/pages/setting/models/play_settings.dart';
import 'package:PiliPlus/pages/setting/models/privacy_settings.dart';
import 'package:PiliPlus/pages/setting/models/recommend_settings.dart';
import 'package:PiliPlus/pages/setting/models/reply_settings.dart';
import 'package:PiliPlus/pages/setting/models/style_settings.dart';
import 'package:PiliPlus/pages/setting/models/video_settings.dart';
import 'package:PiliPlus/prism/prism.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/icons/glyph_icon.dart' show GlyphIcon;
import 'package:prism_ui/icons/glyphs.dart' show Glyphs;
import 'package:prism_ui/prism_ui.dart' as prism;

class SettingsSearchPage extends StatefulWidget {
  const SettingsSearchPage({super.key});

  @override
  State<SettingsSearchPage> createState() => _SettingsSearchPageState();
}

class _SettingsSearchPageState
    extends DebounceStreamState<SettingsSearchPage, String> {
  final _textEditingController = TextEditingController();
  final RxList<SettingsModel> _list = <SettingsModel>[].obs;
  late final _settings = [
    ...extraSettings,
    ...dmSettings,
    ...replySettings,
    ...privacySettings,
    ...recommendSettings,
    ...dynamicsSettings,
    ...videoSettings,
    ...dmSettings,
    ...replySettings,
    ...playSettings,
    ...styleSettings,
  ];

  @override
  void onValueChanged(String value) {
    if (value.isEmpty) {
      _list.clear();
    } else {
      value = value.toLowerCase();
      _list.value = _settings
          .where(
            (item) =>
                item.effectiveTitle.toLowerCase().contains(value) ||
                item.effectiveSubtitle?.toLowerCase().contains(value) == true,
          )
          .toList();
    }
  }

  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PrismPage(
      title: PrismSearchField(
        autofocus: true,
        controller: _textEditingController,
        hintText: '搜索',
        onChanged: ctr!.add,
      ),
      actions: [
        prism.IconButton(
          tooltip: '清空',
          icon: const GlyphIcon(Glyphs.clearField, size: 20),
          onPressed: () {
            if (_textEditingController.text.isNotEmpty) {
              _textEditingController.clear();
              _list.clear();
            } else {
              Get.back();
            }
          },
        ),
      ],
      body: ViewInsetsSafeArea(
        child: Obx(
          () => prism.SectionsView(
            bottom: 90,
            children: _list.isEmpty
                ? const [
                    Padding(
                      padding: EdgeInsets.only(top: 80),
                      child: Center(child: HttpError()),
                    ),
                  ]
                : [
                    prism.generateSection(
                      items: _list.map((e) => e.widget).toList(),
                    ),
                  ],
          ),
        ),
      ),
    );
  }
}
