import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:PiliPlus/pages/setting/models/dynamics_settings.dart';
import 'package:PiliPlus/prism/prism.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

class DynamicsSetting extends StatefulWidget {
  const DynamicsSetting({
    super.key,
    this.showAppBar = true,
    this.autoOpenKeywordFilter = false,
  });

  final bool showAppBar;
  final bool autoOpenKeywordFilter;

  @override
  State<DynamicsSetting> createState() => _DynamicsSettingState();
}

class _DynamicsSettingState extends State<DynamicsSetting> {
  final list = dynamicsSettings;

  @override
  void initState() {
    super.initState();
    if (widget.autoOpenKeywordFilter) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        for (final item in list) {
          if (item is NormalModel && item.effectiveTitle == '动态关键词过滤') {
            item.onTap?.call(context, () {
              if (mounted) {
                setState(() {});
              }
            });
            break;
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.viewPaddingOf(context);
    final theme = Theme.of(context);
    return PrismPage(
      showAppBar: widget.showAppBar,
      title: '动态流设置',
      body: prism.SectionsView(
        bottom: padding.bottom + 100,
        children: [
          prism.generateSection(items: list.map((item) => item.widget).toList()),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Text(
              '* 屏蔽用户后，该用户发布的动态将不会显示。\n'
              '* 动态流屏蔽用户优先于白名单生效。\n'
              '* 白名单用户与推荐流/评论区共享，白名单优先于带货屏蔽和常规过滤。\n'
              '* 每行一个关键词，每行都是一条独立的正则表达式，命中任一即过滤。\n'
              '* 设置立即生效，刷新动态页面即可看到过滤结果。',
              style: theme.textTheme.labelSmall!.copyWith(
                color: theme.colorScheme.outline.withValues(alpha: 0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
