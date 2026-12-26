import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

// [prism] B2：加载态改用 prism 自带的 ActivityIndicator（沿用历史导出名
// m3eLoading，调用方 const 上下文与 23 个页面无需改动）；尺寸按旧观感取 40。
const Widget m3eLoading = Center(
  child: prism.ActivityIndicator(size: 40, semanticLabel: '加载中'),
);

// [prism] B2：不确定进度条改用 prism 的双 pill 线性进度（保持 const）。
const Widget linearLoading = SliverToBoxAdapter(
  child: prism.LinearProgressIndicator(),
);

const Widget scrollableError = CustomScrollView(slivers: [HttpError()]);

Widget scrollErrorWidget({
  String? errMsg,
  VoidCallback? onReload,
  ScrollController? controller,
}) => CustomScrollView(
  controller: controller,
  slivers: [
    HttpError(
      errMsg: errMsg,
      onReload: onReload,
    ),
  ],
);
