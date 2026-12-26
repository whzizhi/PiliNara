import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

/// 首页顶部 Tab 条的 prism 版本：
///
/// - 少量 Tab（≤4）：prism 的 iOS 风 `SegmentedControl`；
/// - Tab 较多：自动换成横向可滚动的 prism 胶囊条（同样的 surface / 圆角）。
class PrismTabs extends StatelessWidget {
  const PrismTabs({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    if (labels.isEmpty) {
      return const SizedBox.shrink();
    }
    final safeIndex = index.clamp(0, labels.length - 1);
    if (labels.length <= 4) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: prism.SegmentedControl<int>(
          segments: <(int, String)>[
            for (var i = 0; i < labels.length; i++) (i, labels[i]),
          ],
          value: safeIndex,
          onChanged: onChanged,
        ),
      );
    }
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: labels.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) => _PrismTabPill(
          label: labels[i],
          selected: i == safeIndex,
          onTap: () => onChanged(i),
        ),
      ),
    );
  }
}

class _PrismTabPill extends StatelessWidget {
  const _PrismTabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = prism.Theme.of(context).colorScheme;
    return prism.Card(
      radius: 19,
      padding: EdgeInsets.zero,
      isSelected: selected,
      fillsSelection: true,
      // 未选中不画底：去掉分类栏整排的白色胶囊底，只留选中项的主题色胶囊
      fill: Colors.transparent,
      onPressed: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 38),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 14,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? cs.onSurface : cs.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
