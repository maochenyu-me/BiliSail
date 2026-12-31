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
