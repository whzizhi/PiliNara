import 'dart:async';

import 'package:PiliPlus/prism/prism_glass_level.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:battery_plus/battery_plus.dart';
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

/// 按「档位 + 系统省电模式 + 前后台」决定要不要真跑液态玻璃。
///
/// - 完整（默认）：前台且未开省电 → 允许，ultra 质量（FlClash 原版观感）；
/// - 标准：前台且未开省电 → 允许，standard 质量（保留磨砂，少些折射细节）；
/// - 省电：永远不跑，纯色圆角兜底。
class PrismGlassPolicy with WidgetsBindingObserver {
  PrismGlassPolicy._() {
    WidgetsBinding.instance.addObserver(this);
    _refreshBattery();
    _update();
  }

  static final PrismGlassPolicy instance = PrismGlassPolicy._();

  final ValueNotifier<PrismGlassState> state = ValueNotifier(
    const PrismGlassState(enabled: false, ultra: false),
  );

  bool _resumed = true;
  bool _batterySaver = false;
  Timer? _timer;

  /// 设置项改完档位后调一下，重新计算状态。
  void refresh() {
    _refreshBattery();
    _update();
  }

  /// 兼容旧调用：玻璃已常驻，返回 null 即可。
  PrismGlassLease? leaseTransient() => null;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final resumed = state == AppLifecycleState.resumed;
    if (resumed == _resumed) {
      return;
    }
    _resumed = resumed;
    if (resumed) {
      _refreshBattery();
    }
    _update();
  }

  Future<void> _refreshBattery() async {
    if (Pref.prismGlassLevel == PrismGlassLevel.saver) {
      return;
    }
    try {
      final saver = await Battery().isInBatterySaveMode;
      if (saver == _batterySaver) {
        return;
      }
      _batterySaver = saver;
      _update();
    } catch (_) {
      // 读不到省电模式时按未开启处理，不影响正常渲染。
    }
  }

  void _update() {
    final level = Pref.prismGlassLevel;
    _syncTimer(level);
    final active = _resumed && !_batterySaver;
    final next = switch (level) {
      PrismGlassLevel.full => PrismGlassState(enabled: active, ultra: active),
      PrismGlassLevel.balanced => PrismGlassState(
        enabled: active,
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

  /// 只有「完整 / 标准」档在前台时才低频查一下省电模式，省电档零轮询。
  void _syncTimer(PrismGlassLevel level) {
    final needTimer = level != PrismGlassLevel.saver && _resumed;
    if (needTimer) {
      _timer ??= Timer.periodic(
        const Duration(seconds: 60),
        (_) => _refreshBattery(),
      );
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }
}
