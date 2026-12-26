import 'package:PiliPlus/prism/prism_dialog.dart';
import 'package:PiliPlus/prism/prism_settings.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/icons/glyph_icon.dart' show GlyphIcon;
import 'package:prism_ui/icons/glyphs.dart' show Glyphs;
import 'package:prism_ui/prism_ui.dart' as prism;

Future<bool> showConfirmDialog({
  required BuildContext context,
  required Widget title,
  Widget? content,
  // @Deprecated('use `bool result = await showConfirmDialog()` instead')
  VoidCallback? onConfirm,
}) async {
  // [prism] B2 起单轨：确认框恒走 prism 弹窗，不再按 Pref.flclashStyle 回退 Material。
  // 标题是普通 Text 时用 prism.AlertDialog 的文本标题（居中的 FlClash 确认框）；
  // 标题是任意 Widget / Text.rich / 空文本时交给 PrismAlertDialog 的 titleWidget，
  // 两种路径的内容都由透明 Material 兜底。
  if (title is Text) {
    final titleText = title.data;
    if (titleText != null && titleText.isNotEmpty) {
      return showPrismConfirmDialog(
        context: context,
        title: titleText,
        content: content,
        onConfirm: onConfirm,
      );
    }
  }
  return await prismShowDialog<bool>(
        context: context,
        builder: (context) => PrismAlertDialog(
          title: title,
          content: content,
          actions: [
            prism.TextButton(
              onPressed: Get.back,
              child: const Text('取消'),
            ),
            prism.TextButton(
              onPressed: () {
                Get.back(result: true);
                onConfirm?.call();
              },
              child: const Text('确认'),
            ),
          ],
        ),
      ) ??
      false;
}

// [prism] B2：追番/追剧状态菜单改用 PrismSettingRow 行（不再用 Material ListTile）。
// 行按首尾位置包 ItemPositionProvider 得到连续圆角，但不套 generateGroup
// （generateGroup 会在弹窗玻璃上再叠一层 LiquidGlass，弹窗内不用嵌套玻璃）。
Widget _followRow({
  required Widget title,
  required prism.ItemPosition position,
  bool enabled = true,
  VoidCallback? onTap,
  Widget? trailing,
}) {
  return prism.ItemPositionProvider(
    position: position,
    child: PrismSettingRow(
      title: title,
      enabled: enabled,
      isSelected: !enabled,
      trailing: trailing,
      onTap: onTap,
    ),
  );
}

void showPgcFollowDialog({
  required BuildContext context,
  required String type,
  required int followStatus,
  required ValueChanged<int> onUpdateStatus,
}) {
  const statusItems = [
    (followStatus: 3, title: '看过'),
    (followStatus: 2, title: '在看'),
    (followStatus: 1, title: '想看'),
  ];
  prismShowDialog(
    context: context,
    builder: (context) => PrismAlertDialog(
      title: const Text('追番状态'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < statusItems.length; i++)
            _followRow(
              position: prism.ItemPosition.get(i, statusItems.length + 1),
              enabled: followStatus != statusItems[i].followStatus,
              trailing: followStatus == statusItems[i].followStatus
                  ? const GlyphIcon(Glyphs.check, size: 18)
                  : null,
              title: Text(
                '标记为 ${statusItems[i].title}',
                style: const TextStyle(fontSize: 14),
              ),
              onTap: () {
                Get.back();
                onUpdateStatus(statusItems[i].followStatus);
              },
            ),
          _followRow(
            position: prism.ItemPosition.end,
            title: Text(
              '取消$type',
              style: const TextStyle(fontSize: 14),
            ),
            onTap: () {
              Get.back();
              onUpdateStatus(-1);
            },
          ),
        ],
      ),
    ),
  );
}
