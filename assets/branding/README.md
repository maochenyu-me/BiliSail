# BiliSail（哔帆）应用图标

设计历经三轮：2026-10-07 第一版帆船、第二轮 C「船帆角标」；2026-12-31 按用户在第三轮候选中选定的方案 B 第二版透明背景版（b2「小电视画框内的帆船」）更新为默认应用图标。

<!-- 二改开始：2026-12-31 采用第三轮方案 B 第二版透明背景版作为当前默认图标 -->
## 当前设计与文件（2026-12-31）

当前采用第三轮方案 B 第二版透明背景版 `b2-tv-frame-sail-rich-transparent`：去掉整幅白色画布底，背景透明，粉色渐变小电视外框与圆头天线、白色 bezel、屏幕内的蓝天、太阳、云朵、海浪和蓝色帆船保持实色；外框之外为透明区域（四角 alpha=0）。这是按用户要求从白底满版版切换而来。

- [app_icon_source.svg](app_icon_source.svg)：当前默认图标的矢量源，原样复制自 [第三轮候选 B2 透明背景 SVG](candidates-v3/b2-tv-frame-sail-rich-transparent.svg)，画布 `0 0 1024 1024`。
- [app_icon.png](app_icon.png)：由矢量源通过 `resvg-py 0.5.0` 渲染的 1254 × 1254 RGBA 透明背景图稿，四角 alpha=0，框内白色 bezel 与屏幕保持不透明实色。
- [第三轮候选目录](candidates-v3/)：保留 A「帆船与小电视徽章」[a-sail-boat-tv-badge.svg](candidates-v3/a-sail-boat-tv-badge.svg) / [PNG](candidates-v3/a-sail-boat-tv-badge.png)、B「小电视画框」[b-tv-frame-sail.svg](candidates-v3/b-tv-frame-sail.svg) / [PNG](candidates-v3/b-tv-frame-sail.png)、B 第二版白底满版 [b2-tv-frame-sail-rich.svg](candidates-v3/b2-tv-frame-sail-rich.svg) / [PNG](candidates-v3/b2-tv-frame-sail-rich.png)、B 第二版透明背景版（选中）[b2-tv-frame-sail-rich-transparent.svg](candidates-v3/b2-tv-frame-sail-rich-transparent.svg) / [PNG](candidates-v3/b2-tv-frame-sail-rich-transparent.png)、C「小电视与小船并排」[c-tv-and-boat-side-by-side.svg](candidates-v3/c-tv-and-boat-side-by-side.svg) / [PNG](candidates-v3/c-tv-and-boat-side-by-side.png)。候选文件原样保留，不改写。
- [生成脚本](../../tool/generate_app_icons.py)：从 `app_icon.png` 生成 Android 五密度 PNG、Windows 七种 ICO 尺寸、macOS 七种 AppIcon 尺寸、iOS AppIcon 全尺寸及 Linux 256 px 图标；默认图标仍生成 55 dp（220 px）自适应前景资源，但桌面不再引用该自适应 XML，备选粉红小电视保持原 56 dp 自适应图标。
- [检查脚本](../../tool/check_app_icons.py)：核对两套原图、平台尺寸、像素与 iOS 不透明格式；两套均为透明原图，四角须 alpha=0，默认图标额外核对不存在 `mipmap-anydpi-v26/ic_launcher.xml`、Android 五密度传统 PNG 与透明原图缩放一致，以及 macOS 可见图案宽度占比（约 0.914），备选仍校验白底自适应 XML 与前景安全区。

当前图稿 `app_icon.png` SHA-256：`b4a57732d940a758709f2800fa14dce530afc5cfd9bd46c725be866ecaad836f`。

当前矢量源 `app_icon_source.svg`（持久化 LF 换行后）SHA-256：`a500812221e616e8dbd27dc62be047f02d37a2f4bc79d9db6b8ae955d8e2fa7b`。

### Android 自适应图标处理

<!-- 二改开始：2026-12-31 放弃透明自适应背景，默认图标改用透明传统 PNG -->
此前将默认 `mipmap-anydpi-v26/ic_launcher.xml` 背景层改为 `@android:color/transparent` 后，Android 桌面仍将自适应图标背景绘制为黑色方块，因为系统自适应图标的背景层必须是不透明颜色（透明资源会按黑色处理）。因此已删除默认 `mipmap-anydpi-v26/ic_launcher.xml`，让 `@mipmap/ic_launcher`（应用与 `LauncherDefault` 别名）在 API 26 及以上回退到透明的传统五密度 `mipmap-*/ic_launcher.png`（四角 alpha=0，桌面可完整显示透明外形）；`drawable-xxxhdpi/ic_launcher_foreground.png` 保留生成以兼容旧资源引用，但不再参与默认桌面图标合成。备选粉红小电视仍使用白底自适应图标 `mipmap-anydpi-v26/ic_launcher_bilibili.xml`（背景 `@android:color/white`）与原有 56 dp 透明前景，未改动。
<!-- 二改结束 -->

### 重建命令

从矢量源重新渲染 1254 px 默认图稿（Windows PowerShell）：

```text
uv run --with pillow==12.3.0 --with resvg-py==0.5.0 python -c "from pathlib import Path; import resvg_py; Path('assets/branding/app_icon.png').write_bytes(resvg_py.svg_to_bytes(svg_path='assets/branding/app_icon_source.svg', width=1254, height=1254))"
```

重新生成各平台图标资源：

```text
uv run --with pillow==12.3.0 --with resvg-py==0.5.0 python tool/generate_app_icons.py
```

重新核对尺寸、像素与安全检查：

```text
uv run --with pillow==12.3.0 --with resvg-py==0.5.0 python tool/check_app_icons.py
```

MSIX 的 `tool/build-release.ps1` 同样读取 `app_icon.png`，继续生成 targetsize、unplated、lightunplated 与 PRI。替换资源不等于系统已安装应用的图标缓存立即更新，也不代表 Android/macOS 设备显示已验收。

### 当前版验证（2026-12-31）

- `app_icon.png` 为 1254 × 1254 RGBA，四角 alpha=0；`app_icon_source.svg` 与候选 B2 透明背景 SVG 内容一致。
- 默认 `mipmap-anydpi-v26/ic_launcher.xml` 已删除，`@mipmap/ic_launcher` 回退到透明的传统五密度 `mipmap-*/ic_launcher.png`；`mipmap-anydpi-v26/ic_launcher_bilibili.xml` 保持 `@android:color/white` 白底与前景引用；`AppIconHandler` 的 Recents 图标在 API 26–27 通过 `getDrawable` + `draw` 绘制位图，默认位图 PNG 与备选自适应 XML 均可用。
- `uv run --with pillow==12.3.0 --with resvg-py==0.5.0 python tool/check_app_icons.py` 通过：79 项资源检查，包含默认图标与备选粉红小电视的 Android 五密度、两套 ICO 的 16/24/32/48/64/128/256 px、两套 iOS/iPadOS 全部声明尺寸、默认 macOS 七尺寸和 Linux 256 px；默认图标 Android 自适应前景透明、位于 66 dp 安全圆内且可见宽度占比约 0.70，macOS 1024 px 可见图案宽度占比约 0.914，iOS 图标为合成白底不透明 RGB。
- `generate_app_icons.py` 重新生成后备选 `bilibili_pink.*`、`BilibiliIcon.appiconset` 与相关备选资源无改动；`git diff --check` 通过。
- 本轮未构建或安装应用；Android 真机、macOS Dock、Windows Shell 与已安装版本图标缓存的实际显示尚未实测。

<!-- 二改结束 -->

## 可选图标（2026-10-30）

“设置 → 外观 → 应用图标”仅提供默认的哔帆图标与“粉红小电视”，不提供蓝色版本。

- [bilibili_source.svg](bilibili_source.svg) 原样取自 [Simple Icons 的 Bilibili 图标](https://github.com/simple-icons/simple-icons/blob/90646e4bf7f3b89df6c37e65baf3e7bc759a517c/icons/bilibili.svg)，固定提交 `90646e4bf7f3b89df6c37e65baf3e7bc759a517c`，SHA-256 为 `0b31005ccf765a9d37be2c42f1d36e44572ccadb088250626d9905ae5d4f3d21`，源项目为 CC0，保留[许可原文](bilibili_LICENSE.md)。这份独立矢量素材不是原船帆图稿、官网旧版 JPEG 或 `biliicon.ttf` 的字标。
- [bilibili_pink.svg](bilibili_pink.svg) 仅设置 `#FB7299` 填色和安全边距，通过固定开发工具 `resvg-py 0.5.0` 渲染为透明 [bilibili_pink.png](bilibili_pink.png)，1254 × 1254，SHA-256 为 `1f28bac11797840eab6e5d1ffc8479cc48b7827599540defd2f5ac19404b9aee`。不增加应用运行依赖。
- `generate_app_icons.py` 从两份高分辨率图稿生成平台资源。Linux 窗口图标从 Flutter 资产读取 1254px 原图，应用菜单使用分发包中的 256px 同源图标。
- macOS 默认 AppIcon 从 `app_icon.png` 直接缩放，保留原图边距，由 AppKit 恢复安装图标。仅运行时替换 Dock 图标的[粉红小电视](bilibili_pink_macos.icns)在 1024px 透明画布上居中放置 820px 图稿，逻辑尺寸为 512pt。两套资源都包含 16/32/64/128/256/512/1024px 表示。应用内预览及侧边栏使用原 PNG，侧边栏随已保存的设置切换并保持 36 × 36 逻辑像素。
- Android 通过两个启动别名切换桌面图标，正式与 `.test` 开发包分别保持选择。API 26 起默认哔帆图标不再提供自适应 XML，回退为透明传统五密度 PNG；粉红小电视仍使用白底自适应图标与带留白的前景，API 24–25 使用原五密度 PNG。iOS 和 iPadOS 两套图标以 1024px 白底居中放置 800px 图稿，通过系统备用图标 API 切换。桌面刷新速度、旧固定快捷方式及系统提示由系统决定。
- Windows 改变运行中窗口的大/小图标，新播放窗口沿用选择，播放窗标题栏返回按钮仍保留；任务栏分组与固定入口可能继续使用安装图标。macOS 只改变运行中的 Dock 图标；Linux 只改变窗口图标，Wayland/桌面环境可能优先显示 `.desktop` 中的安装图标。已有快捷方式、安装包、访达、启动台和 Linux 应用菜单图标不自动替换。
- 选择保存在现有设置快照，旧值或非法值回退哔帆，恢复默认同步恢复图标。移动端启动读取系统保留的图标，避免 iOS 启动时重复弹提示；桌面启动重新应用已保存选择。切换与保存串行，保存失败尝试恢复原生图标，失败会显示重试提示。

验证与未测项见[应用图标切换记录](../../docs/validation/app-icon-switching.md)。Bilibili 标识的权利仍归原权利人，本次采用不声明品牌或素材再分发授权。

## 第二轮 C「船帆角标」（历史设计）

设计日期：2026-10-07。用户要求结合 BiliSail 名称与 B 站图标，重新设计原先复用的 UWP 启动图标。第二轮采用 C「船帆角标」：以 B 站小电视为主体，保留粉色圆角外框、双天线、斜眼与嘴形，右下角加入小型蓝色船帆。屏幕内部为白色，外围透明；小电视在小尺寸下保持主要辨识度。2026-10-07 按用户选择设为应用图标，同日按要求在原画布中心等比放大主体 10%，保留造型和全部平台输出尺寸；根 README 顶部继续以 144 × 144 展示当前图稿。

以下预览、对比与放大记录均保留为第二轮 C 版历史资料：

- [icon_preview.png](icon_preview.png)：C 版 16、24、32、48、64、128 px 在浅色、深色背景上的预览。
- [icon_scale_comparison.png](icon_scale_comparison.png)：C 版 24、30、36、48、64 px 的放大前后对比，上行原图、下行放大 10%；浅色／深色背景上的图标按实际像素尺寸展示。
- [第二轮三个方案](candidates-v2/README.md)：A、B、C 原图及并排预览全部保留；放大前图稿保存在 [C 原图](candidates-v2/c-sail-corner.png)，原多尺寸预览保存在 [icon_preview_v2.png](icon_preview_v2.png)。
- [app_icon_v1.png](app_icon_v1.png) 与 [icon_preview_v1.png](icon_preview_v1.png)：保留第一版帆船图标与预览，生成提示词见下文历史记录。
- [主体缩放脚本](../../tool/scale_app_icon.ps1)：仅用于从保留的 C 原图重建放大 10% 的 C 版图稿，不再用于当前默认图标。

第二轮 C 版放大后图稿 SHA-256：`8bfa0684f99c9a530abf155f480e4ca1ef1c7a57b7c7c463f602980397b5d3e9`。

放大前 C 原图 SHA-256：`9afcde924a2464fbfe0664b4a5d3e6d9eb32d98447da562c59d94a2239d39df8`。

第一版保留原图 SHA-256：`92011d5873166eb9e8eca38d032ff162ba95f05a103f293701e3ad8273f73df6`。

第二轮 C 版设计的完整提示词与编辑输入 URL 见 [第二轮 prompts.json](candidates-v2/prompts.json)中的 C 条目，使用内置 `image_gen`，透明背景参数为 `true`。主体放大时先用内置 `image_gen` 生成预览；测量结果约为 11%，且有细微重绘，因此没有采用生成预览。最终资源直接从保留的 C 原图进行几何缩放，参数、预览提示词与结果说明见 [放大记录](scale-10-percent.json)。

重建 C 版主体放大的历史图稿（Windows，输出会覆盖 `assets/branding/app_icon.png`，仅作历史复现）：

```text
pwsh -NoProfile -File tool/scale_app_icon.ps1
```

画布中心为 `(627, 627)`，像素坐标按 `p' = center + 1.10 × (p - center)` 变换，使用 System.Drawing HighQualityBicubic 插值。可见轮廓按 alpha 大于 128 测量，从 1073 × 971 增至 1180 × 1068 px；边界取整产生的比例差异不足一个像素。天线、小船帆和脚部完整保留。

## 第二轮 C 版验证（历史记录）

- 画布保持 1254 × 1254，RGBA 与透明边角保留；最终图稿通过固定 1.10 倍几何缩放生成，A、B、C 原图及第一版原图都保留在项目内。
- Android 5 个、macOS 7 个 PNG 和 Windows 7 个 ICO 尺寸已从同一原图重新生成，保留透明边角；MSIX 继续从同一路径生成普通、targetsize 和两种主题 unplated 资源。
- 根 README 顶部使用本地相对路径 `assets/branding/app_icon.png` 展示图标。
- 浅色／深色放大前后对比已生成，Windows 24 px ICO 的可见轮廓约为 23 × 20 px，放大前约为 21 × 18 px。
- 资源检查通过：1254 px 画布、1.10 倍缩放轮廓、透明边角、保留候选、12 个平台 PNG 与 7 个 ICO 尺寸及像素、资源说明中的本地链接；`tool/check.ps1 -SkipPub` 全部通过，`git diff --check` 通过。
- 系统已安装版本的图标缓存、Windows Shell、Android 真机和 macOS Dock 实际显示尚未实测；MSIX 需重新打包后安装才能检查任务栏。

## C 版放大前验证（历史记录）

- 资源检查通过：12 个平台 PNG 的像素与原图缩放一致，7 个 ICO 尺寸保留透明度；12 个原 UWP 业务资源哈希不变，264 条本地文档路径和 README 图片引用通过检查。
- `tool/check.ps1 -SkipPub` 通过：根应用 881、`bili_api` 269、`bili_player` 22、`bili_danmaku` 32 项测试全部通过，各自格式与静态分析通过；`git diff --check` 通过。
- 本轮未构建或安装应用；系统已安装版本的图标缓存、Windows Shell、Android 真机和 macOS Dock 实际显示尚未实测。

## 第一版验证（历史记录）

- Android 5 个、macOS 7 个 PNG 的尺寸与 RGBA 格式通过检查，像素与原图的 Lanczos 缩放结果一致，四角透明。
- Windows ICO 包含 16、24、32、48、64、128、256 共 7 个尺寸，保留透明度；Windows RC、Android manifest、macOS Contents.json 和 MSIX 脚本的引用已核对。
- 浅色／深色多尺寸预览已查看；12 个原 UWP 业务资源的哈希保持不变，本轮资源说明的本地链接与 `git diff --check` 通过。
- 已执行 `tool/check.ps1 -SkipPub`，在根应用格式检查阶段被其他进行中改动阻塞：`playback_session.dart`、`watch_later_queue_panel.dart` 不符合格式；未改动这些文件，后续分析／测试阶段未由该命令执行。
- 本轮未构建或安装应用；Windows Shell 的实际显示与缓存刷新、Android 真机和 macOS Dock 显示尚未实测。

## 参考来源与采用范围

以下公开素材于 2026-10-07 从官网页面定位和查看，仅作设计参考，未作为应用资源分发：

| 页面 | 素材 | 用途 |
| --- | --- | --- |
| [Bilibili 官网](https://www.bilibili.com/) | [首页 apple-touch-icon](https://i0.hdslb.com/bfs/static/jinkela/long/images/512.png) | 粉色、小电视轮廓的视觉参考 |
| [官方下载中心](https://app.bilibili.com/) | [页面小电视图标](https://i0.hdslb.com/bfs/activity-plat/static/20220518/49ddaeaba3a23f61a6d2695de40d45f0/2nqyzFm9He.jpeg) | 蓝色、倾斜双眼和圆角比例的视觉参考 |

第一版图稿使用内置 `image_gen` 生成并精修；第二轮以官方下载中心小电视为编辑输入，保留主要造型并加入航行元素，采用其中的 C 版；第三轮候选为矢量 SVG 方案，用户选定 B2「小电视画框内的帆船」后成为当前默认图标。官网输入原图未直接打包到应用。Bilibili 标识的权利归其权利人，本记录不声明品牌授权。项目是独立第三方客户端，项目整体许可证状态见 [第三方来源说明](../../THIRD_PARTY_NOTICES.md)。

## 第一版初稿提示词

```text
Use case: logo-brand.
Asset type: production application launcher icon for BiliSail (Chinese name 哔帆), a Bilibili third-party video client for Windows, Android and macOS.
Primary request: create one distinctive original sailboat emblem that combines Sail with the friendly small-TV personality of Bilibili. The official download-center mascot was inspected: a chunky rounded television body, two short tilted rectangular eyes, and antenna-like strokes. Use these only as visual inspiration, and reinterpret them as a sailboat rather than copying the official logo.
Subject and composition: a compact cheerful sailboat, upright and optically centered. A large vivid Bilibili-style pink curved triangular mainsail and a smaller cyan-blue triangular jib create a strong simple sail silhouette. Below them, the boat hull itself is a thick rounded pink trapezoid / compact TV-like hull with two bold small white tilted rectangular eyes. The hull must read as both boat and friendly video mascot, not a television pasted on a boat. A single restrained cyan-blue curved wave under the hull completes the sailing idea. Integrate the mast cleanly. Use few bold shapes and purposeful negative-space gaps that remain legible at 24 to 48 pixels. The icon occupies about 82% of the square canvas, with balanced clear margins on all four sides.
Style: premium clean flat vector-style logo, smooth precise edges, gently rounded corners, playful but polished, confident graphic silhouette. Flat solid colors: main pink #FB7299 and cyan #00AEEC, white eyes only. No gradients, no textures, no 3D, no drop shadow, no sparkle, no extra nautical decoration.
Background: genuinely transparent RGBA, no white or colored tile, no rounded-square background, no mockup, no checkerboard drawn into the picture.
Text: none. No letters, no BiliSail wordmark, no Chinese, no bilibili lettering, no watermark.
Output: one single finished icon only, square high-resolution image, no multiple variants, no presentation board.
```

## 第一版精修提示词

输入为初稿图片，保留图形身份；背景透明参数在两次调用中均为 `true`。提示词中的颜色、边距是生成目标，实际像素以保存原图为准。

```text
Use case: precise-object-edit / logo-brand. Edit target: the supplied BiliSail sailboat application icon. Keep exactly the same design identity: pink curved mainsail to the right, cyan triangular jib to the left, pink friendly boat/TV hull with two white tilted rectangular eyes, and one cyan wave underneath. Keep the same color placement and cheerful simple personality. Refine it into a crisp production flat logo.
Change only these production refinements: (1) Absolutely uniform solid pink #FB7299 and uniform solid cyan #00AEEC, pure white eyes; remove ALL shading, gradients and textures from each shape. (2) Clean the entire transparent alpha silhouette and every negative-space gap. Remove stray magenta, cyan or white specks, wisps and halos around the mast, between the sails, between the hull and the wave, and along all boundaries. Clean smooth antialiased outlines only. (3) Make the mark more compact and balanced for a square application icon: slightly shorten the upper mast/sail so the full emblem occupies roughly 80% canvas width and 80% canvas height, centered with about 10% margins. Preserve the sailboat silhouette and gently rounded thick shapes. (4) Maintain generous crisp open gaps, especially between mast and blue jib and between hull and wave; no skinny hairlines. The two white eyes should remain large and recognizable at small sizes.
Background must be truly transparent RGBA everywhere outside the solid emblem, including all negative-space holes. No tile or backdrop, no shadow, no text, no checkerboard baked into image, no additional elements. One finished square icon only.
```
