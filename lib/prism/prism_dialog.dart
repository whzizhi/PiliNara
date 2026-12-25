import 'package:PiliPlus/prism/prism_glass_policy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

/// FlClash 风格确认框（prism AlertDialog）。
///
/// 均衡档下会临时申请一次标准玻璃，弹窗关闭后立刻归还，不会常驻模糊。
Future<bool> showPrismConfirmDialog({
  required BuildContext context,
  required String title,
  Widget? content,
  String confirmText = '确认',
  String cancelText = '取消',
  bool destructive = false,
  bool dismissible = true,
  VoidCallback? onConfirm,
}) async {
  final lease = PrismGlassPolicy.instance.leaseTransient();
  try {
    final result = await prism.showFloatingDialog<bool>(
      context: context,
      dismissible: dismissible,
      child: prism.AlertDialog(
        title: title,
        destructive: destructive,
        actions: [
          prism.TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelText),
          ),
          prism.TextButton(
            onPressed: () {
              Navigator.of(context).pop(true);
              onConfirm?.call();
            },
            child: Text(confirmText),
          ),
        ],
        child: content,
      ),
    );
    return result ?? false;
  } finally {
    lease?.release();
  }
}
