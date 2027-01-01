import 'package:flutter/rendering.dart'
    show Offset, RenderBox, BoxParentData, BoxHitTestResult, Matrix4;
import 'package:material_ui/material_ui.dart'
    show SlottedContainerRenderObjectMixin;

Offset getOffset(RenderBox child) {
  return (child.parentData as BoxParentData).offset;
}

void setOffset(RenderBox child, Offset offset) {
  (child.parentData as BoxParentData).offset = offset;
}

mixin SlottedLayoutMixin<SlotType>
    on RenderBox, SlottedContainerRenderObjectMixin<SlotType, RenderBox> {
  Iterable<SlotType> get slots;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final type in slots) {
      final child = childForSlot(type);
      if (child == null) continue;
      final bool isHit = result.addWithPaintOffset(
        offset: getOffset(child),
        position: position,
        hitTest: (BoxHitTestResult result, Offset transformed) {
          return child.hitTest(result, position: transformed);
        },
      );
      if (isHit) {
        return true;
      }
    }
    return false;
  }

  // [fix] paint/hitTest 都是按 [getOffset] 平移的，坐标变换（globalToLocal /
  // localToGlobal）也必须带上同样的平移。否则子节点里的 InkWell 水波纹、
  // Tooltip / 长按菜单锚点等会整体偏移（评论页「共N条回复」波纹下移一整个
  // AppBar 高度就是这么来的）。
  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final offset = getOffset(child);
    transform.translateByDouble(offset.dx, offset.dy, 0, 1);
  }
}
