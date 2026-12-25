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

/// 「一次性的玻璃许可」：均衡档下弹窗打开前申请，关闭后必须 release。
class PrismGlassLease {
  PrismGlassLease._(this._policy);

  final PrismGlassPolicy _policy;
  bool _released = false;

  void release() {
    if (_released) {
      return;
    }
    _released = true;
    _policy._releaseTransient();
  }
}

/// 按「档位 + 系统省电模式 + 前后台」决定要不要真跑液态玻璃。
///
/// - 完整：前台且未开省电 → 允许，ultra 质量；
/// - 均衡：默认不跑，只有弹窗等短时浮层通过 [leaseTransient] 临时开一次 standard；
/// - 省电：永远不跑。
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
  int _transient = 0;
  Timer? _timer;

  /// 设置项改完档位后调一下，重新计算状态。
  void refresh() {
    _refreshBattery();
    _update();
  }

  /// 均衡档下，为弹窗这类短暂浮层申请一次标准玻璃；不需要时返回 null。
  PrismGlassLease? leaseTransient() {
    if (Pref.prismGlassLevel != PrismGlassLevel.balanced || !_resumed) {
      return null;
    }
    _transient++;
    _update();
    return PrismGlassLease._(this);
  }

  void _releaseTransient() {
    if (_transient == 0) {
      return;
    }
    _transient--;
    _update();
  }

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
        enabled: active && _transient > 0,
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

  /// 只有「完整」档在前台时才低频查一下省电模式，其余档位零轮询。
  void _syncTimer(PrismGlassLevel level) {
    final needTimer = level == PrismGlassLevel.full && _resumed;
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
