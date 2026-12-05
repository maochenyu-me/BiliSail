# app 分支：Android-only 分支约定

日期：2026-12-05。状态：已落地工作流、包名与签名边界，未完成 CI 实机验证。

`app` 分支是二次开发分支，**只维护 Android**。上游 `master` 保持原样，仅用于合并上游改动对照；上游构建覆盖 Linux／iPhone／Android／Windows，本分支不承接这些平台的发布责任。

## 分支与发布流程

1. 改动从 `app` 拉功能分支（`feat/…`、`fix/…`）。
2. 功能分支推送后，工作流构建**测试包**，用于手机实机验证。
3. 实机验证通过后合并回 `app`，再触发构建**正式包**。

改动原则：尽量不触碰上游共用代码路径，降低后续 `master` 合并成本。必要改动集中在工作流、`android/`、`tool/` 的 Android 相关脚本。

## 包名与签名

| 构建 | applicationId | 桌面名称 | 签名 |
| --- | --- | --- | --- |
| 本地 `debug` / `profile` | `dev.bilisail.bilisail.debug` | BiliSail 测试版 | Android debug key |
| CI 测试包（push／PR／release 预览签名） | `dev.bilisail.bilisail.debug` | BiliSail 测试版 | 临时 debug key |
| 正式包 | `dev.bilisail.bilisail.fork` | BiliSail Fork | 仓库固定 fork keystore |

正式包签名信息（2026-12-05 配置）：

- keystore `release.jks`，PKCS12，4096-bit RSA，alias `bilisail-fork`，有效期 36500 天。
- 证书 SHA-256：`232619060b429ccb796201d0e648b8372d2ec31377bcf575fae3fabe217d205c`。
- GitHub 仓库配置：secrets `ANDROID_KEYSTORE_BASE64`／`ANDROID_KEYSTORE_PASSWORD`／`ANDROID_KEY_ALIAS`／`ANDROID_KEY_PASSWORD`，variable `ANDROID_SIGNING_CERTIFICATE_SHA256`（上列指纹，小写无冒号，供 `Confirm-AndroidApkSigning` 校验）。
- keystore 是正式包唯一身份，**不在仓库内**，须离线多份备份；丢失后同包名新版本无法覆盖升级，用户需卸载重装并丢数据。轮换须同步更新全部四项 secret、variable 与本文件。

- 三者与上游 `dev.bilisail.bilisail` 互不覆盖，可同机并存；账号、数据库、缓存按包名天然隔离。
- 测试包与正式包签名不同，**不可互相覆盖升级**；切换身份须卸载重装，会丢失该包名下的本地数据。
- `namespace` 保持 `dev.bilisail.bilisail` 不变，Kotlin 源码与 `activity-alias` 的绝对组件名不随之改动。
- 实现位置：`android/app/build.gradle.kts` 的 `defaultConfig` 与 `buildTypes`；期望包名由 `tool/android-signing.ps1` 的 `Get-AndroidExpectedPackage` 依签名状态返回，`tool/build-release.ps1` 用其断言 APK。

## 工作流

- `.github/workflows/ci.yml`：`prepare` 固定只启用 Android，构建矩阵只有 `android-arm64`。push／PR 产出测试包（`.debug` 身份、临时 debug 签名）；`workflow_call`（发布复用）才接收 fork keystore secrets 并产出正式包。
- `.github/workflows/release.yml`：输入仅保留 `version`／`reuse_ci_build`／`enable_android`，其余平台开关与 MSIX secrets 已移除。
- `native-mux` 作业保留 Linux 原生回归：Android APK 内嵌同一份 mux 组件，其原生用例仍需要 Linux 构建。
- `tool/check.ps1 -AndroidOnly`：Lint 阶段跳过 Windows／macOS／iOS／Linux 的打包与原生检查。**不带该开关时行为与上游完全一致**，上游路径不受影响。

## 已知限制

- 本机 Flutter 3.41.0／Dart 3.11.1 低于 `pubspec.yaml` 与 `packages/bili_mux` 要求的 Dart 3.14.0，无法本机完成 `flutter build apk`；构建验证依赖 CI 的 Flutter main SDK。
- PowerShell 5.1 读取无 BOM 的 UTF-8 中文脚本会乱码。`tool/android-development.ps1`、`tool/test-android-development.ps1` 已加 UTF-8 BOM；后续编辑中文脚本须保持 BOM，不要用 PowerShell 简单改写。
- `tool/test-android-signing.ps1` 使用 `SHA256.HashData`（PS 7 专有），PS 5.1 下无法运行；CI 使用 pwsh 7 不受影响。

## 验证状态

离线单元检查通过（`tool/test-android-version.ps1` 42 项、`test-android-development.ps1` 8 项、`test-android-media-notification.ps1` 25 项），工作流与脚本的 YAML／语法解析通过。**尚未完成** CI 实机构建、APK 安装与播放验收，不得据此宣布可用。