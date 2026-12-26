import 'package:PiliPlus/http/member.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:PiliPlus/prism/prism_dialog.dart';
import 'package:PiliPlus/prism/prism_settings.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

const _reason = ['头像违规', '昵称违规', '签名违规'];

const _reasonV2 = ['色情低俗', '不实信息', '违禁', '人身攻击', '赌博诈骗', '违规引流外链'];

Future<void> showMemberReportDialog(
  BuildContext context, {
  required Object? name,
  required Object mid,
}) {
  final Set<int> reason = {};
  int? reasonV2;

  return prismShowDialog(
    context: context,
    builder: (context) {
      final theme = Theme.of(context);
      return PrismAlertDialog(
        clipBehavior: Clip.hardEdge,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        titleTextStyle: theme.textTheme.bodyMedium,
        title: Row(
          crossAxisAlignment: .start,
          children: [
            Expanded(
              child: Column(
                spacing: 4,
                crossAxisAlignment: .start,
                children: [
                  Text(
                    '举报: $name',
                    style: const TextStyle(fontSize: 18),
                  ),
                  Text('uid: $mid'),
                ],
              ),
            ),
            // [prism] B2：标题栏小图标按钮改用 prism.IconButton（与 report.dart 一致）。
            prism.IconButton(
              iconSize: 21,
              tooltip: '网页举报',
              onPressed: () => Get.toNamed(
                '/webview',
                parameters: {
                  'url':
                      'https://account.bilibili.com/h5/account-h5/gr/report?navhide=1&targetmid=$mid&${ThemeUtils.themeUrl(theme.isDark)}',
                },
              ),
              icon: const Icon(MdiIcons.web),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [
              const Padding(
                padding: .only(left: 18),
                child: Text('举报内容（必选，可多选）'),
              ),
              // [prism] B2：多选行改 PrismSettingRow + prism.Checkbox（勾选状态由 reason 决定），
              // 不再是 Material ListTile + 手绘 check_box 图标。
              for (var index = 0; index < _reason.length; index++)
                Builder(
                  builder: (context) {
                    final checked = reason.contains(index + 1);
                    void toggle() {
                      if (!checked) {
                        reason.add(index + 1);
                      } else {
                        reason.remove(index + 1);
                      }
                      (context as Element).markNeedsBuild();
                    }

                    // ItemPositionProvider 只给首尾行圆角，不套 generateGroup（不叠第二层玻璃）。
                    return prism.ItemPositionProvider(
                      position: prism.ItemPosition.get(index, _reason.length),
                      child: PrismSettingRow(
                        title: Text(
                          _reason[index],
                          style: const TextStyle(fontSize: 14),
                        ),
                        isSelected: checked,
                        trailing: prism.Checkbox(
                          value: checked,
                          onChanged: (_) => toggle(),
                        ),
                        onTap: toggle,
                      ),
                    );
                  },
                ),
              const Padding(
                padding: .only(left: 18),
                child: Text('举报理由（单选，非必选）'),
              ),
              // [prism] B2：单选行改 PrismSettingRow + prism.Checkbox(isCircle: true)
              // （prism 无 Radio 组件；仍是单选逻辑，点已选项可取消）。
              // 注意：切单选时必须重建整组（用外层 Builder 的 groupContext 标脏），
              // 不能只重建被点的那一行，否则旧选中行仍显示选中、出现两个圆圈。
              Builder(
                builder: (groupContext) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var index = 0; index < _reasonV2.length; index++)
                      Builder(
                        builder: (_) {
                          final checked = index == reasonV2;
                          void toggle() {
                            if (checked) {
                              reasonV2 = null;
                            } else {
                              reasonV2 = index;
                            }
                            (groupContext as Element).markNeedsBuild();
                          }

                          return prism.ItemPositionProvider(
                            position: prism.ItemPosition.get(
                              index,
                              _reasonV2.length,
                            ),
                            child: PrismSettingRow(
                              title: Text(
                                _reasonV2[index],
                                style: const TextStyle(fontSize: 14),
                              ),
                              isSelected: checked,
                              trailing: prism.Checkbox(
                                value: checked,
                                isCircle: true,
                                onChanged: (_) => toggle(),
                              ),
                              onTap: toggle,
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          prism.TextButton(
            onPressed: Get.back,
            child: const Text('取消'),
          ),
          prism.TextButton(
            onPressed: () {
              if (reason.isEmpty) {
                SmartDialog.showToast('至少选择一项作为举报内容');
              } else {
                Get.back();
                MemberHttp.reportMember(
                  mid,
                  reason: reason.join(','),
                  reasonV2: reasonV2 != null ? reasonV2! + 1 : null,
                );
              }
            },
            child: const Text('确定'),
          ),
        ],
      );
    },
  );
}
