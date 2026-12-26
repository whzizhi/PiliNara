import 'package:PiliPlus/prism/prism_glass_level.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter/widgets.dart';

/// 当前玻璃渲染状态，交给 PrismScope 决定 LiquidGlassScope / Host 的开关。
@immutable
class PrismGlassState {
  const PrismGlassState({required this.enabled, required this.ultra});

  /// 是否真的跑 LiquidGlass（模糊 + 着色器）。
  final bool enabled;

  /// 是否用 ultra 质量；false 时用 standard。
  final bool ultra;

  @override
  bool operator ==(Object other) =>
      other is PrismGlassState &&
      other.enabled == enabled &&
      other.ultra == ultra;

  @override
  int get hashCode => Object.hash(enabled, ultra);
}

/// 兼容旧调用点的空许可：现在玻璃按档位常驻，不再需要临时开启/归还。
class PrismGlassLease {
  void release() {}
}

/// 按「档位 + 前后台」决定要不要真跑液态玻璃。
///
/// - 完整（默认）：前台 → 允许，ultra 质量（FlClash 原版观感：折射 / 色散 / 高光全开）；
/// - 标准：前台 → 允许，standard 质量（保留磨砂与边缘，省一点 GPU）；
/// - 省电：永远不跑，纯色圆角兜底。
///
/// 不再读系统省电模式：ColorOS 上该信号不可靠，出现过误关玻璃导致「怎么没有玻璃」的情况；
/// 真要省电由设置里的档位控制。
class PrismGlassPolicy with WidgetsBindingObserver {
  PrismGlassPolicy._() {
    WidgetsBinding.instance.addObserver(this);
    _update();
  }

  static final PrismGlassPolicy instance = PrismGlassPolicy._();

  final ValueNotifier<PrismGlassState> state = ValueNotifier(
    const PrismGlassState(enabled: false, ultra: false),
  );

  bool _resumed = true;

  /// 设置项改完档位后调一下，重新计算状态。
  void refresh() => _update();

  /// 兼容旧调用：玻璃已常驻，返回 null 即可。
  PrismGlassLease? leaseTransient() => null;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final resumed = state == AppLifecycleState.resumed;
    if (resumed == _resumed) {
      return;
    }
    _resumed = resumed;
    _update();
  }

  void _update() {
    // [prism] B2 起单轨：PrismScope 常驻，Pref.flclashStyle 只控制是否叠玻璃层；
    // 关掉它时让 LiquidGlassScope/Host 停用（纯色圆角兜底），不影响 prism 外观。
    if (!Pref.flclashStyle) {
      const off = PrismGlassState(enabled: false, ultra: false);
      if (state.value != off) {
        state.value = off;
      }
      return;
    }
    final level = Pref.prismGlassLevel;
    final next = switch (level) {
      PrismGlassLevel.full => PrismGlassState(
        enabled: _resumed,
        ultra: _resumed,
      ),
      PrismGlassLevel.balanced => PrismGlassState(
        enabled: _resumed,
        ultra: false,
      ),
      PrismGlassLevel.saver => const PrismGlassState(
        enabled: false,
        ultra: false,
      ),
    };
    if (next == state.value) {
      return;
    }
    state.value = next;
  }
}
