import 'package:PiliPlus/common/widgets/custom_height_widget.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart' show tabBarView;
import 'package:PiliPlus/pages/common/common_page.dart';
import 'package:PiliPlus/pages/home/controller.dart';
import 'package:PiliPlus/pages/home/home_preview_scope.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/prism/prism.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.preview = false});

  final bool preview;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends CommonPageState<HomePage>
    with AutomaticKeepAliveClientMixin {
  late ColorScheme _colorScheme;
  final _homeController = Get.putOrFind(HomeController.new);
  final _mainController = Get.find<MainController>();

  @override
  bool get needsCorrection => _homeController.hideTopBar;

  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _colorScheme = ColorScheme.of(context);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    Widget tabBar;
    if (_homeController.tabs.length > 1) {
      // [prism] B2 起单轨：FlClash 风分段 Tab（少 Tab 用 SegmentedControl，多 Tab 用胶囊条），
      // 不再按 Pref.flclashStyle 在 TabBar 与 PrismTabs 间切换。
      tabBar = Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 8),
        child: ListenableBuilder(
          listenable: _homeController.tabController,
          builder: (context, _) => PrismTabs(
            labels: _homeController.tabs.map((e) => e.label).toList(),
            index: _homeController.tabController.index,
            onChanged: _onTabTap,
          ),
        ),
      );
    } else {
      tabBar = const SizedBox(height: 6);
    }
    return HomePreviewScope(
      enabled: widget.preview,
      child: Column(
        children: [
          if (!_mainController.useSideBar && MediaQuery.isPortraitOf(context))
            customAppBar(),
          tabBar,
          Expanded(
            child: onBuild(
              tabBarView(
                controller: _homeController.tabController,
                children: _homeController.tabs.map((e) => e.page).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const double _prismTopBarHeight = 98.0;

  // [prism] B2 起单轨：顶栏恒为 prism 大标题形态，高度固定。
  @override
  double get topBarHeight => _prismTopBarHeight;

  void _onTabTap(int index) {
    final tc = _homeController.tabController;
    feedBack();
    if (tc.index == index) {
      if (Pref.enableCurrentPageRefresh) {
        _homeController.toTopAndRefresh();
      } else {
        _homeController.animateToTop();
      }
      return;
    }
    tc.animateTo(index);
  }

  void _openSearch() {
    Get.toNamed(
      '/search',
      parameters: _homeController.enableSearchWord
          ? {'hintText': _homeController.defaultSearch.value}
          : null,
    );
  }

  Widget _prismSearchCapsule() {
    return SizedBox(
      height: 44,
      child: Obx(
        () => PrismSearchCapsule(
          hint: _homeController.defaultSearch.value,
          onTap: _openSearch,
        ),
      ),
    );
  }

  /// FlClash 原生风顶栏：大标题（当前 Tab）+ 消息/头像 + 圆角搜索胶囊。
  Widget _buildPrismTopBar() {
    const padding = EdgeInsets.fromLTRB(16, 6, 8, 4);
    final child = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: ListenableBuilder(
                listenable: _homeController.tabController,
                builder: (context, _) {
                  final tabs = _homeController.tabs;
                  final idx = tabs.isEmpty
                      ? 0
                      : _homeController.tabController.index.clamp(
                          0,
                          tabs.length - 1,
                        );
                  return Text(
                    tabs.isEmpty ? '首页' : tabs[idx].label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                      color: _colorScheme.onSurface,
                    ),
                  );
                },
              ),
            ),
            msgBadge(_mainController),
            userAvatar(
              colorScheme: _colorScheme,
              mainController: _mainController,
            ),
          ],
        ),
        const SizedBox(height: 4),
        _prismSearchCapsule(),
      ],
    );
    if (_homeController.hideTopBar) {
      if (_mainController.barOffset case final barOffset?) {
        return Obx(
          () {
            final offset = barOffset.value;
            return CustomHeightWidget(
              offset: Offset(0, -offset),
              height: _prismTopBarHeight - offset,
              child: Padding(padding: padding, child: child),
            );
          },
        );
      }
      if (_homeController.showTopBar case final showTopBar?) {
        final bar = Container(
          height: _prismTopBarHeight,
          padding: padding,
          child: child,
        );
        return Obx(() {
          final showSearchBar = showTopBar.value;
          return AnimatedOpacity(
            opacity: showSearchBar ? 1 : 0,
            duration: const Duration(milliseconds: 300),
            child: ClipRect(
              child: AnimatedAlign(
                alignment: Alignment.bottomCenter,
                curve: Curves.easeInOutCubicEmphasized,
                duration: const Duration(milliseconds: 500),
                heightFactor: showSearchBar ? 1 : 0,
                child: bar,
              ),
            ),
          );
        });
      }
    }
    return Container(
      height: _prismTopBarHeight,
      padding: padding,
      child: child,
    );
  }

  // [prism] B2 起单轨：恒为 prism 顶栏；Material 版顶栏与旧 searchBar 已删除
  // （骨架占位此前已随自定义顶栏一起移除，未再被引用）。
  Widget customAppBar() => _buildPrismTopBar();
}

Widget userAvatar({
  required ColorScheme colorScheme,
  required MainController mainController,
}) {
  return Semantics(
    label: "我的",
    child: Obx(
      () {
        if (mainController.accountService.isLogin.value) {
          return Stack(
            clipBehavior: .none,
            children: [
              NetworkImgLayer(
                type: .avatar,
                width: 34,
                height: 34,
                src: mainController.accountService.face.value,
              ),
              Positioned.fill(
                child: Material(
                  type: .transparency,
                  child: InkWell(
                    onTap: mainController.toMinePage,
                    splashColor: colorScheme.primaryContainer.withValues(
                      alpha: 0.3,
                    ),
                    customBorder: const CircleBorder(),
                  ),
                ),
              ),
              Positioned(
                right: -4,
                bottom: -4,
                child: Obx(
                  () => MineController.anonymity.value
                      ? IgnorePointer(
                          child: Container(
                            padding: const .all(2),
                            decoration: BoxDecoration(
                              shape: .circle,
                              color: colorScheme.secondaryContainer,
                            ),
                            child: Icon(
                              size: 14,
                              MdiIcons.incognito,
                              color: colorScheme.onSecondaryContainer,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          );
        }
        return SizedBox(
          width: 38,
          height: 38,
          child: IconButton(
            tooltip: '点击登录',
            style: IconButton.styleFrom(
              padding: .zero,
              backgroundColor: colorScheme.onInverseSurface,
            ),
            onPressed: mainController.toMinePage,
            icon: Icon(
              Icons.person_rounded,
              size: 22,
              color: colorScheme.primary,
            ),
          ),
        );
      },
    ),
  );
}

Widget msgBadge(MainController mainController) {
  return Obx(
    () {
      if (mainController.accountService.isLogin.value) {
        final count = mainController.msgUnReadCount.value;
        final isNumBadge = mainController.msgBadgeMode == .number;
        return IconButton(
          tooltip: '消息',
          onPressed: () {
            mainController
              ..clearUnreadMsg()
              ..lastCheckUnreadAt = DateTime.now().millisecondsSinceEpoch;
            Get.toNamed('/whisper');
          },
          icon: Badge(
            isLabelVisible:
                mainController.msgBadgeMode != .hidden && count != null,
            alignment: isNumBadge
                ? const Alignment(0.0, -0.85)
                : const Alignment(1.0, -0.85),
            label: isNumBadge && count != null ? Text(count) : null,
            child: const Icon(Icons.notifications_none),
          ),
        );
      }
      return const SizedBox.shrink();
    },
  );
}
