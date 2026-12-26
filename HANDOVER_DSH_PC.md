# PiliNara × prism_ui — 电脑端（DSH）交接卡

> 写给电脑端的 DeepSeek Harness（DSH）/ 蜂群。手机端 Operit 侧的工作区补丁只是历史交付物，
> **唯一真相源是 GitHub 仓库的 `prism-test` 分支**，一切以它为准。
> 开工提示词（喂给 DSH 的第一句话）见同目录 `DSH_OPENING_PROMPT.md`。

## 1. 源码在哪、继承哪一版

- 仓库：`https://github.com/whzizhi/PiliNara`，分支 **`prism-test`**（fork 自 Starfallan/PiliNara）
- 最新进度：**B1** `ec7d44b`（8 批全量 prism 化第 1 批：PrismPage 页面壳 + 设置体系全清 + 修搜索页顶部空白，2026-12-26 19:00 已构建装机）；**B2** 已由电脑端在独立分支 `swarm/b2-common` 交付（见迁移文档第十七章，2026-12-27），待 review 后合入 `prism-test` / 推送。
- 8 批计划进行中（记录见 `docs/prism/PRISM_UI_MIGRATION.md`）：B1 交付记录第 17 章由手机端会话提供（仓库文档待手机端补推，届时 B2 交付记录顺延为第十八章）；B1 ✅；**B2 = `lib/common` 通用件**（dialog / bottom_sheet / loading / http_error / list_tile / scaffold）✅ 电脑端 `swarm/b2-common`（待推送）；AI 概括页（ai_conclusion）排在 B4；B3~B8 完整清单在手机端会话里，开工前先让用户贴过来对齐
- GitHub Release `prism-v9` 有全部产物（签名 APK / Windows setup.exe / portable.zip / 两份 patch）
- 基线上游：Starfallan/PiliNara tag `2.2.2`（commit `661ebe4`）

```bash
git clone -b prism-test https://github.com/whzizhi/PiliNara.git
cd PiliNara
flutter pub get      # 或 dart pub get
```

clone 下来就是全量：`lib/prism/` 17 个文件（B1 新增 `prism_page.dart`）、vendored `plugins/prism_ui`
（含 6 文件玻璃补丁）、Impeller 开关等全部已包含。**不需要再套 workspace 里的补丁文件**
（那是给干净 clone / CI 用的）。每批验收工具：`tools/prism_audit.sh`（统计 material_ui / ListTile /
Scaffold / AppBar / Switch 残留量）。

## 2. 环境要求

- Flutter **3.50.2**（pubspec 锁定）
- JDK 21（Android 构建用；只跑 Windows/分析可先不装）
- Android SDK + NDK（本地出 APK 才需要）
- Android 构建走仓库官方脚本：`lib/scripts/patch.ps1 android` → `build.ps1 android` → 
  `flutter build apk --debug --dart-define-from-file=pili_release.json`
- 静态检查基线：全量 analyze 有 ~305 条**预存噪音**（上游依赖给 Flutter SDK 打补丁导致的 API 差异，
  如 `MediaQuery.isPortraitOf`）。验收标准是**不新增** issue，不是清零。
  `dart analyze lib/prism` 应为 `No issues found!`

## 3. 项目关键约束（改 UI 前必读）

- 风格目标 = FlClash（chen08209/FlClash 0.9.7）：vendored prism_ui @ commit `c661c80`，别乱升级
- 开关：`Pref.flclashStyle` —— **B1 起语义已变**：prism 主题常驻、不再有"关=回退 Material"门控
  （`prism_scope.dart` 的门控已删），现在只当玻璃开关用（关=不叠玻璃层）。别按旧文档写回退分支
- 玻璃档位 `full / balanced(标准磨砂) / saver`，默认 **full**
- **Impeller 必须保持开启**（`AndroidManifest.xml` 里 `EnableImpeller=true`，带 `[prism]` 注释）；
  关掉它液态玻璃 shader 直接失效。除非 media_kit 播放黑屏才回退
- 玻璃只用在悬浮层（Dock/菜单/弹窗/Sheet/搜索胶囊/分组卡片）；`prism_ui-glass.patch` 已让 vendored
  Card / 列表组 / 弹窗支持玻璃，改 vendored 文件等于偏离 FlClash 原版，先想清楚
- 改动现有文件时保留 `// [prism]` 标记，方便以后对上游 rebase

## 4. 构建/交付分工（双端协作）

- **电脑（DSH）= 主力开发**：批量审查 116 个页面、重构、本地快速构建验证
- **手机（Operit）= 签名 + 安装 + 出门救火**：keystore 在手机 `/sdcard/MT2/keystore/whzizhi.jks`
  （alias `whzizhi`），给手机装的 release 包要么手机侧签名，要么把 jks 拷去电脑（注意保管）
- 出手机包：push 后 dispatch 仓库自带 `build.yml`（android / windows 均可，run 约 8-15 分钟）
- 装到手机要求签名一致（whzizhi.jks，v1+v2+v3），debug 包与正式包包名不同可共存

## 5. DSH / 蜂群配置备忘

- 原生子代理开箱即用（设置页「子智能体」，0.1.2+ 可单独指定模型）
- 蜂群插件 `dsh plugin add ase-sketch/dsh-agent-swarm`：需 **DSH ≥ 0.2.1-rc.5**，
  未发 npm 只能源码装；装前备份 `~/.dsh`。第三方实测有装失败记录，装不上就先用原生子代理
- 免费积分有限：蜂群 2~128 并发、默认最多同时 8 个，建议 `maxConcurrency` 压到 2~3
- 蜂群批改代码时**开独立分支**（如 `swarm/xxx`），人工 review diff 后再合 `prism-test`，
  别让子代理直接怼主分支

## 5.5 双端协作铁律（防两头改打架）

- **同一时间只有一端领批次**：手机端刚交付 B1（`ec7d44b`），B2 尚未开工。电脑端接管就
  **从 B2 开始做**，手机端在电脑干活期间只做验收/装包，不开新批次
- **领活流程**：开工前先 `git pull` 确认本地 HEAD == 远端 `prism-test` 顶部 → 在本文件
  「进度看板」里认领 → 做完 push + 更新迁移文档 + 在看板打勾
- **进度看板**（批次编号 P0–P7，交付记录写作 B1–B8；谁动了谁更新）：
  - P0/B1 页面壳 + 设置体系全清 ✅ 手机端 `ec7d44b`（PrismPage、SimpleScaffold 切换、12 个二级设置页、模型层 4 文件随 B2 push）
  - P1/B2 `lib/common` 通用件（dialog / bottom_sheet / loading / http_error / list_tile / scaffold）✅ 电脑端 `swarm/b2-common`（2026-12-27，含 A 单轨清理；`dart analyze lib/prism` 0 issue、全量 analyze 同基线 107→107 新增 0、audit ListTile 183→179；**未做本地构建/装机/真机验收**，见迁移文档 B2 章）
  - P2/B3 ⬜ 清单待对齐（推断：视频播放器页面群 lib/pages/video）
  - P3/B4 ⬜ 清单待对齐（**确定含 AI 概括页 ai_conclusion**，用户三次点名）
  - P4/B5 ~ P7/B8 ⬜ 清单在手机端会话里，**接手前找用户要完整清单**贴到下方
  - 总原则：562 个 material 文件全清 MD3 残留（亮暗仍跟系统，"全亮"≠强制亮色）；底层 material_ui 保留做兜底
    （MaterialApp/路由/GetX/工具类），页面组件逐个换 prism；每批跑 `tools/prism_audit.sh` 对比基线
    （lib material_ui 563 文件 / ListTile 182 / Switch 14 / Slider 22）
- **验收标准不变**：`dart analyze` 不新增 issue（以同环境实测基线为准；本轮官方 `patch.ps1 android` 后 B1 基线为 107 条：WARNING 4 + INFO 103、ERROR 0）；每批结束
  跑 `tools/prism_audit.sh` 对比残留量；构建用仓库 `build.yml` dispatch
- 手机端签名链（jks + 静默安装）不动，电脑端产出统一走 GitHub，手机侧只负责装和看
- **电脑端 DSH 本轮实测（2026-12-27）**：工具装在 `D:\dev`：Flutter 3.50.2（`D:\dev\flutter`）、Git 2.56.1（`D:\dev\Git`）、JDK Corretto 21.0.5（`D:\dev\sdk\jdk21`，Temurin GitHub 直连不通的替代）、Android SDK（`D:\dev\sdk\android`：platform android-37.0 / build-tools 37.0.0 / NDK 28.2.13676358 / cmdline-tools / platform-tools）；仓库 `D:\dev\PiliNara`。`lib/scripts/patch.ps1 android` 在 Windows 需先把 `~/.pub-cache` 联接到 `%LOCALAPPDATA%\Pub\Cache`（已联接，脚本 android 分支默认走 Linux 路径）。`tools/prism_audit.sh` 已按用户原文重建并入库。`flutter test` 因缺 MSVC 工具链（cnativeapi native-assets hook）暂不可跑；本轮未做本地 Android 构建/装机。

## 7. USB / ADB 直控手机（可选，强烈推荐接通后本节生效）

- 设备：OPPO PJJ110（ColorOS 16），临时 root（DirtyFrag/KernelSU）。adb shell 下可用
  `su -c`（需在手机 KernelSU 管理器里给 shell 授权，一次即可）
- 手机侧设置：开发者选项 → 打开「USB 调试」+「USB 安装」（ColorOS 该项可能要求登录 OPPO 账号/
  关「权限监控」）；要模拟点击再开「USB 调试（安全设置）」
- PC 侧：装 Android platform-tools（adb）。首次插线，手机弹「允许 USB 调试」→ 勾选一律允许
- 接通后 DSH 可直接执行：
  - `adb install -r <apk>`（直接装机，跳过 GitHub Release 下载环节）
  - `adb push/pull`（双向传文件；交接卡就在手机 `/sdcard/Download/HANDOVER_DSH_PC.md`）
  - `adb shell dumpsys package com.example.pilinara`（核对 versionName / lastUpdateTime）
  - `adb shell screencap -p /sdcard/s.png` + `adb pull`（装机后截屏验收）
- **新交付流水线（ADB 接通后）**：PC 本地 `flutter build apk` → 用 `whzizhi.jks` 签名
  （jks 可 `adb pull /sdcard/MT2/keystore/whzizhi.jks` 拉到 PC，务必保管好，证书
  sha256 `fed55eaf…d285b8`，签名不一致将无法覆盖安装）→ `adb install -r` → dumpsys/screencap 验收。
  CI（`build.yml`）降级为正式发布渠道，不再是唯一出包方式
- 安全：别在公共网络开无线调试；换设备/调试完可「撤销 USB 调试授权」；jks 泄漏=任何人都能
  发冒名更新

## 6. 历史版本速查

| 版本 | commit | 内容 |
|---|---|---|
| v1 | `e7cf62ef` | 首期 prism 化（主题桥/作用域/Dock/弹窗） |
| v2 | `cab93193` | 全量 prism 化（Sheet/菜单/首页/设置分组） |
| v3 | `4ef598f2` | 玻璃档位重定义 + PrismFrosted |
| v4 | `fd2c954d` | Impeller 开启 + 真 prism 玻璃 |
| v5 | `1827ce65` | 卡片玻璃化 + 89 文件弹窗 prism 化 |
| v6 | `e28c4fb6` | 全部菜单接 prism AnchoredPopupRoute |
| v7 | `c9b298ae` | 修菜单边缘亮闪（vendored popup 1 行） |
| v8 | `afde4bd2` | 首页间距 + AI 界面去 MD3 残留 |
| v9 | `422207db` | 首页分类栏去白底 + Windows 首版构建 |
| B1 | `ec7d44b` | 全量 prism 化 P0：PrismPage 壳 + 设置体系全清 + 修搜索页顶部空白 |

完整细节见仓库 `docs/prism/PRISM_UI_MIGRATION.md`（迁移文档随 v9 一起进了仓库）。
