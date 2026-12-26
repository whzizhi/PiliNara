import 'package:PiliPlus/prism/prism_settings.dart';
import 'package:material_ui/material_ui.dart';

/// 弹窗选项行。
///
/// [prism] B2：内部改为 PrismSettingRow（prism 列表行，自带按压高亮与触达高度），
/// 不再依赖 Material InkWell；[onPressed] / [child] 两个构造参数保持不变，
/// 18 个外部调用点无需改动。
class DialogOption extends StatelessWidget {
  const DialogOption({
    super.key,
    this.onPressed,
    this.child,
  });

  final VoidCallback? onPressed;

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    // PrismSettingRow 的 enabled:false 会走 onPressed:null（禁用置灰、不可点），
    // 与 Material InkWell(onTap: null) 的禁用语义对齐；启用时再挂 onTap。
    return PrismSettingRow(
      title: child ?? const SizedBox.shrink(),
      enabled: onPressed != null,
      onTap: onPressed,
    );
  }
}
