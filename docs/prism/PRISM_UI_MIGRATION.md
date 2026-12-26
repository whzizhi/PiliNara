# PiliNara × prism_ui（FlClash 风格）改造说明

基线：PiliNara `main`（commit `661ebe4`，tag `2.2.2`）
UI 库：`chen08209/prism_ui` @ `c661c8040033daac613f12e8bedae0f4d061e69f`（FlClash 同款，GPL-3.0，与 PiliNara 许可兼容）

## 交付物（本目录）

| 文件 | 说明 |
|---|---|
| `flclash-style.patch` | unified diff，共 164 个文件：16 个 `lib/prism/*` + 148 个修改现有文件（含 `android/app/src/main/AndroidManifest.xml`、`pubspec.yaml`、`analysis_options.yaml` 等） |
| `prism_ui-glass.patch` | vendored `plugins/prism_ui` 的 5 个文件改动（卡片/列表组/芯片/弹窗的玻璃支持），需要跟 `prism_ui-c661c80.tar.gz` 一起用 |
| `prism_ui-c661c80.tar.gz` | vendored 的 `plugins/prism_ui`（166 文件，含 LICENSE / NOTICE / VENDORED.md） |
| `lib/prism/*.dart` | patch 里新增的 15 个文件，方便直接阅读 |

## 应用方式

```bash
cd PiliNara
tar -xzf prism_ui-c661c80.tar.gz        # 解出 plugins/prism_ui
git apply --check flclash-style.patch && git apply flclash-style.patch
flutter pub get
flutter analyze
# 构建走仓库自带的 workflow / 本地 Flutter 补丁流程（lib/scripts/*.patch）
```

`git apply --check` 已在干净 clone 上验证通过。

## 首期已实现

1. **主题桥接** `lib/prism/prism_theme.dart`
   - 从 Material 主题单向派生 `prism.ThemeData`：`seedColor = colorScheme.primary`、`brightness`、`ColorStyle.vivid`、字体跟随 `Pref.appFont`；按 (primary, brightness) 缓存。
2. **作用域** `lib/prism/prism_scope.dart`
   - 挂在 `GetMaterialApp.builder` 内层（`BackDetector` 里），提供 `prism.Theme → ViewScope → MeasureScope(跟随 textScaler) → ListTextScope → LiquidGlassScope → LiquidGlassHost`。
   - `Pref.flclashStyle == false` 时直接返回 `child`，零开销回退原外观。
3. **玻璃档位与功耗策略** `prism_glass_level.dart` / `prism_glass_policy.dart`
   - `完整(full)`：仅前台且非系统省电模式时启用 LiquidGlass，`quality = ultra`；每 60s 查一次 `battery_plus` 的省电模式；退后台自动关。
   - `均衡(balanced，默认)`：常驻界面不开玻璃；弹窗 / Sheet 打开期间 `leaseTransient()` 临时启用 standard 玻璃，关闭即释放（每屏同时最多一层模糊）。
   - `省电(saver)`：永不启用玻璃、不轮询电池。
4. **底部导航 Dock** `lib/prism/prism_dock.dart` + `lib/pages/main/view.dart`
   - 用 `prism.NavigationDock` 悬浮胶囊底栏替换原底栏；首页 / 动态 / 我的 glyph 手绘（`prism_glyphs.dart`）；
   - 动态 tab 未读角标支持数字 / 红点 / 隐藏（跟随 `Pref.dynamicBadgeMode`）；保留原 `setIndex` 切页、隐藏/吸底外层动画逻辑。
5. **确认弹窗** `lib/prism/prism_dialog.dart` + `common/widgets/dialog/dialog.dart`
   - `showConfirmDialog` 在开关开启且 `title` 是 `Text` 时走 prism `showFloatingDialog` + `AlertDialog`（取消 / 确认），其余情况仍走原 Material 实现。
   - 弹窗打开期间借用临时玻璃档位，关闭 `finally` 释放。
6. **Sheet 包装** `lib/prism/prism_sheet.dart`
   - `showPrismSheet<T>()` + `PrismSheetFrame`（拖拽把手 + 可选标题）已就绪，等待接入现有弹层调用点。
7. **中文本地化** `lib/prism/prism_l10n.dart`
   - 实现 `prism.UiLocalizations` 的 20 条文案，`PrismL10nDelegate` 注册进 `GetMaterialApp.localizationsDelegates`。
8. **设置项** `lib/pages/setting/models/style_settings.dart`
   - 「外观设置」新增：「FlClash 风格外观」开关（默认开，需重启生效）+「玻璃质感」三档选择（完整 / 均衡 / 省电）。
   - 存储键：`SettingBoxKey.flclashStyle`、`SettingBoxKey.prismGlassLevel`（`utils/storage_key.dart` / `utils/storage_pref.dart`）。
9. **全局 Material 皮肤** `lib/utils/theme_utils.dart`
   - 开关开启时对 light / dark 主题套 `_flclashStyle()`：AppBar 透明、卡片圆角 16 + 细描边、Dialog 圆角 28、BottomSheet 大圆角、PopupMenu 20、ListTile 14、SnackBar floating、填充/描边/文字按钮圆角 16 去阴影、Chip 12。

## 首期还没做的（下一阶段待接）

- 现有 bottom sheet 调用点批量切到 `showPrismSheet`（包装已写好，尚未接入页面）
- popup / context 菜单包装（`prism_menu`）
- 核心页面精修：首页 / 热门 / 动态、我的、设置、搜索、播放页外壳
- 顶部栏大标题折叠、路由转场（播放器内不动）
- 真机回归 + 功耗实测（本机无法编 APK，见下）

## 验证记录（如实）

- **环境**：aarch64 Android + proot(Debian)；arm64 Dart SDK 3.14.2 借助 Debian glibc 运行；Flutter framework 3.50.2 源码。本机**没有 Android SDK / NDK / JDK，无法编译 APK**。
- **pub get**：本机 proot 文件系统（l2s 层）会让 pub 的 git mirror 克隆写 pack 后 rename 失败（`bad object`）。验证时改为：每个 git 依赖浅克隆到 `/root/work/deps` → 临时把 pubspec 的 git 依赖改成 `path` 并加 `dependency_overrides` 覆盖传递 git 依赖 → `dart pub get` 成功。**这只是本地验证手段，临时改动未进入 patch**；交付的 `pubspec.yaml` 只新增了 `prism_ui: path: plugins/prism_ui`。
- **`dart analyze lib/prism`**：`No issues found!`（在完整依赖 + 真实 prism_ui 下）。
- **全包对比**：改造后 305 条 issue，未改造基线 305 条，去掉行列号归一后**逐条完全一致（0 新增）**。这 305 条是 PiliNara 依赖对 Flutter SDK 打补丁的既有噪音（`MediaQuery.isPortraitOf`、`NavigationDrawer.flex`、`TabBarView.scrollDirection` 等），本机 Flutter 是未打补丁源码，正常 CI（`.github/workflows/android.yml`）会处理。
- **patch**：在干净 clone 上 `git apply --check` 通过。

## 后续合并上游

- `lib/prism/` 是独立新目录；改过的 9 个现有文件都带 `// [prism]` 标记。
- 上游更新后：`git apply -3 flclash-style.patch`，或按标记手工合，冲突点集中在 4 处：`main.dart`（builder / localizationsDelegates）、`pages/main/view.dart`（`_bottomNav`）、`common/widgets/dialog/dialog.dart`（`showConfirmDialog` 开头）、`utils/theme_utils.dart`（`getThemeData` 末尾）。
- prism_ui 更新：从 `chen08209/prism_ui` 取新 commit 替换 `plugins/prism_ui`（保留 LICENSE / NOTICE），注意 `NavigationDock` / `AlertDialog` / `showSheet` / `Theme` API 是否变化。

## 七、手机端测试包（云端构建，2026-12-25）

手机内直接跑 Gradle 构建在 `assembleDebug` 阶段被系统 OOM 终止（`org.gradle.jvmargs=-Xmx4G` 而当时可用内存约 2.4G），且还需下载 NDK 等约 1GB 依赖。
改用 GitHub Actions 云端编译：

- `cicd/prism-debug.yml` → 仓库 `.github/workflows/prism-debug.yml`
- `flclash-style.patch` → 仓库根目录
- workflow 会自动 clone PiliNara 2.2.2、应用 patch、从 FlClash 锁定 commit `c661c8040033daac613f12e8bedae0f4d061e69f` 拉取 `plugins/prism_ui`、跑官方 `patch.ps1 android` 与 `build.ps1 android`，产出 debug APK（arm64-v8a，包名 `com.example.pilinara.debug`）上传 Artifact 并发布到 tag `prism-test` 的 Release。
- 操作步骤详见 `cicd/README.md`；手机里本次构建产生的缓存（`/root/.gradle`、SDK/JDK 安装包等）已清理。

## 八、第二阶段：全量 FlClash 化（v2，2026-12-25）

第一版 APK 用户反馈「很一般」，确认三个方向（弹层全量换 SnapSheet、首页大标题 + 搜索胶囊 + 分段 Tab、设置页可重排）后，本轮把首期「还没做」的清单基本清空：

1. **新增 prism 包装**（`lib/prism/` 新增 4 个文件 + 重写 `prism_sheet.dart`）
   - `prism_sheet.dart`：重写 `prismModalSheet<T>()`，参数表对齐 `showModalBottomSheet`；开关开启时走 `prism.showSheet`（SnapSheet 原生拖拽、圆角、遮罩、跟随主题），带 `SheetDragHandle`；关闭开关原样回退 Material `showModalBottomSheet`。打开期间借用 `PrismGlassPolicy.leaseTransient()` 临时玻璃，关闭释放。
   - `prism_menu.dart`：`showPrismMenu<T>()` 对齐 `showMenu` 参数，开关开启时强制 `elevation: 0`、去阴影 / 表面染色，菜单本身由主题统一成 FlClash 圆角面板。
   - `prism_fields.dart`：`PrismSearchCapsule`（首页圆角搜索胶囊，点按跳搜索页）、`PrismSearchField`（搜索页输入框，包 `prism.SearchField`）。
   - `prism_tabs.dart`：`PrismTabs`，≤4 个 Tab 用 `SegmentedControl`，>4 个用横向胶囊条。
   - `prism_settings.dart`：`PrismSettingRow`（`DecorationListItem` 封装，统一分组大卡片圆角 / 分隔线）、`PrismSettingSwitch`、`prismChevron`。
2. **设置页可重排**
   - 设置首页 `pages/setting/view.dart`：顶部「搜索设置」胶囊；按 `播放与内容 / 推荐与动态 / 外观与接口 / 账号与隐私（含切换账号、退出登录）/ 数据与关于` 分组大卡片展示。
   - 二级设置页 `pages/setting/common_setting.dart`：按连续 6 行自动断组渲染大卡片。
   - `switch_item` / `normal_item` / `popup_item` 在开关开启时输出 `PrismSettingRow`；`select_dialog` / `multi_select_dialog` / `slider_dialog` / `dual_slider_dialog` 弹窗改用 `prism.AlertDialog` + prism 列表 / Checkbox / Slider。
   - 设置搜索页在开关开启时改为整卡分组列表（不再是 2 列网格）。
3. **首页 FlClash 原生风**
   - 顶栏 `_buildPrismTopBar`：当前 Tab 标签作 26pt 大标题 + 消息角标 / 头像 + 圆角搜索胶囊；保留原有 `hideTopBar` 折叠、barOffset 滚动联动三分支（高度 98）。
   - Tab 栏换成 `PrismTabs` 分段控件；点当前 Tab 刷新 / 回顶，切 Tab `animateTo`。
   - `common_page.dart` 新增可覆写 `topBarHeight` getter，折叠 clamp 跟随首页新高度。
4. **弹层 / 菜单 / 搜索框全量替换**
   - `showModalBottomSheet` → `prismModalSheet`：31 处调用 / 27 个文件；`showMenu` → `showPrismMenu`：7 个文件（图片网格、图片查看器、下载菜单、直播 SC / 聊天面板、私信列表 / 详情）。
   - 4 处 `DraggableScrollableSheet` 面板（收藏夹、@ 列表、话题选择、动态发布）改由 `PrimaryScrollController.maybeOf(context)` 交给 SnapSheet 的滚动控制器接管。
   - 搜索页 / 设置搜索页标题输入框切 `PrismSearchField`；`theme_utils.dart` 追加 `tabBarTheme / inputDecorationTheme / navigationBarTheme`。
5. **本地校验**
   - `dart analyze lib`：307 issues，全部为 PiliNara 依赖已打补丁 Flutter SDK 的既有基线噪音（`MediaQuery.isPortraitOf / shortestSideOf`、`memCacheWidth` 等，本机 Flutter 是未打补丁源码）；本次新增 0 条。改动相关文件单独 analyze（如 `lib/pages/settings_search/view.dart`）输出 `No issues found!`。
6. **云端增量推送与构建**
   - `whzizhi/PiliNara@prism-test`：v1 `e7cf62ef` → v2 `cab93193f5e6d2eeb10949c8e967ce740b68269e`（增量 61 个文件），dispatch `build.yml`（run `51801313613`，success）。
   - 产物：`PiliNara_android_2.2.2-cab93193f+6346_arm64-v8a.apk`（27,114,043 字节），已复制到 `/sdcard/Download/PiliNara_android_2.2.2-prism-v2_arm64-v8a.apk`。

## 九、第三阶段：液态玻璃/磨砂真正打开（v3，2026-12-25）

用户确认 v2 已生效（版本号 `2.2.2-cab93193f+6346`、设置分组大卡片已出现），但指出「还是和原版不一样，原版有液态玻璃、磨砂」。排查原因：v2 的 `PrismGlassPolicy` 默认档是 `balanced`，只在弹窗/Sheet 期间临时借光，主界面常驻玻璃是关的；且 prism_ui 的 `LiquidGlassHost` 质量参数一直没到 `ultra`。

1. **玻璃档位重定义** `lib/prism/prism_glass_level.dart` / `lib/utils/storage_pref.dart`
   - 枚举仍是 `full / balanced / saver`（index 0/1/2 不变，旧存储值不失效），只改文案与语义：
     - `完整（液态玻璃）`：前台且非系统省电模式时，常驻 `quality = ultra`（Dock、分段 Tab、按钮、开关、对话框、Banner、Popup 等 prism 组件全部走 shader 液态玻璃）。
     - `标准（磨砂）`：常驻 `quality = standard`（降级为 BackdropFilter 磨砂，功耗更低）。
     - `省电（关闭）`：玻璃全关，不轮询电池。
   - `prismGlassLevel` 默认值由 `balanced` 改为 `full`（未存过设置的新装/清数据用户默认直接出液态玻璃；老用户若存过 1 则按「标准磨砂」常驻）。
2. **策略重写** `lib/prism/prism_glass_policy.dart`
   - `full`：always `ultra`，受 `Battery().isInBatterySaveMode` 约束——系统开省电模式时整体关闭；退后台自动关；每 60s 轮询仅在「前台 && 非 saver」时运行。
   - `balanced`：always `standard`；`saver`：off。
   - `leaseTransient()` 保留签名并改为返回 `null` 的空实现（兼容 `prism_dialog.dart` / `prism_sheet.dart` 的旧调用），去掉 `SchedulerBinding` 依赖。
3. **新增磨砂底板** `lib/prism/prism_frosted.dart`
   - `PrismFrosted`：`BackdropFilter(ImageFilter.blur(sigma: 22))` + `surfaceContainerHigh`（α 0.58）+ hairline 边，参数 `radius / padding / fill / border / blur` 可调。
   - 用 `ValueListenableBuilder<PrismGlassState>` 跟随玻璃开关：玻璃关闭时退化纯色 α 0.94，不挂 BackdropFilter（省电）。
4. **搜索入口上玻璃** `lib/prism/prism_fields.dart`
   - `PrismSearchCapsule`：外层 `PrismFrosted` + `prism.Card(fill: Colors.transparent)`（首页 / 设置首页的搜索胶囊）。
   - `PrismSearchField`：外层 `PrismFrosted` + `prism.SearchField(fill: Colors.transparent)`（搜索页 / 设置搜索页输入框）。
   - `prism.dart` 导出 `prism_frosted.dart`。
5. **本地校验**
   - `dart analyze lib/prism` → `No issues found!`（EXIT=0）。
6. **云端增量推送与构建**
   - 改动 6 个文件：新增 `prism_frosted.dart` + 修改 `prism_fields.dart / prism_glass_level.dart / prism_glass_policy.dart / prism.dart / storage_pref.dart`。
   - `whzizhi/PiliNara@prism-test`：v2 `cab93193` → v3 `4ef598f2f67b5a706852372c3d469fed8a4ed81f`，dispatch `build.yml`（run `51808845817`，success）。
   - 产物：`PiliNara_android_2.2.2-4ef598f2f+6347_arm64-v8a.apk`（27,114,291 字节），已复制到 `/sdcard/Download/PiliNara_android_2.2.2-prism-v3_arm64-v8a.apk`。
   - `flclash-style.patch` 已用 v3 覆盖（78 文件）。
7. **后续可加玻璃面（未做，等验收）**
   - 首页顶部大标题栏 / 底部弹层内容面板 / 菜单（Material `showMenu` 路径的 7 处以外）还可以继续套 `PrismFrosted`；如需更接近 FlClash 原版的全屏玻璃，可把 `PrismFrosted` 扩到播放页外壳与侧栏。

## 十、第四阶段：Impeller + 真 prism 玻璃（v4，2026-12-26）

用户反馈 v3 仍看不到「完整液态玻璃」，要求完全照 FlClash：背景要有玻璃折射或磨砂。排查出根因：

- **`android/app/src/main/AndroidManifest.xml` 里 `io.flutter.embedding.android.EnableImpeller = false`**（上游 PiliNara/PiliPlus 一直关着）。Flutter 在 Skia 后端下 `ImageFilter.isShaderFilterSupported == false`，prism_ui 的 `liquid_glass.frag` 着色器会被整个跳过（`_GlassProgram.request` 直接返回 null），所有 LiquidGlass 面板只剩很淡的 Skia 霜化回退，没有任何折射 / 色散 / 高光——这就是「怎么调都看不出 FlClash 味」的直接原因。FlClash 自己跑的就是 Impeller + 同一套着色器。
- 另外 v3 的 `PrismGlassPolicy` 还读了 `battery_plus` 的 `isInBatterySaveMode`（ColorOS 上该信号不可靠），可能把玻璃误关。

1. **开启 Impeller** `android/app/src/main/AndroidManifest.xml`
   - `EnableImpeller` 由 `false` 改为 `true`（自带注释 `[prism]`）。→ prism 的 Dock（折射/色散/透镜）、分段 Tab、开关、对话框、Popup、Banner 等全部走 `liquid_glass.frag` 真着色器；「液态玻璃」的折射与高光这时才真正出现。
   - 若某台机器上视频播放（media_kit external texture）出现黑屏/花屏，把这一行改回 `false` 即可回退（代价只是失去折射、保留磨砂）。此项没有运行时开关（manifest 级）。
2. **玻璃策略简化** `lib/prism/prism_glass_policy.dart`
   - 删掉 `battery_plus` 省电模式轮询与 60s 定时器（去依赖、避免误关）；只按「档位 + 前后台」决定：`full` 前台 → enabled + ultra，`balanced` 前台 → enabled + standard，`saver` → 关。
3. **`PrismFrosted` 换成 prism 的 LiquidGlass 面板** `lib/prism/prism_frosted.dart`
   - 不再用裸 `BackdropFilter`：接进 `LiquidGlassScope / LiquidGlassHost`，跟 Dock / 对话框共用同一套捕获与着色器。
   - `pill: true`（搜索胶囊 / 搜索框）走 `LiquidGlassStyle.pill`（haze 磨砂）；普通卡片走 `LiquidGlassStyle(tint 0.62, blur 12, saturation 2.0, refraction 24, bevel 12, rim 0.28, hairline 0.25 …)`。
   - 玻璃档位为「省电」或退后台时退化为不透明纯色圆角（不挂任何捕获）。
   - `lib/prism/prism_fields.dart`：`PrismSearchCapsule` / `PrismSearchField` 的 `PrismFrosted` 加 `pill: true`。
4. **本地校验**：`dart analyze lib/prism` → `No issues found!`。
5. **云端增量推送与构建**
   - 改动 4 个文件：`android/app/src/main/AndroidManifest.xml`、`lib/prism/prism_glass_policy.dart`、`lib/prism/prism_frosted.dart`、`lib/prism/prism_fields.dart`。
   - `whzizhi/PiliNara@prism-test`：v3 `4ef598f2` → v4 `fd2c954df2b758207072cef3876f7805f9f40112`，dispatch `build.yml`（run `51813883292`，success）。
   - 产物：`PiliNara_android_2.2.2-fd2c954df+6348_arm64-v8a.apk`（27,113,003 字节）；用 `/sdcard/MT2/keystore/whzizhi.jks`（alias `whzizhi`，证书 SHA256 `fed55eaf…d285b8`）签 v1+v2+v3 后得到 `/sdcard/Download/PiliNara_android_2.2.2-prism-v4_arm64-v8a_sign.apk`（27,170,102 字节）。
   - `flclash-style.patch` 已用 v4 覆盖（79 文件）。
6. **仍需注意**：prism 的页面/卡片本身（`Card`、分组卡片、Sheet 面板）在 FlClash 里就是不透明浅灰表面，玻璃只用在悬浮层（Dock / 顶栏按钮 / 搜索 / 分段 / 菜单 / 弹窗 / 开关）。若要连卡片也变玻璃，需要改 vendored `plugins/prism_ui` 里的 `Card/PressSurface`，属于偏离 FlClash 原版的设计，暂未做。


## 十一、第五阶段：卡片玻璃化 + Material 弹窗/主题 prism 化（v5，2026-12-26）

用户确认「要改卡片绘制，完全照着 FlClash 来」，并指出界面还有很多混用 MD3 的痕迹。本轮把 prism 自己的卡片也接上液态玻璃，并把 Material 侧最扎眼的 MD3 残留成批换成 prism。

### 1. vendored `prism_ui` 改卡片绘制（`prism_ui-glass.patch`，5 文件）
- `card.dart`：`Card` 新增 `glass`（null = 跟 `LiquidGlassScope`）。开启时卡面交给 `LiquidGlass(style: tint 0.62 / blur 12 / saturation 2 / refraction 24 / bevel 12 / rim 0.28 / hairline 0.25…)`，`PressSurface` 的 fill 置透明保留按压 ink；关掉、选中实心（`fillsSelection`）、错误态或调用方自带透明底时退回原来的不透明卡面。
- `list.dart`：`generateGroup` 把整组列表行包进一层 `LiquidGlass`（圆角 `AppCorner.listGroup` + 同一套参数），通过 `_ListGroupGlass` 告知组内行；`generateSection / SectionsView` 安上玻璃。
- `list_selected.dart`：`DecorationListItem` 的行卡 `glass: false`，在组玻璃里时 `fill` 透明（只留按压高亮）。
- `chip.dart`：芯片卡 `glass: false`（密集小控件不折射）。
- `dialog.dart`：`AlertDialog` 新增 `titleWidget`（允许 Material 的 Widget 标题直接丢进来）。
- 效果：设置页 / 设置搜索页的每个分组是一整块磨砂玻璃卡；应用层 `PrismCard` 也是同款玻璃。

### 2. 应用层：Material `Card` → `PrismCard`
- 新增 `lib/prism/prism_card.dart`（对齐 `Card` 的 shape / margin / color / radius），内层 `PrismFrosted` + 透明 `Material`，旧 `InkWell` 照常。
- 26 处 Material `Card(`（视频卡、直播卡、PGC 卡、动态投票、AI 设置、日志、列表编辑器等）全部换成 `PrismCard`；`prism.dart` 导出。

### 3. 应用层：Material 弹窗 → prism 玻璃弹窗（~89 文件）
- `lib/prism/prism_dialog.dart` 新增：
  - `PrismAlertDialog`（参数对齐 Material `AlertDialog`：title / content / actions / constraints…；渲染交给 `prism.AlertDialog`，标题是 Text 时取文本、否则走 `titleWidget`，content/actions 各垫一层透明 `Material` 以便旧的 TextField / TextButton 照常工作）。
  - `prismShowDialog<T>()`（开着 FlClash 风格时走 `prism.showFloatingDialog` 玻璃路由，否则原样回退 Material `showDialog`）。
- 脚本批量替换：`showDialog(` → `prismShowDialog(`、`AlertDialog(` → `PrismAlertDialog(`，并补 import（含 2 个 `part of` 的宿主库）。

### 4. 主题层清 MD3 残留（`lib/utils/theme_utils.dart` `_flclashStyle`）
- 补上 `switchTheme / checkboxTheme / radioTheme / sliderTheme / progressIndicatorTheme / tooltipTheme / iconButtonTheme`：开关和滑块的 M3 描边、胶囊高亮去掉，统一圆角 + primary 主色。
- `prism_glass_policy.dart`：`Pref.flclashStyle == false` 时强制关玻璃（避免关闭 FlClash 风格后 `PrismCard` 还去找 LiquidGlassScope）。

### 5. 本地校验与构建
- `dart analyze lib/prism plugins/prism_ui/lib` → 仅 prism 自带 `selection_mark.dart` 一条预存 info，无 error。
- `dart analyze lib/utils/theme_utils.dart` → `No issues found!`。
- 全量 `dart analyze lib` 的 error 均为本地 Flutter/material_ui 版本差异造成的预存错（`MediaQuery.isPortraitOf`、`memCacheHeight` 等），新增的 `PrismCard / PrismAlertDialog / prismShowDialog` 零命中。
- 推送：`whzizhi/PiliNara@prism-test` v4 `fd2c954df` → 首版 `9bf39c5d`（run `51817870255` 失败：3 处 multiline import 插行位置 + `prismShowDialog` 缺 `requestFocus`）→ `ba67978b` → 最终 `1827ce6506187c4b28d4b03e97b98d9753f64d5d`（330 候选、120 文件，含 5 个 `plugins/prism_ui` 文件），dispatch `build.yml` run `51818679297` **success**。
- 产物：`PiliNara_android_2.2.2-1827ce650+6351_arm64-v8a.apk`（27,113,583 字节）；用 `whzizhi.jks` 签 v1+v2+v3 后得 `/sdcard/Download/PiliNara_android_2.2.2-prism-v5_arm64-v8a_sign.apk`（27,170,102 字节），已调 `system_tools:install_app` 拉起系统安装器。
- patch 已同步：`flclash-style.patch`（164 文件 / 274,015 字节）+ `prism_ui-glass.patch`（8,205 字节）到 workspace 与 `/sdcard/Download/prism-ci/`。

## 十二、第六阶段：弹出菜单接入 FlClash 玻璃（v6，2026-12-26）

用户看过 v5 后回复「可以，很不错。那就把菜单也改了」。本轮把残留的 Material `showMenu` 全部接到 prism 自己的锚点弹出路由上。

### 1. `lib/prism/prism_menu.dart` 重写
- 开 `flclashStyle` 时：把调用方传的 Material `PopupMenuEntry` 列表映射成 prism 的 `PopupMenu`（`lib/prism_menu.dart` 里原来的 `showPrismMenu` 只是把 Material `showMenu` 的 elevation 压成 0，还是实色 MD3 浮层）。
- 路由用 prism 自己的 `AnchoredPopupRoute` + `PopupPlacement.belowPoint` + `PopupMenu`：跟 prism 的 `ContextMenuRegion` 同一套（玻璃 platter 从点位弹开、菜单项 `PressRegion` 按压回弹、满 7 项自动滚动）。
- 锚点换算：Material 的 `RelativeRect`（相对 overlay 的 left/top）→ 在 navigator 坐标系里取点 `Rect.fromLTWH(x, y, 0, 0)`；用 `prism.sheetNavigatorOf(context)`（`useRootNavigator: true` 时走 root）。
- 条目映射规则：
  - `CustomPopupMenuItem<T>` / Material `PopupMenuItem<T>` → `prism.PopupMenuItem(label, detail, danger, checked, onPressed)`。
  - 文字从 child 里递归扒：`Text / RichText / Row / Column(Flex) / Padding / SizedBox / Align / Expanded` 等，还有 `Obx`（调一次它的 builder 取当前值）。Row 里多个文本第一段当 label、后面的当 `detail`（菜单右侧小字，比如登录菜单的 `+86`）。
  - `Text.style.color == colorScheme.error` → `danger: true`（删除类菜单项用红字）。
  - `enabled: false` → `onPressed: null`（prism 自动降透明度 + 不可点）。
  - 选中态：`initialValue` 或 `CustomPopupMenuItem.selected` → `checked`（右侧对勾）。
  - `CustomPopupMenuDivider / PopupMenuDivider` → 下一项带 `PopupMenuSection()`（组间分隔线）。
  - 返回值：prism 的 `_select` 是 `pop()` 不带 result 再跑回调，所以用 `Completer<T?>` 在 `onPressed` 里先 `complete(value)` 再调原 `onTap`；退出未选中则 complete(null)。
  - 认不出来的条目（自定义整块面板，如播放器的 `_SubtitleSelectPanel`）或扒不出文字的 → 整单退回 Material `showMenu`（elevation 仍为 0）。
- 关掉 `flclashStyle` → 原样 Material `showMenu`。

### 2. 覆盖面（全部 Material 菜单入口）
- `lib/common/widgets/flutter/popup_menu.dart` 的 `showStaticPositionMenu`：开 `flclashStyle` 时直接转 `showPrismMenu`，所以 `StaticPopupMenuButton`（视频页/下载页/播放器/设置等全应用的菜单按钮）全走 prism。
- 7 个直接调 `showPrismMenu` 的文件（13 处）：图库长按菜单、图片查看器、下载「更新」菜单、SC 卡片菜单、直播弹幕菜单、设置 `PopupListTile` 的枚举菜单、私信/私信详情菜单 —— 自动换成 prism。
- 剩下 3 处直接用的 Material `PopupMenuButton`（`article_list/view.dart` 排序、`page_order_btn_mixin.dart` 页码顺序、`video/widgets/header_control.dart` 字幕导出格式）换成 `StaticPopupMenuButton`，一并进 prism。
- 全库已无 `PopupMenuButton` / 裸 `showMenu` 调用（除 `prism_menu.dart` 的回退分支与 forked `showStaticPositionMenu` 的回退分支）。

### 3. 本地校验与构建
- `dart analyze` 改动 5 文件 → `No issues found!`。
- 推送：`whzizhi/PiliNara@prism-test` v5 `1827ce65` → v6 `e28c4fb64f517d794417fa0fbcd299d2af7f8bb3`（333 候选、只传 5 个变化文件），dispatch `build.yml` run `51860083635` **success**。
- 产物：`PiliNara_android_2.2.2-e28c4fb64+6352_arm64-v8a.apk`（27,112,299 字节，artifact `17878370781`）；`whzizhi.jks` 签 v1+v2+v3 → `/sdcard/Download/PiliNara_android_2.2.2-prism-v6_arm64-v8a_sign.apk`（27,170,102 字节，证书 SHA256 `fed55eaf…d285b8`），已拉起系统安装器。
- patch 已刷新：`flclash-style.patch` 167 文件 / 283,921 字节（workspace 与 `/sdcard/Download/prism-ci/`）；`prism_ui-glass.patch` 不变。

## 十三、第七阶段：修菜单弹出时边缘亮闪（v7，2026-12-26）

用户装完 v6 反馈：设置里点菜单、进入二级菜单时，边缘会突然亮一下，然后再暗下来。

### 1. 根因
- vendored `plugins/prism_ui/lib/popup.dart` 的 `_buildPopup` 里，`_PopupMorph` 的玻璃参数是 `from: LiquidGlassStyle.regular(colorScheme)` → `to: LiquidGlassStyle.menu(colorScheme)`。
- `regular` 自带亮边（`rim: 0.28 / rimWidth: 1.2 / rimTail: 0.17 / rimFocus: 1 / rimAdded: 0.38`，亮色还带 `hairline: 0.25`），而 `menu` 的 `rim` 是 0。
- 开屏时 `_paintFrame` 用 `LiquidGlassStyle.lerp(from, to, settled)` 逐帧插值：前一百多毫秒 platter 边缘是 `regular` 的亮边高光，随后 lerp 到 `menu` 的无边玻璃，同时 `LiquidGlassRim.menu` 的深色描边按 `settled` 从 0 长进来 → 视觉上就是「边缘亮一下再暗下来」。收起时 `_paintReturn` 同样从 `to` lerp 回 `from`，也会闪。
- 这是 prism 原生弹出动画自带的效果，v6 把全应用菜单都接到 prism 弹出路由后才暴露出来；弹窗（`_RenderAlertGlass`）用的是 `LiquidGlassStyle.alert`（由 `menu` 派生，本就没有亮边），所以弹窗不闪。

### 2. 修法（只改 vendored prism_ui 1 行 + 注释）
- `plugins/prism_ui/lib/popup.dart` `_buildPopup`：`from: LiquidGlassStyle.menu(colorScheme)`（与 `to` 同款、rim 0、无 hairline）。
- platter 从锚点弹开时就是最终菜单玻璃，深色描边照旧随 `settled` 长出来，不再有亮边；`PopupMenuCard` 二级/子菜单本来就用 `menu` + `LiquidGlassRim.menu`，未动。

### 3. 校验与构建
- `dart analyze plugins/prism_ui/lib/popup.dart` → `No issues found!`。
- 推送：`whzizhi/PiliNara@prism-test` v6 `e28c4fb64` → v7 `c9b298ae64ca03c008e45102fa662217ddb3efbb`（333 候选、只传 1 个变化文件 `plugins/prism_ui/lib/popup.dart`），dispatch `build.yml` run `51864747701` **success**。
- 产物：`PiliNara_android_2.2.2-c9b298ae6+6353_arm64-v8a.apk`（27,111,851 字节，artifact `17879389582`）；`whzizhi.jks` 签 v1+v2+v3 → `/sdcard/Download/PiliNara_android_2.2.2-prism-v7_arm64-v8a_sign.apk`（27,170,102 字节，证书 SHA256 `fed55eaf…d285b8`），已拷到 `/data/user/0/app.operit/files/PiliNara_v7_sign.apk` 并调 `system_tools:install_app` 拉起系统安装器（proot 里没有 Android 的 `pm/su`，无法静默安装）。
- patch 刷新：`prism_ui-glass.patch` 5 文件 → 6 文件（新增 `popup.dart`），8,971 字节（workspace 与 `/sdcard/Download/prism-ci/`）；`flclash-style.patch` 本轮未动（无应用层改动）。

## 十四、第八阶段：首页间距 + AI 相关界面去 MD3 残留（v8，2026-12-26）

用户反馈：① 首页上边的分类栏与搜索栏需要间隔一段距离；② AI 选项按钮之类的还是 MD3 界面残留，边缘都改成圆角。

### 1. 首页搜索栏与分类栏间距
- `lib/pages/home/view.dart`：FlClash 顶栏下 `PrismTabs` 的 Padding 由 `top: 4, bottom: 6` 改为 `top: 14, bottom: 8`（多 Tab 胶囊条/少 Tab SegmentedControl 都生效）。

### 2. AI 设置页（`lib/pages/setting/ai_setting/view.dart`）
- `_filledDecoration`：从 MD3 Filled 文本域（`UnderlineInputBorder` + 实心 `surfaceContainerHighest`，边角方、只有下划线）换成 prism 风圆角填充域：16dp 圆角、`surfaceContainerHighest` 55% 填充、无边框、聚焦描 1px 主题色边。API 配置、模型名、API Key、模板弹窗里的输入框全部生效。
- 顶部「启用 AI 视频助手」`SwitchListTile` 从裸 MD3 列表项包进 `PrismCard`，并设 16dp 圆角行；「交互与显示」里开关行同样补 16dp 圆角。
- 模型选择器：MD3 exposed dropdown 的顶部 4dp 圆角 → 16dp 全圆角，底色 55% 透明填充。
- 思考强度行：Material 12dp 圆角 → 16dp，右侧值胶囊 8dp → 99 全圆角；模板列表行 / 删除背景 12dp → 16dp。

### 3. AI 视频助手面板（`lib/pages/ai_chat/view.dart`）
- 提示词模板下拉：12dp 描边 MD3 框 → 16dp 圆角、55% 填充、去描边。
- 分P 相关按钮：加载态胶囊 12dp → 99；「选P」按钮 10dp → 99；分P 小标签 6dp → 99。
- 对话气泡：原来单角 4dp 的小尖角统一改为四角 16dp 全圆角。
- 复制按钮：16dp + elevation 2 的 MD3 浮块 → 99 圆角无阴影；markdown 代码块 8dp → 12dp。
- 分P 选择面板条目 14dp → 16dp；思考块胶囊 16dp → 99、思考卡片 12dp → 16、头部点击区 8dp → 12dp；发送按钮 `IconButton.filled` 的 14dp 方角改 `CircleBorder()` 正圆。

### 4. 可搜索选择器（`lib/pages/setting/widgets/searchable_picker.dart`，AI 模型选择器等）
- 列表项圆角 10dp → 16dp；搜索框 12dp → 16dp；桌面/宽屏 Dialog 16dp → 24dp。

### 5. 校验与构建
- `dart analyze` 4 个改动文件：仅剩预存 SDK 差异（`MediaQuery.isPortraitOf`）与预存弃用提示（`onReorder`），本次改动无新增问题。
- 推送：v7 `c9b298ae6` → v8 `afde4bd2017a05aa1471bdd3eb51ce1e21919537`（333 候选、传 4 个文件），dispatch `build.yml` run `51896304035` **success**。
- 产物：`PiliNara_android_2.2.2-afde4bd20+6354_arm64-v8a.apk`（27,111,991 字节，artifact `17892092449`）；签名 → `/sdcard/Download/PiliNara_android_2.2.2-prism-v8_arm64-v8a_sign.apk`（27,170,102 字节）。
- **root 静默安装**：`super_admin:terminal` 选 `profileId: builtin_1`（Android system shell），先 `cp` 签名包到 `/data/local/tmp/pilinara_v8.apk`（system_server 读不到 /sdcard 的 fuse），再 `su -c 'pm install -r /data/local/tmp/pilinara_v8.apk'` → `Success`（v7 时只找到 proot 的假 root，这次找到了真的）。
- patch 已刷新：`flclash-style.patch` 167 文件 / 298,920 字节（workspace 与 `/sdcard/Download/prism-ci/`）；`prism_ui-glass.patch` 不变。

## 十五、第九阶段：去掉首页分类栏白底（v9，2026-12-26）

### 1. 问题
- 首页顶部分类栏（`PrismTabs` 胶囊条：直播 / 推荐 / 热门 / 分区 / 番剧）整排每个标签都带一层白底胶囊，看着像 MD3 洗过一遍。
- 原因：`lib/prism/prism_card.dart` 读的是 vendored `prism_ui/lib/card.dart` 的 `Card`——未选中时 `restingFill = fill ?? level.colorOf(colorScheme)`（亮色主题接近白），且玻璃开启时还会走 `LiquidGlass` 白色玻璃胶囊。

### 2. 改法（只动 1 个文件：`lib/prism/prism_tabs.dart`）
- `_PrismTabPill` 里给 `prism.Card` 加 `fill: Colors.transparent`。
- 结果：未选中分支 `restingFill.a == 0`，不触发 `useGlass`，不画任何底，只剩文字；选中分支仍是 `_filled` → `colorScheme.primary` 主题色胶囊。整排白底消失，只留选中项。

### 3. 校验与构建
- `dart analyze lib/prism/prism_tabs.dart` → `No issues found!`
- 提交 `422207dbe73a102d757cfdbd083f930bc1400d6b`；dispatch `build.yml` run `51899154342` **success**。
- 产物：`PiliNara_android_2.2.2-422207dbe+6355_arm64-v8a.apk`（27,112,039 字节，artifact `17893282602`）；签名 → `/sdcard/Download/PiliNara_android_2.2.2-prism-v9_arm64-v8a_sign.apk`（27,170,102 字节，证书 sha256 `fed55eaf…d285b8`）。
- root 静默安装成功：`pm install -r` → `Success`；`dumpsys package com.example.pilinara` 确认 `versionName=2.2.2-422207dbe`，`lastUpdateTime=2026-12-26 13:07:32`。
- patch 已刷新：`flclash-style.patch` 167 文件 / 299,060 字节（workspace 与 `/sdcard/Download/prism-ci/`）；`prism_ui-glass.patch` 不变（6 文件 / 8,971 字节）。

## 十六、Windows x64 首版构建 + GitHub 发布（v9，2026-12-26）

- 用仓库自带 `build.yml`（`build_win_x64=true`）在 `windows-latest` 上构建，run `51903405150` **success**，基于提交 `f774a5c19`（v9 + README/docs）。
- 产物：`PiliNara_windows_2.2.2+6356_x64_setup.exe`（35,763,923 字节）与 `PiliNara_windows_2.2.2+6356_x64_portable.zip`（48,648,799 字节，解压运行 PiliNara.exe）。
- `lib/scripts/patch.ps1 windows` 与 vendored `prism_ui`（纯 Dart + shader）在 Windows 构建链上无需额外适配即可通过。
- README 在 `prism-test` 顶部新增「FlClash / prism_ui 风格改版」说明；迁移文档与三份补丁/源码交付物放到 `docs/prism/`。
- GitHub Release `prism-v9`（id 498088927）附带：签名的 Android v9 arm64 APK、Windows setup.exe / portable.zip、`flclash-style.patch`、`prism_ui-glass.patch`。

## 十七、全量 prism 化 批次 B2（电脑端 DSH，2026-12-27）

> 说明：B1 交付记录第 17 章由手机端在会话中提供，仓库 `prism-test` 的文档目前只到第十六章。
> 手机端会把第 17 章 + `tools/prism_audit.sh` 补推到 `docs/prism/` 与 `tools/`；届时本章顺延为第十八章。
> 本批为电脑端独立分支 `swarm/b2-common` 的交付，未直接推 `prism-test`。

### 1. 范围与决策

- 批次：P1/B2 `lib/common` 通用件 prism 化（dialog / bottom_sheet / loading / http_error / list_tile / scaffold），并在用户确认下执行 A 单轨清理。
- A 单轨：`Pref.flclashStyle` 从「外观总开关」降级为**纯玻璃开关**（仅 `PrismGlassPolicy` 读取，关=不叠 `LiquidGlass`，不回退 Material）。
- 复用 B1 的 `lib/prism/` 17 个包装；vendored `plugins/prism_ui` 未改动；Impeller 未动；未新增 `Pref.flclashStyle` 外观门控。
- 玻璃只用于悬浮层：弹窗 / Sheet 保持 prism 玻璃；加载态、错误态、普通列表不加 `PrismCard` / `generateGroup`。
- 每个改动文件保留 `// [prism]` 标记。

### 2. 改动清单（29 个已有文件 + 新增 `tools/prism_audit.sh`、`HANDOVER_DSH_PC.md`）

**a) 通用件 prism 化（dialog 组）**
- `lib/common/widgets/dialog/dialog.dart`：`showConfirmDialog` 恒走 prism 弹窗（普通 Text 标题走 `showPrismConfirmDialog`，`Text.rich`/Widget 标题走 `PrismAlertDialog.titleWidget`，两条路径 content 都有透明 Material 兜底）；actions 改 `prism.TextButton`。`showPgcFollowDialog` 改 `PrismAlertDialog` + `PrismSettingRow`（`ItemPositionProvider` 连续圆角、`isSelected` + `GlyphIcon(Glyphs.check)`，未用 `generateGroup`），保留四参签名与「看过3→在看2→想看1→取消-1」回调顺序。
- `lib/common/widgets/dialog/report_member.dart`：actions 改 `prism.TextButton`；标题图标改 `prism.IconButton`；多选 3 项与单选 6 项的 Material `ListTile` 改 `PrismSettingRow` + `prism.Checkbox`（单选 `isCircle: true`），行包 `ItemPositionProvider`；单选切项用外层 `Builder` 的 `groupContext` 标脏整组，避免旧选中行不刷新。`reason`/`reasonV2` 逻辑不变。
- `lib/common/widgets/dialog/report.dart`：actions 改 `prism.TextButton`；标题图标改 `prism.IconButton`。举报理由 `RadioGroup`/`WrapRadioOptionsGroup`、`TextFormField`、`CheckBoxText`（被 `pages/dynamics/widgets/vote.dart` 复用）暂保留 Material，由弹窗透明 Material 兜底。
- `lib/common/widgets/dialog/export_import.dart`：全部 `TextButton` 改 `prism.TextButton`；两处 Material `SimpleDialog` + `DialogOption` + `Divider` 改 `PrismAlertDialog` + `PrismSettingRow` 行 + `prism.Divider`；新增本地 `_dialogGroupRows` 给行加 `ItemPositionProvider` 连续圆角（不使用 `generateGroup`）。所有导入导出时序与签名不变。
- `lib/common/widgets/dialog/simple_dialog_option.dart`：`DialogOption` 内部改 `PrismSettingRow`（`enabled: onPressed != null`，保持禁用语义），`{onPressed, child}` 签名不变（18 个文件 / 65 处调用点）。

**b) loading / http_error**
- `lib/common/widgets/loading_widget/loading_widget.dart`：`m3eLoading` → `const Center(child: prism.ActivityIndicator(size: 40, semanticLabel: '加载中'))`；`linearLoading` → `const SliverToBoxAdapter(child: prism.LinearProgressIndicator())`；`scrollableError` / `scrollErrorWidget` 签名不变（调用方 0 改动）。
- `lib/common/widgets/loading_widget/http_error.dart`：`FilledButton.tonal` → `prism.TonalButton(label: btnText ?? '点击重试', onPressed: onReload)`；SVG 插画 `Assets.error`、`SelectionText`、透明 `Column`、`isSliver`/`safeArea`/`onReload == null` 行为全部保留，类名 `HttpError` 不变。
- `lib/common/widgets/custom_toast.dart`：重复的 `LoadingWidget` 里 `CircularProgressIndicator` → `prism.ActivityIndicator(size: 40, color: onSurfaceVariant, semanticLabel: '加载中')`；`CustomToast`、`NotifyWarning`、`toastOpacity`、`LoadingWidget.new` 不变。
- 保留未改：顶层 `loading_widget.dart`（RxDouble 确定进度 Arc 版）、`custom_arc.dart`、`m3e_loading_indicator.dart`、`morphs.dart`。

**c) scaffold / bottom_sheet**
- `lib/common/widgets/scaffold/simple_scaffold.dart`：删除 `Pref.flclashStyle` 外观门控（恒尝试 `PrismPage`）；`_prismBar()` 新增 `if (bar.shape != null) return null;` 守卫，保留带分割线的 5 处 `SimpleScaffold` 调用（`common_dyn_page`、`main_reply`、`match_info`、`search_result` 的字面量 AppBar + `search/view.dart` 的 `_buildAppBar`）。剩余 `fab` / helper 返回 / 自定义头部仍走 ScaffoldLayout，留待页面批次。
- `lib/common/widgets/scaffold/mini_scaffold.dart`：仅顶部加 `// [prism]` 说明注释，逻辑未动。`bottom_sheet.dart`、`bottom_sheet_layout.dart` 未改——prism_ui 只有模态 Sheet，没有持久式 `PersistentBottomSheetController` 等价物。
- 弹层式调用 `prismModalSheet` 已在 37 处 / 33 文件使用；除 `prism_sheet.dart` 回退分支外全库无其它 Material `showModalBottomSheet` 调用。

**d) A 单轨清理（仅删旧外观回退分支）**
- `lib/prism/prism_dialog.dart`：`prismShowDialog` 删 `!Pref.flclashStyle` Material 回退；`showPrismConfirmDialog` 给 `content` 垫透明 `_MaterialBox`（修复 5 处含 `TextFormField/TextField` 确认框缺 Material 祖先的风险）；删多余 `storage_pref` 导入。
- `lib/prism/prism_sheet.dart`：`prismModalSheet` 删 `!Pref.flclashStyle` 回退；删多余导入。
- `lib/prism/prism_menu.dart`：删 `flclashStyle` 门控与 `elevation/menuPadding` 的开关分支（无法映射条目时仍退回 Material `showMenu` 作为功能兜底，elevation 压 0）；删导入。
- `lib/common/widgets/flutter/popup_menu.dart`：`showStaticPositionMenu` 恒走 `showPrismMenu`；删除只服务于旧分支的 `_wrapPopupMenuItems` 与 `material as` 导入。
- `lib/pages/home/view.dart`：恒为 prism 顶栏（`_buildPrismTopBar`）与 `PrismTabs`，`topBarHeight` 恒 98；删除 Material 顶栏、`TabBar` 回退与旧 `searchBar()`；`_onTabTap` 的 `feedBack`/刷新逻辑保留。
- `lib/pages/main/view.dart`：`_bottomNav` 恒为 `PrismBottomDock`；删除 `FloatingNavigationBar` / `NavigationBar` / `BottomNavigationBar` 三个 Material 回退分支与 `floating_navigation_bar` 导入；`hideBottomBar`/`barOffset`/`showBottomBar` 逻辑完整保留。
- `lib/pages/main/controller.dart`：移除只服务于已删分支的 `enableMYBar`、`floatingNavBar` 字段。
- `lib/pages/search/view.dart`：标题恒用 `PrismSearchField`，删除 Material `TextField` 回退；删 `storage_pref` 导入。
- `lib/utils/theme_utils.dart`：恒应用 `_flclashStyle`（Material 侧大圆角/去阴影/描边），保留 `darkenTheme` 等逻辑。
- `lib/pages/setting/view.dart`：`_buildList` 恒返回 `_buildPrismList`；`_buildMaterialList` 按 B1 遗留死代码保留在文件内（加 `// ignore: unused_element`，留待收尾批清理）；`popup_item.dart` 的 `_showButtonMenu` 同理保留未动。
- `lib/pages/setting/models/style_settings.dart`：移除只驱动已删 Material 底栏分支的两个失效开关「MD3样式底栏」(`enableMYBar`)、「悬浮底栏」(`floatingNavBar`)；「FlClash 风格外观」改名「FlClash 玻璃质感」并改副标题为玻璃开关语义；存储键与 `Pref` 读取器保留以兼容旧配置。
- `lib/pages/setting/widgets/dual_slider_dialog.dart`、`slider_dialog.dart`、`multi_select_dialog.dart`：删 `if (Pref.flclashStyle) … else` 中的旧分支，保留 prism 分支与全部返回值/回调语义。
- `lib/pages/setting/widgets/select_dialog.dart`：同上；并在 prism 分支恢复 `toggleable` 语义（再点已选项 `pop(null)`）。
- `lib/prism/prism_glass_policy.dart`、`prism_scope.dart`、`lib/main.dart`、`lib/utils/storage_pref.dart`：仅更新过时注释（单轨后 `flclashStyle` 只控制玻璃）。

### 3. 校验与验证（如实）

- 环境：Flutter 3.50.2 stable / Dart 3.14.2、Git 2.56.1、JDK Corretto 21.0.5、Android SDK（platform android-37.0、build-tools 37.0.0、NDK 28.2.13676358）。
- 官方补丁：`lib/scripts/patch.ps1 android` 全部应用成功（Flutter SDK、material_ui、cupertino_ui 的 android 补丁）。
- `dart analyze lib/prism` → **No issues found!**（exit 0）。
- 全量 `dart analyze lib`（同环境、官方补丁后）：B1 基线 `ec7d44b` **107 条**（WARNING 4 + INFO 103，ERROR 0）；B2 改后 **107 条**（WARNING 4 + INFO 103，ERROR 0）。按「文件 + 错误码 + 消息」归一化对比：**新增 0，消失 0**。仅注释/行号有变化。
- `bash tools/prism_audit.sh lib` 对比：

| 指标 | B1 基线（实测） | B2 后（实测） | 变化 |
|---|---|---|---|
| material_ui 文件 | 563 | 563 | 0 |
| ListTile( | 183 | **179** | **-4** |
| Switch( | 17 | 17 | 0 |
| Slider( | 22 | 22 | 0 |

  `lib/common/` 行：`material_ui` 108→108、`ListTile` 14→**10**（其余 5 个模块行不变）。
- 说明：B1 记录口径为 `ListTile 182 / Switch 14`，与本机按用户提供脚本原文实测的 `183 / 17` 有 +1/+3 偏差（`Switch` 多出的匹配含 `lib/services/shutdown_timer_service.dart:316`，疑似非页面组件）；本批对比以上表实测为准。
- **未做**：本地 Android 构建 / 装机 / 真机截图验收。`flutter test` 在当前环境因 `cnativeapi-0.6.3` 的 native-assets hook 需要 MSVC 编译器（Visual Studio C++ 工具链）而未能运行，属环境缺口，不是本批代码问题。

### 4. 遗留 / 待验收

- **待真机验收**：dialog 外观（确认框、追番状态菜单、举报弹窗多选/单选/提交、导入导出弹窗、`DialogOption` 65 处调用点观感）、`HttpError` 的重试按钮（`prism.TonalButton` 默认高度 36，旧 Material 是 48 命中区）、加载指示器主题色/动效、`PrismSearchField` 搜索页、底栏 Dock、首页顶栏。
- **本批不改/后续批次**：`MiniScaffold` / `BottomSheet_` / `BottomSheetLayout` 持久式面板（prism_ui 无等价物，仅加说明注释）；`common/widgets/flutter/list_tile.dart` 65 KB vendored Flutter `ListTile`（13 个页面直接 import，不能整体替换）；`skeleton/` 两处骨架占位 `ListTile`；页面层 51 文件 Material `ListTile`；report.dart 的 `RadioGroup` / `TextFormField` / `CheckBoxText`。
- **既有行为（非本批引入，单轨后为唯一路径）**：`prismShowDialog` / `prismModalSheet` / `showStaticPositionMenu` 的部分参数被 prism 路由忽略（如 `enableDrag: false`、`constraints`、`barrierColor`）；`PrismTabs` 的 `SegmentedControl` 模式点当前 Tab 不回调 `onChanged`；`main/view.dart` 隐藏底栏位移分母仍用 `Style.topBarHeight`。
- **交接同步**：`HANDOVER_DSH_PC.md` 进度看板已同步到 P1/B2（待推送）；手机端未执行任何安装或 root 操作。
