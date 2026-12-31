# 功能改动记录

> 本项目是二改自上游（CKopoer/BiliSail）的 Flutter 多端 B 站第三方播放器，后续会合并上游更新。
> 为方便合并，所有功能修改和 bug 修复都在改动处前后加「二改开始 / 二改结束」标注；每次改动记录在下方。
>
> ## 长期约束
>
> 1. 默认只修改安卓端；其他端（iOS、桌面、Web 等）仅在明确要求时改动。
> 2. 以 `master` 为基底，每次改动先新建对应分支（bug 修复分支、功能分支等），不直接改 `master`。
> 3. 遇到不确定的地方先提问，得到解答后再继续。
> 4. 二改标注使用中文，注意 UTF-8 编码避免乱码。
> 5. 测试分支推送后由 GitHub Actions 构建 debug 包和正式包，用户真机测试后反馈。

## 2026-12-31：新增 Android arm64-v8a 构建工作流（debug + 正式包），与上游解耦

### 新增功能

- 新建 `.github/workflows/android-arm64-release.yml`：推送非 `master` 分支或手动 `workflow_dispatch` 触发，一次运行同时构建 Android arm64-v8a 的 debug 包和正式包，并一起发布到本仓库 GitHub Releases（tag `v<版本>`，如 `v0.0.1+1`）。同版本 Release 已存在时用 `gh release upload --clobber` 覆盖两个 APK 附件，方便反复推测试分支；手动触发可在 `master` 或测试分支上进行。
- 正式包：包名 `bili.smay.bfq`，附件名 `BiliSail-<版本>-android-arm64.apk`（与应用内更新检查的命名匹配）。
- debug 包：包名 `bili.smay.bfq.debug`，附件名 `BiliSail-<版本>-android-arm64-debug.apk`。
- 两种包都使用 `maochenyume815` keystore 签名：已把 `maochenyu-me/BiliSail` 的 `ANDROID_KEYSTORE_BASE64` / `ANDROID_KEYSTORE_PASSWORD` / `ANDROID_KEY_ALIAS` / `ANDROID_KEY_PASSWORD` 四个 secrets 和 `ANDROID_SIGNING_CERTIFICATE_SHA256` variable 更新为 `E:\keys\PiliNara\pilinara-release.jks`（alias `maochenyume815`，证书 SHA-256 `086fbbc7e162545c86ffde1593683587d3d0a5e3ca5d69c713aeccb121e08fc9`）。
- 初始版本号改为 `0.0.1+1`（`pubspec.yaml`）。
- 与上游解耦：应用内更新检查、关于页仓库链接、外部链接白名单从 `CKopoer/BiliSail` 改为 `maochenyu-me/BiliSail`。
- 上游 `.github/workflows/ci.yml` 的 `push` 触发限制为仅 `master`（PR 和 `workflow_dispatch` 保留），测试分支推送时只跑新的安卓工作流。

### 验证记录（2026-12-31）

- 分支 `feat/android-arm64-release-workflow` 推送后 GitHub Actions run `52880088666` 全部步骤成功，发布 Release `v0.0.1+1`（非草稿、非预发布）：
  - `BiliSail-0.0.1+1-android-arm64.apk`（75.6 MiB）
  - `BiliSail-0.0.1+1-android-arm64-debug.apk`（158 MiB）
- 本地独立复核下载的两个 APK：正式包 `package=bili.smay.bfq`、debug 包 `package=bili.smay.bfq.debug`，均 `versionName=0.0.1`、`versionCode=101`、`native-code: arm64-v8a` 且都只含 arm64-v8a；正式包不可调试、debug 包可调试；两者 `apksigner verify` 均为 v2 签名，证书 SHA-256 `086fbbc7e162545c86ffde1593683587d3d0a5e3ca5d69c713aeccb121e08fc9`。
- 触发写法注意：`push.branches: ['**', '!master']` 未让 GitHub 触发工作流，改为 `branches-ignore: [master]` 后正常触发。

### 改动文件

- `.github/workflows/android-arm64-release.yml`（新增）
- `.github/workflows/ci.yml`
- `android/app/build.gradle.kts`（`applicationId` 改为 `bili.smay.bfq`；`debug` buildType 追加 `.debug` 并在有签名材料时使用 release 签名；`namespace` 保持 `dev.bilisail.bilisail` 不变）
- `android/app/src/main/kotlin/dev/bilisail/bilisail/AppUpdateHandler.kt`（更新安装资格包名改为 `bili.smay.bfq`）
- `android/app/src/main/kotlin/dev/bilisail/bilisail/MainActivity.kt`、`HdrVideoSurfaces.kt`（开发测试包包名改为 `bili.smay.bfq.test`）
- `lib/features/settings/domain/app_update.dart`（仓库/Release/API 地址改为 `maochenyu-me/BiliSail`）
- `lib/features/settings/data/github_update_repository.dart`（Release 链接校验与下载地址改为 `maochenyu-me/BiliSail`）
- `lib/core/platform/external_links.dart`（GitHub 仓库链接白名单改为 `maochenyu-me/BiliSail`）
- `test/features/settings/app_update_test.dart`、`test/features/settings/update_files_test.dart`（同步新仓库地址，并验证上游仓库链接不再被接受）
- `pubspec.yaml`（版本 `0.0.1+1`）
- `tool/android-version.ps1`（新增 `$AndroidApplicationId` / `$AndroidDebugApplicationId`，抽出 `Get-AndroidAapt`，新增 debug 包 badging 校验）
- `tool/verify-android-debug.ps1`（新增，校验 debug 包包名、版本、ABI 与签名证书）
- `tool/android-development.ps1`、`tool/test-android-development.ps1`、`tool/test-android-media-notification.ps1`、`tool/test-android-tv-navigation.ps1`、`tool/test-mini-player.ps1`、`tool/test-android-version.ps1`（测试包名同步为 `bili.smay.bfq.test`）
- `tool/verify_android_tv_manifest.py`（组件命名空间保持 `dev.bilisail.bilisail`，接受新的包名与标签组合）
- `gongneng.md`（本记录）

## 2026-12-31：新增扫码登录-跳转哔哩哔哩登录

### 新增功能

- 扫码登录弹窗（非电视界面）在二维码处于 `waitingScan` / `waitingConfirm` 时，在「切换登录方式」旁新增「跳转哔哩哔哩登录」按钮，仅 Android 显示，电视 `_TelevisionQr` 布局不变。
- 点击后通过 `bilibili://browser?url=<百分号编码的二维码登录 URL>` 拉起官方哔哩哔哩 App 内置浏览器打开登录页；URL 构造只接受 http/https 且 host 非空的地址，整段 URL 只编码一次（空格为 `%20`）。
- 跳转期间保留二维码轮询，不因应用进入后台取消登录；回到前台后恢复原有生命周期行为；拉起失败或异常时复位并提示「未找到哔哩哔哩 App，请先安装或使用二维码登录」。

### 验证记录（2026-12-31）

- `flutter analyze` 变更相关文件：无问题。
- `flutter test test/features/auth`：全部通过（147 项）。
- 新增 `official_app_login_test.dart` 覆盖 `&`、`#`、中文、`%2F` / `+` 单次编码、空格 `%20`、拒绝非 http(s) 与空 host；`account_dialog_test.dart` 覆盖仅 Android 显示、点击传参、拉起失败提示、跳转期间后台不取消及普通后台取消。

### 改动文件

- `lib/features/auth/domain/official_app_login.dart`（新增）
- `lib/features/auth/presentation/official_app_login_launcher.dart`（新增）
- `lib/features/auth/presentation/account_dialog.dart`
- `test/features/auth/official_app_login_test.dart`（新增）
- `test/features/auth/account_dialog_test.dart`
- `gongneng.md`（本记录）

## 2026-12-31：自动 CI 只构建 Android arm64，避开上游 macOS / iOS runner 抢占失败

### 修改内容

- `master` push / PR 自动触发的上游 `ci.yml` 不再构建 Windows / macOS / iOS / Linux，只保留 lint、4 个根测试分片、包测试、原生 mux 回归和 Android 构建。原因：上游全平台矩阵里的 `Build macos-x64`、`Build ios-arm64`、`Build macos-arm64` 在托管 runner 上反复报 `The job was not acquired by Runner of type hosted even after multiple attempts`（如 run `52889472167`：其余任务全部通过，只有这三个 Apple 任务被取消），整条 CI 因此长期飘红。
- 自动触发（push / pull_request）的 Android 构建只保留 arm64-v8a，不再构建 armv7。
- 手动 `workflow_dispatch` 与 `release.yml` 的 `workflow_call` 复用调用保持原有平台开关和 ABI（armv7 仍可选），不做限制。
- 实现：`.github/workflows/ci.yml` 的 `prepare` 步骤给 `ENABLE_WINDOWS / ENABLE_MACOS / ENABLE_IOS / ENABLE_LINUX` 加 `github.event_name != 'push' && github.event_name != 'pull_request'` 条件，并新增 `FORK_ARM64_ONLY`（push / pull_request 为 true）传给 `tool/ci-build-plan.ps1`；该脚本在 `FORK_ARM64_ONLY=true` 时跳过 `android-armv7` 目标，`android-arm64` 仍为 Gradle 缓存写入者。

### 验证记录（2026-12-31）

- `pwsh tool/test-ci-build-plan.ps1`：317 项通过（原 314 项 + 新增 3 项：fork 自动模式只出 `android-arm64` 且保留 Gradle 缓存写入者、其余平台不受影响、自动模式下 `["android-armv7"]` 子集被拒绝）。
- `.github/workflows/ci.yml` YAML 解析通过。
- 未在本地跑整套 Flutter 检查；尚未推送，远端 CI 新矩阵待推送后验证。

### 改动文件

- `.github/workflows/ci.yml`
- `tool/ci-build-plan.ps1`
- `tool/test-ci-build-plan.ps1`

## 2026-12-31：搜索页新增热搜置顶开关与热搜操作增强

### 新增功能

- 设置页「外观与显示」新增「搜索页」分组及「搜索页热搜置顶」开关，默认关闭；开启后 `SearchDiscoveryPanel` 将「热搜」显示在「搜索历史」上方，关闭时保持搜索历史在上方。设置项写入 `preferences.v1` 快照（版本升至 104），旧快照缺失或非法值按默认关闭处理。
- 搜索页「热搜」标题行右侧新增三个图标按钮（均带 tooltip 与语义标签）：展开全部热搜（`Icons.chevron_right`）、刷新热搜（`Icons.refresh`）、隐藏热搜（`Icons.visibility_off`）。刷新调用 `loadTrending(force: true)`，刷新中显示加载状态并防重复触发。
- 新增全屏「bilibili 热搜」页面：顶部返回箭头、标题与刷新按钮，渐变搜索横幅占位，展示 `loadTrending` 完整榜单（controller 不再截断为 10 条，搜索页紧凑列表仍显示前 10 条），前 3 名高亮，支持新/热/梗角标，点击词条直接返回并搜索；`SearchClient.trending` 请求上限提升至 30 并解析角标。
- 隐藏热搜后列表收起并显示「已隐藏热搜」，标题行保留眼睛按钮（图标变为 `Icons.visibility`，tooltip「显示热搜」），再次点击恢复；隐藏状态持久化到设置快照，默认显示，重进页面或重启保持。

### 验证记录（2026-12-31）

- `flutter analyze --no-pub` 变更相关文件：无问题。
- `dart analyze lib test/search_client_test.dart`（`packages/bili_api`）：无问题。
- `flutter test --no-pub test/features/search`：全部通过（98 项）。
- `flutter test --no-pub test/features/settings`：全部通过（533 项）。
- `dart test test/search_client_test.dart`（`packages/bili_api`）：全部通过（16 项）。
- 新增 `search_discovery_panel_test.dart` 覆盖板块顺序互换、三个按钮 tooltip/语义标签、展开完整榜单并点击搜索、强制刷新加载与防重复、隐藏/恢复与持久化初始状态；同步更新设置默认值、快照版本、SQLite 读写、控制器回滚/重置与全量榜单保留测试。

### 改动文件

- `lib/features/settings/domain/app_settings.dart`
- `lib/features/settings/data/sqlite_settings_repository.dart`
- `lib/features/settings/application/settings_controller.dart`
- `lib/features/settings/presentation/settings_screen.dart`
- `lib/app/dependencies.dart`
- `lib/features/search/application/search_discovery_controller.dart`
- `lib/features/search/domain/search_discovery_repository.dart`
- `lib/features/search/data/search_discovery_repository.dart`
- `lib/features/search/presentation/search_discovery_panel.dart`
- `lib/features/search/presentation/search_trending_page.dart`（新增）
- `packages/bili_api/lib/src/clients/search_client.dart`
- `packages/bili_api/lib/src/models/search_models.dart`
- `packages/bili_api/test/search_client_test.dart`
- `test/support/settings_snapshot.dart`
- `test/features/settings/app_settings_test.dart`
- `test/features/search/search_history_settings_test.dart`
- `test/features/search/search_discovery_test.dart`
- `test/features/search/search_discovery_panel_test.dart`（新增）
- `gongneng.md`（本记录）

## 2026-12-31：修复搜索面板热搜标题行窄宽度溢出（CI 测试失败）

### 修复内容

- `search_discovery_panel.dart` 的热搜标题行原本用 `Row`（`Expanded(Text('热搜'))` + 3 个 `IconButton`），在搜索弹窗宽度变窄时（如桌面整合头部搜索框展开/收起动画中间帧，弹窗宽度跟随搜索框仅约 88px）放不下，`RenderFlex overflowed by 26~32 pixels`，导致 master CI 的 `Root app tests` 分片 0/2/3 共 7 个用例失败。
- 改为 `Wrap`：外层 `Wrap(alignment: spaceBetween)` 放「热搜」标题与动作按钮组，按钮组本身也是 `Wrap`，空间不足时按钮自动换行，不再溢出；宽屏下布局与原来一致（标题在左、按钮在右）。
- 保留「展开全部热搜 / 刷新热搜 / 隐藏热搜 / 显示热搜」的 Tooltip 与 Semantics 标签不变。

### 验证记录（2026-12-31）

- `flutter test test/app/integrated_header_test.dart`：18 项全部通过（原失败：`integrated search field and popup follow the dark palette`、`desktop search centers on the header...`）。
- `flutter test test/app/shell_layout_test.dart`：73 项全部通过（原失败：`wide desktop search at / fits above the keyboard`）。
- `flutter test test/app/workspace_shell_test.dart` 相关 4 项通过：`keyboard closes tabs after a mouse click unfocuses search`、`new tabs respect editors and workspace commands respect modal routes`、`mouse side key closes the active tab when enabled=true/false`。
- `flutter test test/features/search`：98 项全部通过。
- `flutter analyze lib/features/search/presentation/search_discovery_panel.dart`：无问题；`dart format --set-exit-if-changed` 无改动。
- 尚未推送；远端 CI 待推送后验证。

### 改动文件

- `lib/features/search/presentation/search_discovery_panel.dart`
- `gongneng.md`（本记录）

## 2026-12-31：应用默认图标改为第三轮方案 B 第二版（白底小电视画框帆船）

### 新增功能

- 按用户选定，采用 `assets/branding/candidates-v3/b2-tv-frame-sail-rich.svg` / `.png` 作为默认应用图标：纯白底满版，粉色小电视外框内含蓝天与蓝色帆船，四角与整幅画布均为不透明纯白（不再有透明边角）。
- 将该 SVG 原样保留为默认图标矢量源 `assets/branding/app_icon_source.svg`，用固定开发工具 `resvg-py 0.5.0` 渲染 1254 × 1254 RGBA 的 `assets/branding/app_icon.png`（SHA-256 `2f4f5503eb429e2bd09edc1dc631fa4c4162ef79f539c26d93c9f284202ca72a`）；矢量源 SHA-256 `d992b8d9c734a4a4fd4a1771832986cf335dbefd1d95f865f6013131e1978db1`。
- 运行 `tool/generate_app_icons.py` 重新生成各平台默认图标资源：Android mipmap 五密度 `ic_launcher.png` 与 `drawable-xxxhdpi/ic_launcher_foreground.png`、iOS `AppIcon.appiconset` 全尺寸、macOS `AppIcon.appiconset` 七尺寸、Windows `app_icon.ico`（7 尺寸）、Linux 256 px PNG；备选粉红小电视资源保持不动。
- Android 自适应图标 `mipmap-anydpi-v26/ic_launcher.xml` 仍使用 `@android:color/white` 背景层与 `@drawable/ic_launcher_foreground` 前景引用；因新图稿满版纯白，修改生成脚本从 `app_icon_source.svg` 移除整画布白色 `<rect>` 后渲染透明图稿，以 55 dp（220 px）居中放入 432 px 前景，避免叠出白色方块并保持 66 dp 安全区检查通过。
- 修改 `tool/generate_app_icons.py` 写入备选 iOS `BilibiliIcon.appiconset/Contents.json` 时固定 LF 换行，避免 Windows 下重跑脚本产生无关换行改动。
- 更新 `tool/check_app_icons.py`：默认图标改为校验四角不透明纯白、透明自适应前景与安全区、iOS 非白内容安全范围、macOS 非白内容宽度占比；备选粉红小电视仍按透明原图校验，并输出默认矢量源 SHA-256。
- 更新 `assets/branding/README.md`（当前图稿/矢量源 SHA-256、第三轮 candidates-v3 与 B2 说明和链接、Android 自适应处理、重建/生成/检查命令、当前验证；第二轮 C 记录保留为历史）与 `assets/README.md` 当前图标说明；根 README 仍通过 `assets/branding/app_icon.png` 展示新图标。

### 验证记录（2026-12-31）

- `uv run --with pillow==12.3.0 --with resvg-py==0.5.0 python tool/generate_app_icons.py` 成功，`git status` 确认备选 `bilibili_pink.*`、`BilibiliIcon.appiconset`、`bilibili_icon.ico` 与备选 Android 资源无改动。
- `uv run --with pillow==12.3.0 --with resvg-py==0.5.0 python tool/check_app_icons.py` 通过：共 79 项资源检查，包含两套 Android 五密度、两套 ICO 16/24/32/48/64/128/256 px、两套 iOS/iPadOS 全部声明尺寸、默认 macOS 七尺寸与 Linux 256 px；默认图标四角不透明纯白，自适应前景透明且位于安全圆内、可见宽度占比约 0.701，macOS 1024 px 非白内容宽度占比约 0.914，iOS 为白底不透明 RGB。
- 用 Pillow 逐项复核关键尺寸：`app_icon.png` 1254 × 1254 RGBA；Android `mdpi 48 / hdpi 72 / xhdpi 96 / xxhdpi 144 / xxxhdpi 192`；`ic_launcher_foreground.png` 432 × 432 RGBA 且角落透明；iOS 1024、180、120、87、80、76、60、58、40、29、20 px 等声明尺寸与 ICO 7 尺寸齐全。
- `git diff --check` 通过；未改动业务代码，未 push。本轮未构建/安装应用，真机与已安装版本图标缓存显示尚未实测。

### 改动文件

- `assets/branding/app_icon_source.svg`（新增，复制自 `assets/branding/candidates-v3/b2-tv-frame-sail-rich.svg`）
- `assets/branding/app_icon.png`（重新渲染为白底满版 1254 px）
- `assets/branding/candidates-v3/`（新增，第三轮候选 SVG 与 PNG 原样保留）
- `android/app/src/main/res/mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png`
- `android/app/src/main/res/drawable-xxxhdpi/ic_launcher_foreground.png`（透明安全区前景）
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png`
- `macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_{16,32,64,128,256,512,1024}.png`
- `windows/runner/resources/app_icon.ico`
- `linux/packaging/dev.bilisail.bilisail.png`
- `tool/generate_app_icons.py`
- `tool/check_app_icons.py`
- `assets/branding/README.md`
- `assets/README.md`
- `gongneng.md`（本记录）

## 2026-12-31：应用默认图标改为第三轮方案 B 第二版透明背景版

### 改动内容

- 按用户要求将默认图标从白底满版切换为透明背景版：矢量源 `assets/branding/app_icon_source.svg` 原样复制自 `assets/branding/candidates-v3/b2-tv-frame-sail-rich-transparent.svg`（SHA-256 `a500812221e616e8dbd27dc62be047f02d37a2f4bc79d9db6b8ae955d8e2fa7b`），用 `resvg-py 0.5.0` 重新渲染 1254 × 1254 RGBA 透明背景的 `assets/branding/app_icon.png`（SHA-256 `b4a57732d940a758709f2800fa14dce530afc5cfd9bd46c725be866ecaad836f`）：整幅白底已去掉，tv 外框外 alpha=0，框内白色 bezel 与屏幕天空保持实色。
- 运行 `tool/generate_app_icons.py` 重新生成各平台默认图标：Android 五密度 `ic_launcher.png` 与透明角 `drawable-xxxhdpi/ic_launcher_foreground.png`（55 dp / 220 px 居中，满足 66 dp 安全区）、iOS `AppIcon.appiconset`（合成不透明白底 RGB）、macOS 七尺寸（保持透明）、Windows `app_icon.ico`（7 尺寸，透明）、Linux 256 px PNG；备选粉红小电视资源保持不动。
- 调整上一提交为白底满版加入的脚本逻辑：移除「从 SVG 去掉白底生成前景」的特殊处理，`tool/generate_app_icons.py` 恢复直接由透明 `app_icon.png` 缩放生成前景（默认 220 px、备选 224 px）；`tool/check_app_icons.py` 回到透明图标口径（两套原图四角 alpha=0、默认前景 220 px 安全圈与可见宽度、macOS 按 alpha 可见宽度 0.90–0.93 校验），保留默认矢量源 SHA-256 输出与固定 LF 写入备选 `Contents.json`。
- 更新 `assets/branding/README.md`、`assets/README.md`（当前默认图标为透明背景版、新 SHA-256、candidates-v3 含白底与透明两版及 B2 透明说明）并在 `gongneng.md` 追加本记录；`b2-tv-frame-sail-rich-transparent.svg` / `.png` 一并提交到 `candidates-v3/`。

### 验证记录（2026-12-31）

- `uv run --with pillow==12.3.0 --with resvg-py==0.5.0 python tool/generate_app_icons.py` 成功，备选 `bilibili_pink.*`、`BilibiliIcon.appiconset`、`bilibili_icon.ico` 与备选 Android 资源无改动。
- `uv run --with pillow==12.3.0 --with resvg-py==0.5.0 python tool/check_app_icons.py` 通过：79 项资源检查；`app_icon.png` 为 1254 × 1254 RGBA，四角 alpha=0；默认自适应前景透明且位于 66 dp 安全圆内，可见宽度占比约 0.70；macOS 1024 px 可见宽度占比约 0.914；iOS 全部声明尺寸为白底不透明 RGB。
- `git diff --check` 通过；工作区干净，提交后推送至 `origin/feat/app-icon-sail-b` 并核对 GitHub Actions。

### 改动文件

- `assets/branding/app_icon_source.svg`
- `assets/branding/app_icon.png`
- `assets/branding/candidates-v3/b2-tv-frame-sail-rich-transparent.svg`（新增）
- `assets/branding/candidates-v3/b2-tv-frame-sail-rich-transparent.png`（新增）
- `android/app/src/main/res/mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png`
- `android/app/src/main/res/drawable-xxxhdpi/ic_launcher_foreground.png`
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png`
- `macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_{16,32,64,128,256,512,1024}.png`
- `windows/runner/resources/app_icon.ico`
- `linux/packaging/dev.bilisail.bilisail.png`
- `tool/generate_app_icons.py`
- `tool/check_app_icons.py`
- `assets/branding/README.md`
- `assets/README.md`
- `gongneng.md`（本记录）

## 2026-12-31：修复 Android 自适应默认图标白底方块（背景层改透明）

### 修复内容

- 用户安装透明图标构建后反馈 Android 桌面与图标选择处仍显示白底方块。根因：Android 8+ 桌面使用 `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml` 自适应图标，其 `<background android:drawable="@android:color/white" />` 写死白底；透明 PNG（`app_icon.png` 与 `mipmap-*/ic_launcher.png`）在 API 26+ 不会被桌面直接使用。
- 将默认（哔帆）自适应图标背景改为系统透明色 `@android:color/transparent`，前景仍引用 `@drawable/ic_launcher_foreground`；备选粉红小电视 `ic_launcher_bilibili.xml` 保持 `@android:color/white` 不动。
- 核对 `ic_launcher_foreground.png` 本身 432×432 RGBA 透明角，无需改图稿；评估放大前景：当前 55 dp（220 px）已是满足 66 dp 安全圆（半径 132 px、alpha≥16 像素全部在圆内）的最大尺寸，221 px 即有 2 个像素越界、224 px 有 22 个像素越界，故保持 220 px 不变。
- 更新 `tool/check_app_icons.py`：默认图标 adaptive 背景断言为 `@android:color/transparent`，备选仍断言 `@android:color/white`。
- 更新 `assets/branding/README.md`、`assets/README.md` 说明 Android 自适应透明背景与前景尺寸评估，并在 `gongneng.md` 记录本次修复。

### 验证记录（2026-12-31）

- `uv run --with pillow==12.3.0 --with resvg-py==0.5.0 python tool/check_app_icons.py` 通过：79 项资源检查，默认背景透明/备选背景白底断言均通过。
- Pillow 确认 `app_icon.png` 四角 alpha=0，`ic_launcher_foreground.png` 为 432×432 RGBA 且角落透明。
- `git diff --check` 通过；工作区干净，未改动图稿与 `bilibili_pink` 备选，未合并 `master`。

### 改动文件

- `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml`
- `tool/check_app_icons.py`
- `assets/branding/README.md`
- `assets/README.md`
- `gongneng.md`（本记录）

## 2026-12-31：修复 Android 默认图标黑色方块（放弃透明自适应背景，改用透明传统 PNG）

### 修复内容

- 用户安装上一提交后反馈 Android 桌面默认图标仍显示黑色方块。根因：Android 自适应图标（API 26+）要求背景层必须为不透明颜色，`@android:color/transparent` 会被系统按黑色绘制；因此透明背景的自适应图标路线不可行。
- 删除默认 `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml`，使 `@mipmap/ic_launcher`（应用图标与 `LauncherDefault` 别名）在 API 26+ 回退到已有的透明传统五密度 `mipmap-*/ic_launcher.png`（四角 alpha=0）。备选粉红小电视的 `mipmap-anydpi-v26/ic_launcher_bilibili.xml`（白底 + 56 dp 前景）保持不变。
- 保留 `drawable-xxxhdpi/ic_launcher_foreground.png` 生成以兼容旧资源引用，但默认桌面不再使用；`AppIconHandler.kt` 的 Recents 图标在 API 26–27 使用 `getDrawable` 后绘制位图，默认位图 PNG 与备选自适应 XML 均可正常转换为 `BitmapDrawable`/`AdaptiveIconDrawable`，无空指针风险，仅补充注释说明。
- 更新 `tool/check_app_icons.py`：默认图标断言 `mipmap-anydpi-v26/ic_launcher.xml` 不存在，继续核对五密度 PNG 与透明原图缩放逐像素一致；备选仍解析并断言白底自适应 XML 与前景引用，前景安全圆/可见宽度检查保持。
- 更新 `assets/branding/README.md`、`assets/README.md` 说明透明自适应背景被系统渲染为黑色、删除默认自适应 XML 及改用透明传统 PNG 的原因。

### 验证记录（2026-12-31）

- `uv run --with pillow==12.3.0 --with resvg-py==0.5.0 python tool/check_app_icons.py` 通过：79 项资源检查（默认无自适应 XML、五密度 PNG 透明、备选自适应白底与安全圆、iOS/macOS/Windows/Linux 尺寸均通过）。
- `git diff --check` 通过；未改动图稿与 `bilibili_pink` 备选，未合并 `master`。
- 尚未重新安装验证 Android 真机桌面图标；依赖 GitHub Actions 构建后真机测试。

### 改动文件

- `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml`（删除）
- `android/app/src/main/kotlin/dev/bilisail/bilisail/AppIconHandler.kt`
- `tool/check_app_icons.py`
- `assets/branding/README.md`
- `assets/README.md`
- `gongneng.md`（本记录）

## 2026-12-31：新增设置页搜索（Android 端）

### 修改内容

- 在设置页顶部标题栏下方新增设置搜索框，仅 Android 端生效：宽屏（`bounds.maxWidth >= 760 * scale`）常驻；手机窄屏仅在设置目录页（index）显示，进入分类子页后隐藏；Android TV（`TelevisionScope.active`）不显示。
- 新增独立搜索索引与匹配逻辑 `settings_search_index.dart`，覆盖全部设置分类下的具体设置项（含推荐、弹幕、快捷键、网络清晰度、外置组件等），按标题、分组名、分类名与别名关键词实时匹配，中文子串匹配并忽略大小写，多关键词按空格分词全部匹配，标题命中优先排序。
- 输入关键词时展示结果列表，每条显示设置项标题及「分类 · 分组」提示；无结果时显示「未找到相关设置」。点击结果后清空并收起搜索，切换至对应分类，滚动定位到目标设置项并短暂高亮约 1.8 秒。
- 新增 `settings_search_anchor.dart` 提供 `SettingsSearchScope` 与 `SettingsSearchAnchor`，为设置项绑定稳定 `GlobalKey` 并渲染高亮动画；未处于设置页作用域（如播放器内设置弹窗）时直接透传子组件。
- 条件显示或折叠的设置项被搜索命中但当前未渲染时，兜底定位到索引声明的稳定父项并高亮，同时提示「当前条件下未显示」；无父项时定位到分类顶部并提示。

### 验证记录（2026-12-31）

- `flutter analyze lib/features/settings lib/shared/ui test/features/settings` 通过（无问题）。
- `flutter test test/features/settings/settings_search_test.dart` 通过：覆盖搜索框显示条件（窄屏目录页/子页、宽屏常驻、TV 隐藏）、关键词匹配与无结果提示、点击结果切换分类/滚动定位/高亮与消退、条件项兜底定位提示。
- 定向回归 `flutter test test/features/settings` 全部 540 项通过（含 `settings_screen_test.dart`、`television_settings_test.dart`、`app_update_test.dart`、`content_filter_settings_test.dart`、`recommendation_settings_test.dart` 与新增搜索测试）；原有用例中的弹窗输入查找限定到 `AlertDialog` 内，避免与新增搜索框冲突。真机 Android 交互与输入法表现尚未验证。

### 改动文件

- `lib/features/settings/presentation/settings_search_index.dart`（新增）
- `lib/features/settings/presentation/settings_search_anchor.dart`（新增）
- `lib/features/settings/presentation/settings_screen.dart`
- `lib/features/settings/presentation/recommendation_settings_section.dart`
- `lib/features/settings/presentation/shortcut_settings_section.dart`
- `lib/features/settings/presentation/keyword_filter_tile.dart`
- `lib/features/settings/presentation/update_download_panel.dart`
- `lib/shared/ui/danmaku_settings_controls.dart`
- `lib/shared/ui/network_quality_settings.dart`
- `lib/shared/ui/mobile_mini_player_settings.dart`
- `lib/shared/ui/player_controls_mode_setting.dart`
- `lib/shared/ui/playback_rate_options_setting.dart`
- `test/features/settings/settings_search_test.dart`（新增）
- `test/features/settings/app_update_test.dart`
- `test/features/settings/content_filter_settings_test.dart`
- `test/features/settings/recommendation_settings_test.dart`
- `gongneng.md`（本记录）

## 2026-12-31：设置配置的备份与导入导出（Android 端）

### 修改内容

- 在「设置 → 关于与更新」新增「备份与迁移」分组，仅在 Android 手机端显示，Android TV 与其他平台保持隐藏；同步补充设置搜索索引条目与高亮锚点（备份当前设置、导出配置、导入配置）。
- 新增 `SettingsSnapshotCodec` 统一 `preferences.v1` 的编码、解码与旧版本迁移，设置保存、应用内备份、导出与导入共用同一字段映射，不改变快照版本 104。
- 应用内备份写入现有 SQLite `settings` 表的 `settings_backups.v1` 键（不修改数据库 schema），最多保留 10 份；列表显示时间与配置版本，支持覆盖恢复和删除，恢复前确认并以整包替换当前全部设置，持久化并同步主题、快捷键、界面模式、HDR、媒体控制与桌面图标等运行时副作用。
- 导出配置通过新增 MethodChannel `bilisail/settings_export` 与 `SettingsExportHandler` 写入公共下载目录 `Download/BiliSail/settings`（API 29+ 使用 MediaStore，API 28 及以下沿用 `WRITE_EXTERNAL_STORAGE` 权限与 `.partial` 原子改名）；成功后弹窗显示保存位置并支持复制路径。
- 导入配置使用 `file_selector` 选择 JSON 文件并限制 2 MB；JSON 格式损坏、非 BiliSail 配置或版本信息无效时整体拒绝并给出明确提示；可识别字段中的未知项与非法取值会跳过并统计报告，`schemaVersion` 高于 104 的文件同样跳过未知项并提示高版本。导入前确认弹窗说明将覆盖全部设置、与当前不同的设置项数量及将忽略的项目数；整包导入后部分成功以「导入完成」弹窗报告忽略项数。
- 补充 `SettingsController.replaceAll` 与完整替换的图标偏好处理，避免异步写入队列、快捷键提交或图标回滚丢失导入结果。

### 验证记录（2026-12-31）

- `dart format` 通过。
- `flutter analyze`（根应用全量）通过（无问题）。
- 定向测试 `flutter test test/features/settings/settings_backup_repository_test.dart test/features/settings/settings_backup_section_test.dart` 通过（21 项）：覆盖备份创建/列表/持久化/恢复/删除、10 份上限、导出 JSON 与文件名、导入整包替换与缺失项默认值、未知与非法字段跳过统计、高版本 schemaVersion 处理、格式损坏整体拒绝、旧快照迁移、导入确认弹窗与差异项数、备份/导出/导入界面流程，以及 Android 显示、TV/桌面隐藏、搜索索引与跳转。
- 定向回归 `flutter test test/features/settings` 全部 561 项通过（含原有设置页、搜索、重置、TV 与更新测试）。
- `flutter test test/core/platform/settings_file_storage_test.dart` 通过（4 项）：桌面回退写入、Android 通道保存、权限拒绝错误提示、非法文件名与超限内容拒绝。
- 真机 Android 导出权限流程、系统文件选择器、MediaStore 保存位置与 Kotlin 编译/APK 构建尚未验证。

### 改动文件

- `lib/features/settings/domain/settings_backup.dart`（新增）
- `lib/features/settings/data/settings_snapshot_codec.dart`（新增）
- `lib/features/settings/data/sqlite_settings_repository.dart`
- `lib/features/settings/application/settings_controller.dart`
- `lib/features/settings/application/settings_backup_controller.dart`（新增）
- `lib/features/settings/presentation/settings_backup_section.dart`（新增）
- `lib/features/settings/presentation/settings_screen.dart`
- `lib/features/settings/presentation/settings_search_index.dart`
- `lib/core/platform/settings_file_storage.dart`（新增）
- `lib/app/dependencies.dart`
- `android/app/src/main/kotlin/dev/bilisail/bilisail/SettingsExportHandler.kt`（新增）
- `android/app/src/main/kotlin/dev/bilisail/bilisail/MainActivity.kt`
- `test/features/settings/settings_backup_repository_test.dart`（新增）
- `test/features/settings/settings_backup_section_test.dart`（新增）
- `test/core/platform/settings_file_storage_test.dart`（新增）
- `gongneng.md`（本记录）

## 2026-12-31：发布 0.0.1+2（设置页搜索、设置备份与导入导出等）

### 修改内容

- `pubspec.yaml` 版本号由 `0.0.1+1` 升至 `0.0.1+2`（Android versionCode 102），Release tag `v0.0.1+2`。
- 合并 `feat/settings-search`（40ff2135，设置页搜索）与 `feat/settings-backup`（d6613069，设置配置的备份与导入导出）到 `master`。

### 更新日志（0.0.1+2）

- 新增设置页搜索（Android）：设置页顶部搜索框实时搜索全部设置项，点击结果跳转定位并高亮。
- 新增设置配置的备份与导入导出（Android）：应用内备份/恢复、导出 JSON 配置文件、从文件导入覆盖恢复。
- 搜索页热搜增强：新增「搜索页热搜置顶」开关、热搜展开全部/刷新/隐藏按钮与全屏热搜榜单页。
- 扫码登录支持「跳转哔哩哔哩登录」。
- 应用默认图标更换为帆船小电视新图标（透明背景）。

### 改动文件

- `pubspec.yaml`
- `gongneng.md`（本记录）

## 2026-12-31：修复 README 下载表更新工作流仓库地址仍指向上游

### 问题修复

- 发布 v0.0.1+2 后用 `gh release edit` 编辑 Release 说明，触发「Update README downloads」工作流失败：`tool/update-readme-downloads.cjs` 的 `releaseDownloads` 把仓库地址写死为上游 `https://github.com/CKopoer/BiliSail/releases`，fork 仓库 `maochenyu-me/BiliSail` 的 Release 链接校验不通过，报 `Invalid GitHub release URL.`（此前 Release 由 GITHUB_TOKEN 创建不触发 `release` 事件，所以 fork 后未暴露）。
- `tool/update-readme-downloads.cjs` 校验基准改为 `https://github.com/maochenyu-me/BiliSail/releases`；`tool/test-readme-downloads.cjs` 的模拟 Release/客户端上下文同步改为 fork 仓库。
- 用真实 `v0.0.1+2` Release 数据本地预演：更新后 README 下载表为 `v0.0.1+2`，Android arm64 指向本仓库 APK，其余平台显示「暂未提供」。

### 验证记录（2026-12-31）

- `node --test tool/test-readme-downloads.cjs`：12 项通过。
- `git diff --check` 通过。
- 未改动 `pages.yml`/`build-pages.cjs` 等其他上游站点的仓库判断。

### 改动文件

- `tool/update-readme-downloads.cjs`
- `tool/test-readme-downloads.cjs`
- `gongneng.md`（本记录）
