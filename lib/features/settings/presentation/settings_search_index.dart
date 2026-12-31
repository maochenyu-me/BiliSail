// 二改开始：设置页搜索索引与匹配逻辑（独立文件，便于维护）
import '../domain/settings_category.dart';
import '../domain/shortcut_settings.dart';
import 'settings_directory.dart';

class SettingsSearchEntry {
  const SettingsSearchEntry({
    required this.id,
    required this.category,
    required this.group,
    required this.title,
    this.keywords = '',
    this.fallbackId,
  });

  /// 设置项的唯一锚点 ID，与界面中的 SettingsSearchAnchor 对应。
  final String id;
  final SettingsCategory category;
  final String group;
  final String title;

  /// 额外别名关键词，空格分隔。
  final String keywords;

  /// 当前条件不满足、界面未渲染时用于兜底的更稳定设置项 ID。
  final String? fallbackId;
}

const _pageActions = {
  ShortcutAction.closeTab,
  ShortcutAction.newTab,
  ShortcutAction.nextTab,
  ShortcutAction.previousTab,
  ShortcutAction.refresh,
  ShortcutAction.toggleSidebar,
  ShortcutAction.returnToBrowser,
  ShortcutAction.switchPlaybackWindow,
  ShortcutAction.toggleMaximized,
  ShortcutAction.bossKey,
  ShortcutAction.previousPlayback,
  ShortcutAction.nextPlayback,
};

const _baseEntries = <SettingsSearchEntry>[
  // 外观与显示
  SettingsSearchEntry(
    id: 'appearance.theme',
    category: SettingsCategory.appearance,
    group: '应用主题',
    title: '应用主题',
    keywords: '主题 深色 浅色 跟随系统 中性深灰 暗色 外观 theme',
  ),
  SettingsSearchEntry(
    id: 'appearance.appIcon',
    category: SettingsCategory.appearance,
    group: '应用主题',
    title: '应用图标',
    keywords: '图标 logo 桌面图标 app icon',
    fallbackId: 'appearance.theme',
  ),
  SettingsSearchEntry(
    id: 'appearance.interfaceMode',
    category: SettingsCategory.appearance,
    group: '电视与设备',
    title: '界面模式',
    keywords: '电视 标准界面 电视界面 遥控器',
    fallbackId: 'appearance.theme',
  ),
  SettingsSearchEntry(
    id: 'appearance.tvSafeInset',
    category: SettingsCategory.appearance,
    group: '电视与设备',
    title: '电视安全区',
    keywords: '安全区 安全边距 电视 过扫描',
    fallbackId: 'appearance.interfaceMode',
  ),
  SettingsSearchEntry(
    id: 'appearance.tvResourceMode',
    category: SettingsCategory.appearance,
    group: '电视与设备',
    title: '电视资源模式',
    keywords: '电视 资源 性能 省内存',
    fallbackId: 'appearance.interfaceMode',
  ),
  SettingsSearchEntry(
    id: 'appearance.font',
    category: SettingsCategory.appearance,
    group: '字体与缩放',
    title: '界面字体',
    keywords: '字体 字体预览 抖音美好体 系统字体 font',
  ),
  SettingsSearchEntry(
    id: 'appearance.systemFont',
    category: SettingsCategory.appearance,
    group: '字体与缩放',
    title: '系统字体选择',
    keywords: '选择系统字体 已安装字体 字体 font',
    fallbackId: 'appearance.font',
  ),
  SettingsSearchEntry(
    id: 'appearance.scale',
    category: SettingsCategory.appearance,
    group: '字体与缩放',
    title: '界面缩放',
    keywords: '缩放 界面大小 大小 比例 scale',
  ),
  SettingsSearchEntry(
    id: 'appearance.transitions',
    category: SettingsCategory.appearance,
    group: '字体与缩放',
    title: '全局过渡动画',
    keywords: '动画 过渡 动效 关闭动画 transition',
  ),
  SettingsSearchEntry(
    id: 'appearance.fullTextTooltips',
    category: SettingsCategory.appearance,
    group: '字体与缩放',
    title: '显示全文提示',
    keywords: 'tooltip 悬停 长按 全文 提示 截断',
  ),
  SettingsSearchEntry(
    id: 'appearance.searchTrendingFirst',
    category: SettingsCategory.appearance,
    group: '搜索页',
    title: '搜索页热搜置顶',
    keywords: '搜索 热搜 置顶 搜索历史 搜索页',
  ),
  SettingsSearchEntry(
    id: 'appearance.orientation',
    category: SettingsCategory.appearance,
    group: '屏幕与方向',
    title: '应用方向',
    keywords: '方向 竖屏 横屏 旋转 屏幕方向 orientation',
  ),

  // 导航与布局
  SettingsSearchEntry(
    id: 'layout.navigationMode',
    category: SettingsCategory.layout,
    group: '工作区',
    title: '页面导航模式',
    keywords: '标签页 单标签 双标签 多标签 导航 工作区',
  ),
  SettingsSearchEntry(
    id: 'layout.tabClose',
    category: SettingsCategory.layout,
    group: '工作区',
    title: '关闭标签页（可多选）',
    keywords: '关闭标签 关闭标签页 鼠标中键 右键 双击',
    fallbackId: 'layout.navigationMode',
  ),
  SettingsSearchEntry(
    id: 'layout.allowConcurrentPlayback',
    category: SettingsCategory.layout,
    group: '工作区',
    title: '允许多个标签页同时播放',
    keywords: '并发 同时播放 多标签 声道 音频',
  ),
  SettingsSearchEntry(
    id: 'layout.playbackTabLimit',
    category: SettingsCategory.layout,
    group: '工作区',
    title: '多标签页播放容量',
    keywords: '标签页 数量 上限 容量 无限制 播放标签',
  ),
  SettingsSearchEntry(
    id: 'layout.showSidebarInPlaybackTabs',
    category: SettingsCategory.layout,
    group: '工作区',
    title: '在播放标签页显示侧边栏',
    keywords: '播放标签 侧边栏 侧栏',
  ),
  SettingsSearchEntry(
    id: 'layout.predictiveBack',
    category: SettingsCategory.layout,
    group: '工作区',
    title: '预测式返回动画',
    keywords: '返回 手势 动画 预测 Android',
    fallbackId: 'layout.navigationMode',
  ),
  SettingsSearchEntry(
    id: 'layout.navigationBarMode',
    category: SettingsCategory.layout,
    group: '导航栏',
    title: '导航栏模式',
    keywords: '底栏 侧边栏 导航 导航栏',
  ),
  SettingsSearchEntry(
    id: 'layout.sidebarStyle',
    category: SettingsCategory.layout,
    group: '导航栏',
    title: '侧栏样式',
    keywords: '侧栏 侧边栏 图标 完整侧栏',
  ),
  SettingsSearchEntry(
    id: 'layout.wideTabAlignment',
    category: SettingsCategory.layout,
    group: '导航栏',
    title: '宽屏顶部标签栏布局',
    keywords: '宽屏 顶部标签 标签栏 对齐 居中',
  ),
  SettingsSearchEntry(
    id: 'layout.navigationBreakpoint',
    category: SettingsCategory.layout,
    group: '导航栏',
    title: '导航栏自动切换阈值',
    keywords: '导航栏 阈值 断点 宽屏 响应式 自动切换',
  ),
  SettingsSearchEntry(
    id: 'layout.homeTabs',
    category: SettingsCategory.layout,
    group: '首页标签管理',
    title: '标签显示与排序',
    keywords: '首页 标签 排序 隐藏 显示 直播 动态 首页标签管理',
  ),
  SettingsSearchEntry(
    id: 'layout.defaultDynamicTab',
    category: SettingsCategory.layout,
    group: '首页标签管理',
    title: '动态页默认标签',
    keywords: '动态 默认标签 首页标签',
    fallbackId: 'layout.homeTabs',
  ),
  SettingsSearchEntry(
    id: 'layout.homeCardCover',
    category: SettingsCategory.layout,
    group: '卡片布局',
    title: '首页卡片封面比例',
    keywords: '封面 比例 卡片 首页 16:9 4:3',
  ),
  SettingsSearchEntry(
    id: 'layout.dynamicCardCover',
    category: SettingsCategory.layout,
    group: '卡片布局',
    title: '动态卡片封面比例',
    keywords: '封面 比例 卡片 动态 16:9 4:3',
  ),
  SettingsSearchEntry(
    id: 'layout.mineCardCover',
    category: SettingsCategory.layout,
    group: '卡片布局',
    title: '我的卡片封面比例',
    keywords: '封面 比例 卡片 我的 16:9 4:3',
  ),
  SettingsSearchEntry(
    id: 'layout.videoGridBreakpoint',
    category: SettingsCategory.layout,
    group: '卡片布局',
    title: '视频卡片列数阈值',
    keywords: '视频 卡片 列数 网格 阈值 断点 响应式',
  ),

  // 推荐与过滤
  SettingsSearchEntry(
    id: 'recommendation.source',
    category: SettingsCategory.recommendation,
    group: '推荐与精选',
    title: '推荐来源',
    keywords: '推荐 Web App 桌面端 PC 来源',
  ),
  SettingsSearchEntry(
    id: 'recommendation.appColumn',
    category: SettingsCategory.recommendation,
    group: '推荐与精选',
    title: 'App 推荐请求列数',
    keywords: 'App 推荐 列数 请求',
  ),
  SettingsSearchEntry(
    id: 'recommendation.featuredSource',
    category: SettingsCategory.recommendation,
    group: '推荐与精选',
    title: '精选视频流来源',
    keywords: '精选 视频流 来源 桌面端 移动端 Story',
  ),
  SettingsSearchEntry(
    id: 'recommendation.openStoryCardsInFeed',
    category: SettingsCategory.recommendation,
    group: '推荐与精选',
    title: '首页 Story 卡进入上下滑模式',
    keywords: '首页 Story 卡片 上下滑 模式',
  ),
  SettingsSearchEntry(
    id: 'recommendation.reportInteractions',
    category: SettingsCategory.recommendation,
    group: '推荐与精选',
    title: '上报推荐卡片曝光和点击',
    keywords: '上报 曝光 点击 推荐 反馈',
  ),
  SettingsSearchEntry(
    id: 'recommendation.homeAsGuest',
    category: SettingsCategory.recommendation,
    group: '使用游客身份获取推荐',
    title: '首页推荐（游客身份）',
    keywords: '首页推荐 游客 未登录 身份 guest',
  ),
  SettingsSearchEntry(
    id: 'recommendation.popularAsGuest',
    category: SettingsCategory.recommendation,
    group: '使用游客身份获取推荐',
    title: '综合热门（游客身份）',
    keywords: '综合热门 热门 游客 未登录 身份 guest',
  ),
  SettingsSearchEntry(
    id: 'recommendation.featuredAsGuest',
    category: SettingsCategory.recommendation,
    group: '使用游客身份获取推荐',
    title: '精选与上下滑（游客身份）',
    keywords: '精选 上下滑 Story 游客 未登录 身份 guest',
  ),
  SettingsSearchEntry(
    id: 'recommendation.liveAsGuest',
    category: SettingsCategory.recommendation,
    group: '使用游客身份获取推荐',
    title: '直播推荐（游客身份）',
    keywords: '直播推荐 直播 游客 未登录 身份 guest',
  ),
  SettingsSearchEntry(
    id: 'recommendation.keepPrevious',
    category: SettingsCategory.recommendation,
    group: '刷新',
    title: '保留首页推荐刷新',
    keywords: '刷新 保留 首页推荐 历史',
  ),
  SettingsSearchEntry(
    id: 'recommendation.showPreviousMarker',
    category: SettingsCategory.recommendation,
    group: '刷新',
    title: '显示上次看到位置提示',
    keywords: '上次看到 位置 提示 刷新',
  ),
  SettingsSearchEntry(
    id: 'recommendation.minLikeRatio',
    category: SettingsCategory.recommendation,
    group: '内容过滤',
    title: '最低点赞率',
    keywords: '点赞率 过滤 阈值 内容过滤',
  ),
  SettingsSearchEntry(
    id: 'recommendation.titleKeywords',
    category: SettingsCategory.recommendation,
    group: '内容过滤',
    title: '标题关键词过滤',
    keywords: '标题 关键词 过滤 屏蔽',
  ),
  SettingsSearchEntry(
    id: 'recommendation.uploaderKeywords',
    category: SettingsCategory.recommendation,
    group: '内容过滤',
    title: 'UP 主名称关键词过滤',
    keywords: 'UP主 UP 主 名称 关键词 过滤 屏蔽 黑名单',
  ),
  SettingsSearchEntry(
    id: 'recommendation.categoryKeywords',
    category: SettingsCategory.recommendation,
    group: '内容过滤',
    title: '分区关键词过滤',
    keywords: '分区 关键词 过滤 屏蔽',
  ),
  SettingsSearchEntry(
    id: 'recommendation.minDuration',
    category: SettingsCategory.recommendation,
    group: '内容过滤',
    title: '最短视频时长',
    keywords: '时长 最短 过滤 秒',
  ),
  SettingsSearchEntry(
    id: 'recommendation.minPlayCount',
    category: SettingsCategory.recommendation,
    group: '内容过滤',
    title: '最低播放量',
    keywords: '播放量 最低 过滤',
  ),
  SettingsSearchEntry(
    id: 'recommendation.exemptFollowed',
    category: SettingsCategory.recommendation,
    group: '内容过滤',
    title: '已关注 UP 豁免推荐过滤',
    keywords: '关注 UP 豁免 过滤',
  ),
  SettingsSearchEntry(
    id: 'recommendation.filterRelated',
    category: SettingsCategory.recommendation,
    group: '内容过滤',
    title: '过滤器也应用于详情页相关视频',
    keywords: '过滤 详情页 相关视频',
  ),
  SettingsSearchEntry(
    id: 'recommendation.commentKeywords',
    category: SettingsCategory.recommendation,
    group: '评论与动态过滤',
    title: '评论关键词过滤',
    keywords: '评论 关键词 过滤 屏蔽',
  ),
  SettingsSearchEntry(
    id: 'recommendation.blockShoppingComments',
    category: SettingsCategory.recommendation,
    group: '评论与动态过滤',
    title: '屏蔽带货评论',
    keywords: '带货 评论 广告 屏蔽',
  ),
  SettingsSearchEntry(
    id: 'recommendation.dynamicKeywords',
    category: SettingsCategory.recommendation,
    group: '评论与动态过滤',
    title: '动态关键词过滤',
    keywords: '动态 关键词 过滤 屏蔽',
  ),
  SettingsSearchEntry(
    id: 'recommendation.blockShoppingDynamics',
    category: SettingsCategory.recommendation,
    group: '评论与动态过滤',
    title: '屏蔽带货动态',
    keywords: '带货 动态 广告 屏蔽',
  ),

  // 播放与进度
  SettingsSearchEntry(
    id: 'playback.fullScreenDirection',
    category: SettingsCategory.playback,
    group: '开始播放',
    title: '全屏方向',
    keywords: '全屏 方向 横屏 竖屏 旋转',
    fallbackId: 'playback.autoPlay',
  ),
  SettingsSearchEntry(
    id: 'playback.autoPlay',
    category: SettingsCategory.playback,
    group: '开始播放',
    title: '自动播放',
    keywords: '自动播放 播放 自动',
  ),
  SettingsSearchEntry(
    id: 'playback.featuredAutoPlay',
    category: SettingsCategory.playback,
    group: '开始播放',
    title: '精选／上下滑自动播放',
    keywords: '精选 上下滑 自动播放 Story',
  ),
  SettingsSearchEntry(
    id: 'playback.backgroundPlayback',
    category: SettingsCategory.playback,
    group: '开始播放',
    title: '后台播放',
    keywords: '后台 播放 画中画 小窗 音频',
  ),
  SettingsSearchEntry(
    id: 'playback.windowsMediaControls',
    category: SettingsCategory.playback,
    group: '开始播放',
    title: '系统媒体控制（SMTC）',
    keywords: 'SMTC 系统媒体控制 Windows 媒体键 通知',
    fallbackId: 'playback.autoPlay',
  ),
  SettingsSearchEntry(
    id: 'playback.miniPlayerMode',
    category: SettingsCategory.playback,
    group: '开始播放',
    title: '小窗播放方式',
    keywords: '小窗 画中画 迷你播放器 PiP mini player',
    fallbackId: 'playback.autoPlay',
  ),
  SettingsSearchEntry(
    id: 'playback.autoMiniPlayerOnBack',
    category: SettingsCategory.playback,
    group: '开始播放',
    title: '返回时自动小窗',
    keywords: '返回 自动小窗 小窗 画中画',
    fallbackId: 'playback.miniPlayerMode',
  ),
  SettingsSearchEntry(
    id: 'playback.allowAudioMixing',
    category: SettingsCategory.playback,
    group: '开始播放',
    title: '允许与其他应用同时播放',
    keywords: '同时播放 混音 音频 其他应用',
    fallbackId: 'playback.autoPlay',
  ),
  SettingsSearchEntry(
    id: 'playback.videoCardHoverPlayback',
    category: SettingsCategory.playback,
    group: '开始播放',
    title: '卡片悬停播放',
    keywords: '悬停 卡片 预览 播放',
  ),
  SettingsSearchEntry(
    id: 'playback.mode',
    category: SettingsCategory.playback,
    group: '连播与跳过',
    title: '播放模式',
    keywords: '播放模式 连播 顺序 循环 单曲',
  ),
  SettingsSearchEntry(
    id: 'playback.videoContinuation',
    category: SettingsCategory.playback,
    group: '连播与跳过',
    title: '连续播放顺序',
    keywords: '连播 连续播放 顺序 相关推荐 合集 分P',
  ),
  SettingsSearchEntry(
    id: 'playback.featuredAutoAdvance',
    category: SettingsCategory.playback,
    group: '连播与跳过',
    title: '精选／上下滑自动连播',
    keywords: '精选 上下滑 自动连播 Story',
  ),
  SettingsSearchEntry(
    id: 'playback.officialSkip',
    category: SettingsCategory.playback,
    group: '连播与跳过',
    title: '自动跳过官方片头／片尾',
    keywords: '官方 片头 片尾 跳过 自动跳过 番剧',
  ),
  SettingsSearchEntry(
    id: 'playback.resumePlayback',
    category: SettingsCategory.playback,
    group: '进度与续播',
    title: '记住播放进度',
    keywords: '播放进度 续播 记忆 进度',
  ),
  SettingsSearchEntry(
    id: 'playback.progressReporting',
    category: SettingsCategory.playback,
    group: '进度与续播',
    title: '进度上报接口',
    keywords: '进度 上报 接口 云端 历史',
  ),
  SettingsSearchEntry(
    id: 'playback.rateOptions',
    category: SettingsCategory.playback,
    group: '倍速',
    title: '倍速选项',
    keywords: '倍速 添加倍速 自定义倍速 rate',
  ),
  SettingsSearchEntry(
    id: 'playback.defaultRate',
    category: SettingsCategory.playback,
    group: '倍速',
    title: '默认播放倍速',
    keywords: '倍速 默认 播放速度 rate',
  ),
  SettingsSearchEntry(
    id: 'playback.rememberRate',
    category: SettingsCategory.playback,
    group: '倍速',
    title: '记忆播放倍速',
    keywords: '倍速 记忆 播放速度 rate',
  ),

  // 画质与声音
  SettingsSearchEntry(
    id: 'quality.videoQuality',
    category: SettingsCategory.quality,
    group: '清晰度',
    title: '视频默认清晰度',
    keywords: '视频 默认 清晰度 画质 1080P 4K 自动',
  ),
  SettingsSearchEntry(
    id: 'quality.videoWifi',
    category: SettingsCategory.quality,
    group: '清晰度',
    title: '视频默认清晰度 · Wi-Fi',
    keywords: '视频 默认 清晰度 Wi-Fi wifi 无线网络 画质',
    fallbackId: 'quality.videoQuality',
  ),
  SettingsSearchEntry(
    id: 'quality.videoMobile',
    category: SettingsCategory.quality,
    group: '清晰度',
    title: '视频默认清晰度 · 移动数据',
    keywords: '视频 默认 清晰度 移动数据 流量 画质',
    fallbackId: 'quality.videoQuality',
  ),
  SettingsSearchEntry(
    id: 'quality.liveQuality',
    category: SettingsCategory.quality,
    group: '清晰度',
    title: '直播默认清晰度',
    keywords: '直播 默认 清晰度 画质 原画',
  ),
  SettingsSearchEntry(
    id: 'quality.liveWifi',
    category: SettingsCategory.quality,
    group: '清晰度',
    title: '直播默认清晰度 · Wi-Fi',
    keywords: '直播 默认 清晰度 Wi-Fi wifi 无线网络 画质',
    fallbackId: 'quality.liveQuality',
  ),
  SettingsSearchEntry(
    id: 'quality.liveMobile',
    category: SettingsCategory.quality,
    group: '清晰度',
    title: '直播默认清晰度 · 移动数据',
    keywords: '直播 默认 清晰度 移动数据 流量 画质',
    fallbackId: 'quality.liveQuality',
  ),
  SettingsSearchEntry(
    id: 'quality.directedTraffic',
    category: SettingsCategory.quality,
    group: '清晰度',
    title: 'B站定向流量支持',
    keywords: 'B站 定向流量 流量 免流 支持',
    fallbackId: 'quality.videoQuality',
  ),
  SettingsSearchEntry(
    id: 'quality.directedTrafficInfo',
    category: SettingsCategory.quality,
    group: '清晰度',
    title: 'B站定向流量说明',
    keywords: 'B站 定向流量 说明 免流',
    fallbackId: 'quality.directedTraffic',
  ),
  SettingsSearchEntry(
    id: 'quality.liveStreamPreference',
    category: SettingsCategory.quality,
    group: '清晰度',
    title: '直播流偏好',
    keywords: '直播 流 偏好 协议 编码',
  ),
  SettingsSearchEntry(
    id: 'quality.videoCodec',
    category: SettingsCategory.quality,
    group: '视频编码与输出',
    title: '优先视频编码',
    keywords: '视频编码 编码 优先 AV1 HEVC AVC H.264 解码',
  ),
  SettingsSearchEntry(
    id: 'quality.videoDecoding',
    category: SettingsCategory.quality,
    group: '视频编码与输出',
    title: '视频解码方式',
    keywords: '视频解码 解码 硬解 软解 自动',
  ),
  SettingsSearchEntry(
    id: 'quality.androidVideoOutput',
    category: SettingsCategory.quality,
    group: '视频编码与输出',
    title: 'Android 视频输出',
    keywords: 'Android 视频输出 渲染 直出 分层 texture',
    fallbackId: 'quality.videoDecoding',
  ),
  SettingsSearchEntry(
    id: 'quality.videoOutput',
    category: SettingsCategory.quality,
    group: '视频编码与输出',
    title: '视频输出',
    keywords: '视频输出 渲染 直出 分层 texture',
    fallbackId: 'quality.videoDecoding',
  ),
  SettingsSearchEntry(
    id: 'quality.windowsHdrSwitch',
    category: SettingsCategory.quality,
    group: '视频编码与输出',
    title: '自动切换系统 HDR',
    keywords: 'HDR Windows 自动切换 系统 HDR',
    fallbackId: 'quality.videoCodec',
  ),
  SettingsSearchEntry(
    id: 'quality.superResolution',
    category: SettingsCategory.quality,
    group: '画面增强',
    title: '超分辨率',
    keywords: '超分 超分辨率 画质 增强 Anime4K',
  ),
  SettingsSearchEntry(
    id: 'quality.animeOnlySuperResolution',
    category: SettingsCategory.quality,
    group: '画面增强',
    title: '仅对番剧和国创自动开启',
    keywords: '超分 超分辨率 番剧 国创 自动开启',
  ),
  SettingsSearchEntry(
    id: 'quality.frameInterpolation',
    category: SettingsCategory.quality,
    group: '画面增强',
    title: '插帧（实验性）',
    keywords: '插帧 补帧 帧率 实验 画面增强',
  ),
  SettingsSearchEntry(
    id: 'quality.audioQuality',
    category: SettingsCategory.quality,
    group: '音质与音量',
    title: '优先音质',
    keywords: '音质 音频 优先 Hi-Res 无损 杜比',
  ),
  SettingsSearchEntry(
    id: 'quality.androidAudioDriver',
    category: SettingsCategory.quality,
    group: '音质与音量',
    title: '音频输出',
    keywords: 'Android 音频输出 驱动 AudioTrack OpenSL ES',
    fallbackId: 'quality.audioQuality',
  ),
  SettingsSearchEntry(
    id: 'quality.androidAudioPerformance',
    category: SettingsCategory.quality,
    group: '音质与音量',
    title: '音频性能模式',
    keywords: 'Android 音频 性能模式 低延迟 省电',
    fallbackId: 'quality.audioQuality',
  ),
  SettingsSearchEntry(
    id: 'quality.rememberVolume',
    category: SettingsCategory.quality,
    group: '音质与音量',
    title: '全局音量记忆',
    keywords: '音量 记忆 全局',
  ),
  SettingsSearchEntry(
    id: 'quality.defaultVolume',
    category: SettingsCategory.quality,
    group: '音质与音量',
    title: '默认音量',
    keywords: '音量 默认 声音',
  ),

  // 播放界面与手势
  SettingsSearchEntry(
    id: 'controls.playerControlsMode',
    category: SettingsCategory.controls,
    group: '画面控件',
    title: '播放器控件交互',
    keywords: '控件 交互 点击 动态 自动隐藏 淡出 播放器',
  ),
  SettingsSearchEntry(
    id: 'controls.doubleTapAction',
    category: SettingsCategory.controls,
    group: '画面控件',
    title: '双击画面',
    keywords: '双击 播放 暂停 全屏 切换 手势',
    fallbackId: 'controls.playerControlsMode',
  ),
  SettingsSearchEntry(
    id: 'controls.collapsedProgress',
    category: SettingsCategory.controls,
    group: '画面控件',
    title: '隐藏控件时显示底部进度条',
    keywords: '隐藏控件 底部 进度条 进度',
  ),
  SettingsSearchEntry(
    id: 'controls.highEnergyProgress',
    category: SettingsCategory.controls,
    group: '画面控件',
    title: '高能进度条',
    keywords: '高能 进度条 热力图 曲线',
  ),
  SettingsSearchEntry(
    id: 'controls.featuredOverlayOpacity',
    category: SettingsCategory.controls,
    group: '画面控件',
    title: '精选／上下滑背景不透明度',
    keywords: '精选 上下滑 背景 不透明度 Story',
  ),
  SettingsSearchEntry(
    id: 'controls.shrinkVideo',
    category: SettingsCategory.controls,
    group: '触摸手势',
    title: '双指缩小视频',
    keywords: '双指 缩小 缩放 手势',
  ),
  SettingsSearchEntry(
    id: 'controls.fullscreenGesture',
    category: SettingsCategory.controls,
    group: '触摸手势',
    title: '中部滑动切换全屏',
    keywords: '中部 滑动 全屏 手势',
  ),
  SettingsSearchEntry(
    id: 'controls.fullscreenGestureReverse',
    category: SettingsCategory.controls,
    group: '触摸手势',
    title: '全屏手势反向',
    keywords: '全屏 手势 反向',
  ),
  SettingsSearchEntry(
    id: 'controls.fullscreenSwipeControls',
    category: SettingsCategory.controls,
    group: '触摸手势',
    title: '滑动调节亮度和音量',
    keywords: '滑动 亮度 音量 手势',
  ),
  SettingsSearchEntry(
    id: 'controls.swipeVolumeTarget',
    category: SettingsCategory.controls,
    group: '触摸手势',
    title: '右侧滑动调节',
    keywords: '右侧 滑动 音量 亮度 手势',
    fallbackId: 'controls.fullscreenSwipeControls',
  ),
  SettingsSearchEntry(
    id: 'controls.quickFavorite',
    category: SettingsCategory.controls,
    group: '视频互动',
    title: '快速收藏',
    keywords: '快速 收藏 互动',
  ),
  SettingsSearchEntry(
    id: 'controls.defaultShowComments',
    category: SettingsCategory.controls,
    group: '播放页信息',
    title: '进入播放页默认显示评论区',
    keywords: '评论区 播放页 默认 显示',
  ),
  SettingsSearchEntry(
    id: 'controls.autoCollapsePlaybackSidebar',
    category: SettingsCategory.controls,
    group: '播放页信息',
    title: '自动收起播放页侧边栏',
    keywords: '播放页 侧边栏 自动收起 侧栏',
  ),
  SettingsSearchEntry(
    id: 'controls.playbackSplitBreakpoint',
    category: SettingsCategory.controls,
    group: '左右布局',
    title: '播放页左右布局阈值',
    keywords: '播放页 左右布局 阈值 断点 响应式',
  ),
  SettingsSearchEntry(
    id: 'controls.playbackSidebarWidth',
    category: SettingsCategory.controls,
    group: '左右布局',
    title: '播放页右侧栏宽度',
    keywords: '播放页 右侧栏 侧边栏 宽度',
  ),
  SettingsSearchEntry(
    id: 'controls.videoSplitStyle',
    category: SettingsCategory.controls,
    group: '左右布局',
    title: '视频页左右布局样式',
    keywords: '视频页 左右布局 样式',
  ),
  SettingsSearchEntry(
    id: 'controls.pgcSplitStyle',
    category: SettingsCategory.controls,
    group: '左右布局',
    title: '番剧页左右布局样式',
    keywords: '番剧页 左右布局 样式',
  ),
  SettingsSearchEntry(
    id: 'controls.courseSplitStyle',
    category: SettingsCategory.controls,
    group: '左右布局',
    title: '课程页左右布局样式',
    keywords: '课程页 左右布局 样式',
  ),
  SettingsSearchEntry(
    id: 'controls.liveSplitStyle',
    category: SettingsCategory.controls,
    group: '左右布局',
    title: '直播页左右布局样式',
    keywords: '直播页 左右布局 样式',
  ),

  // 弹幕
  SettingsSearchEntry(
    id: 'danmaku.enabled',
    category: SettingsCategory.danmaku,
    group: '弹幕显示',
    title: '显示弹幕',
    keywords: '弹幕 显示 开关',
  ),
  SettingsSearchEntry(
    id: 'danmaku.area',
    category: SettingsCategory.danmaku,
    group: '弹幕显示',
    title: '显示区域',
    keywords: '弹幕 显示区域 区域',
  ),
  SettingsSearchEntry(
    id: 'danmaku.opacity',
    category: SettingsCategory.danmaku,
    group: '弹幕显示',
    title: '不透明度',
    keywords: '弹幕 不透明度 透明',
  ),
  SettingsSearchEntry(
    id: 'danmaku.speed',
    category: SettingsCategory.danmaku,
    group: '弹幕显示',
    title: '滚动速度',
    keywords: '弹幕 滚动 速度',
  ),
  SettingsSearchEntry(
    id: 'danmaku.offset',
    category: SettingsCategory.danmaku,
    group: '弹幕显示',
    title: '弹幕偏移（秒）',
    keywords: '弹幕 偏移 时间 秒 同步',
  ),
  SettingsSearchEntry(
    id: 'danmaku.font',
    category: SettingsCategory.danmaku,
    group: '字体与样式',
    title: '弹幕字体',
    keywords: '弹幕 字体 font',
  ),
  SettingsSearchEntry(
    id: 'danmaku.systemFont',
    category: SettingsCategory.danmaku,
    group: '字体与样式',
    title: '弹幕系统字体',
    keywords: '弹幕 系统字体 选择系统字体 字体 font',
    fallbackId: 'danmaku.font',
  ),
  SettingsSearchEntry(
    id: 'danmaku.fontScale',
    category: SettingsCategory.danmaku,
    group: '字体与样式',
    title: '字号缩放',
    keywords: '弹幕 字号 缩放 大小',
  ),
  SettingsSearchEntry(
    id: 'danmaku.bold',
    category: SettingsCategory.danmaku,
    group: '字体与样式',
    title: '字体加粗',
    keywords: '弹幕 字体 加粗 粗体',
  ),
  SettingsSearchEntry(
    id: 'danmaku.style',
    category: SettingsCategory.danmaku,
    group: '字体与样式',
    title: '弹幕样式',
    keywords: '弹幕 样式 描边 阴影',
  ),
  SettingsSearchEntry(
    id: 'danmaku.lineSpacing',
    category: SettingsCategory.danmaku,
    group: '字体与样式',
    title: '弹幕行距',
    keywords: '弹幕 行距 间距',
  ),
  SettingsSearchEntry(
    id: 'danmaku.topMargin',
    category: SettingsCategory.danmaku,
    group: '字体与样式',
    title: '顶部距离',
    keywords: '弹幕 顶部 距离 边距',
  ),
  SettingsSearchEntry(
    id: 'danmaku.maxOnScreen',
    category: SettingsCategory.danmaku,
    group: '数量与类型',
    title: '同屏数量（0 为自动）',
    keywords: '弹幕 同屏 数量 上限',
  ),
  SettingsSearchEntry(
    id: 'danmaku.maxPerSecond',
    category: SettingsCategory.danmaku,
    group: '数量与类型',
    title: '每秒最大数量（0 为不限）',
    keywords: '弹幕 每秒 数量 密度 限制',
  ),
  SettingsSearchEntry(
    id: 'danmaku.hideScroll',
    category: SettingsCategory.danmaku,
    group: '数量与类型',
    title: '隐藏滚动弹幕',
    keywords: '弹幕 隐藏 滚动弹幕',
  ),
  SettingsSearchEntry(
    id: 'danmaku.topEnabled',
    category: SettingsCategory.danmaku,
    group: '数量与类型',
    title: '顶部弹幕',
    keywords: '弹幕 顶部 弹幕类型',
  ),
  SettingsSearchEntry(
    id: 'danmaku.bottomEnabled',
    category: SettingsCategory.danmaku,
    group: '数量与类型',
    title: '底部弹幕',
    keywords: '弹幕 底部 弹幕类型',
  ),
  SettingsSearchEntry(
    id: 'danmaku.showVip',
    category: SettingsCategory.danmaku,
    group: '数量与类型',
    title: '显示会员彩色弹幕',
    keywords: '弹幕 会员 彩色 高亮',
  ),
  SettingsSearchEntry(
    id: 'danmaku.mergeDuplicates',
    category: SettingsCategory.danmaku,
    group: '过滤与屏蔽',
    title: '合并重复弹幕',
    keywords: '弹幕 合并 重复 过滤',
  ),
  SettingsSearchEntry(
    id: 'danmaku.minWeight',
    category: SettingsCategory.danmaku,
    group: '过滤与屏蔽',
    title: '屏蔽等级（0 为不屏蔽，仅点播）',
    keywords: '弹幕 屏蔽等级 权重 过滤',
  ),
  SettingsSearchEntry(
    id: 'danmaku.blockColored',
    category: SettingsCategory.danmaku,
    group: '过滤与屏蔽',
    title: '屏蔽彩色弹幕',
    keywords: '弹幕 屏蔽 彩色',
  ),
  SettingsSearchEntry(
    id: 'danmaku.blockedWords',
    category: SettingsCategory.danmaku,
    group: '过滤与屏蔽',
    title: '弹幕关键词屏蔽',
    keywords: '弹幕 关键词 屏蔽 过滤 添加关键词',
  ),
  SettingsSearchEntry(
    id: 'danmaku.keepLiveSuperChats',
    category: SettingsCategory.danmaku,
    group: '直播间',
    title: '长期保留 SC（醒目留言）',
    keywords: '直播 长期保留 SC 醒目留言 SuperChat 弹幕',
  ),

  // 字幕
  SettingsSearchEntry(
    id: 'subtitles.enabled',
    category: SettingsCategory.subtitles,
    group: '字幕显示',
    title: '默认显示字幕',
    keywords: '字幕 默认 显示 自动',
  ),
  SettingsSearchEntry(
    id: 'subtitles.fontScale',
    category: SettingsCategory.subtitles,
    group: '字幕显示',
    title: '字幕字号',
    keywords: '字幕 字号 大小 字体',
  ),
  SettingsSearchEntry(
    id: 'subtitles.backgroundOpacity',
    category: SettingsCategory.subtitles,
    group: '字幕显示',
    title: '字幕背景不透明度',
    keywords: '字幕 背景 不透明度 透明',
  ),
  SettingsSearchEntry(
    id: 'subtitles.bottomPadding',
    category: SettingsCategory.subtitles,
    group: '字幕显示',
    title: '字幕底部距离',
    keywords: '字幕 底部 距离 边距',
  ),

  // 空降助手
  SettingsSearchEntry(
    id: 'sponsor.mode',
    category: SettingsCategory.sponsorBlock,
    group: '跳过方式',
    title: '工作模式',
    keywords: '空降助手 SponsorBlock 跳过 模式 手动 自动 关闭',
  ),
  SettingsSearchEntry(
    id: 'sponsor.serverUrl',
    category: SettingsCategory.sponsorBlock,
    group: '跳过方式',
    title: '服务器 URL',
    keywords: '空降助手 SponsorBlock 服务器 URL server',
  ),
  SettingsSearchEntry(
    id: 'sponsor.bottomPadding',
    category: SettingsCategory.sponsorBlock,
    group: '跳过方式',
    title: '跳过按钮底部距离',
    keywords: '空降助手 跳过按钮 底部 距离 边距',
  ),
  SettingsSearchEntry(
    id: 'sponsor.categories',
    category: SettingsCategory.sponsorBlock,
    group: '片段类别（可多选）',
    title: '片段类别',
    keywords: '空降助手 片段 类别 分类 赞助广告 片头 片尾 自我推广 互动提醒 预告',
  ),
  SettingsSearchEntry(
    id: 'sponsor.officialSkip',
    category: SettingsCategory.sponsorBlock,
    group: '官方区间',
    title: '自动跳过官方片头／片尾',
    keywords: '空降助手 官方 片头 片尾 跳过 番剧 区间',
  ),

  // 快捷键与滚轮
  SettingsSearchEntry(
    id: 'shortcuts.enabled',
    category: SettingsCategory.shortcuts,
    group: '快捷键',
    title: '启用快捷键',
    keywords: '快捷键 键盘 启用 开关 shortcut',
  ),
  SettingsSearchEntry(
    id: 'shortcuts.diagnostics',
    category: SettingsCategory.shortcuts,
    group: '快捷键',
    title: '快捷键诊断（本次运行）',
    keywords: '快捷键 诊断 调试 本次运行',
  ),
  SettingsSearchEntry(
    id: 'shortcuts.pageActions',
    category: SettingsCategory.shortcuts,
    group: '快捷键',
    title: '标签页与页面',
    keywords: '快捷键 标签页 页面 绑定 键位',
  ),
  SettingsSearchEntry(
    id: 'shortcuts.playerActions',
    category: SettingsCategory.shortcuts,
    group: '快捷键',
    title: '播放控制',
    keywords: '快捷键 播放 控制 绑定 键位',
  ),
  SettingsSearchEntry(
    id: 'shortcuts.seekSeconds',
    category: SettingsCategory.shortcuts,
    group: '快进与长按',
    title: '前进 / 后退步长（秒）',
    keywords: '快进 快退 步长 秒 快捷键',
  ),
  SettingsSearchEntry(
    id: 'shortcuts.holdDelayMs',
    category: SettingsCategory.shortcuts,
    group: '快进与长按',
    title: '长按触发延迟（毫秒）',
    keywords: '长按 触发 延迟 毫秒 快捷键',
  ),
  SettingsSearchEntry(
    id: 'shortcuts.holdRate',
    category: SettingsCategory.shortcuts,
    group: '快进与长按',
    title: '长按临时倍速',
    keywords: '长按 临时 倍速 快捷键',
  ),
  SettingsSearchEntry(
    id: 'shortcuts.wheelScrollAnimation',
    category: SettingsCategory.shortcuts,
    group: '鼠标滚轮',
    title: '滚动动画',
    keywords: '滚轮 鼠标 滚动 动画 弹簧 Chromium 多平台平滑',
  ),
  SettingsSearchEntry(
    id: 'shortcuts.chromiumCurve',
    category: SettingsCategory.shortcuts,
    group: '鼠标滚轮',
    title: 'Chromium 动画类型',
    keywords: 'Chromium 动画 类型 EaseInOut Impulse 滚轮',
    fallbackId: 'shortcuts.wheelScrollAnimation',
  ),
  SettingsSearchEntry(
    id: 'shortcuts.wheelDistance',
    category: SettingsCategory.shortcuts,
    group: '鼠标滚轮',
    title: '滚动距离倍率',
    keywords: '滚轮 滚动 距离 倍率',
  ),
  SettingsSearchEntry(
    id: 'shortcuts.wheelDuration',
    category: SettingsCategory.shortcuts,
    group: '鼠标滚轮',
    title: '动画时长倍率',
    keywords: '滚轮 动画 时长 倍率',
    fallbackId: 'shortcuts.wheelScrollAnimation',
  ),
  SettingsSearchEntry(
    id: 'shortcuts.wheelDamping',
    category: SettingsCategory.shortcuts,
    group: '鼠标滚轮',
    title: '滚轮阻尼比',
    keywords: '滚轮 阻尼比 弹簧 阻尼',
    fallbackId: 'shortcuts.wheelScrollAnimation',
  ),

  // 网络与缓存
  SettingsSearchEntry(
    id: 'cache.cdn',
    category: SettingsCategory.cache,
    group: '播放线路',
    title: '视频 CDN',
    keywords: 'CDN 线路 测速 节点 播放线路 视频',
  ),
  SettingsSearchEntry(
    id: 'cache.playbackCache',
    category: SettingsCategory.cache,
    group: '播放缓存',
    title: '播放缓存大小',
    keywords: '播放缓存 大小 内存 点播 直播 缓存',
  ),
  SettingsSearchEntry(
    id: 'cache.images',
    category: SettingsCategory.cache,
    group: '图片缓存',
    title: '缓存图片',
    keywords: '图片 缓存 封面 头像 图片缓存',
  ),

  // 关于与更新
  SettingsSearchEntry(
    id: 'about.prerelease',
    category: SettingsCategory.about,
    group: '版本与更新',
    title: '检查预发布更新',
    keywords: '更新 预发布 pre-release 测试版 版本',
  ),
  SettingsSearchEntry(
    id: 'about.version',
    category: SettingsCategory.about,
    group: '版本与更新',
    title: '版本信息',
    keywords: '版本 关于 BiliSail 哔帆 version 信息',
  ),
  SettingsSearchEntry(
    id: 'about.star',
    category: SettingsCategory.about,
    group: '版本与更新',
    title: '在 GitHub 上点亮 Star',
    keywords: 'GitHub star 仓库 项目主页 源码 点亮',
  ),
  SettingsSearchEntry(
    id: 'about.checkUpdate',
    category: SettingsCategory.about,
    group: '版本与更新',
    title: '检查更新',
    keywords: '更新 版本 升级 检查',
  ),
  SettingsSearchEntry(
    id: 'about.updateMirror',
    category: SettingsCategory.about,
    group: '版本与更新',
    title: '更新下载源',
    keywords: '更新 下载源 镜像 mirror',
    fallbackId: 'about.checkUpdate',
  ),
  // 二改开始：设置配置的备份与导入导出
  SettingsSearchEntry(
    id: 'about.backup',
    category: SettingsCategory.about,
    group: '备份与迁移',
    title: '备份当前设置',
    keywords: '备份 恢复 删除 快照 迁移 配置 设置',
  ),
  SettingsSearchEntry(
    id: 'about.exportSettings',
    category: SettingsCategory.about,
    group: '备份与迁移',
    title: '导出配置',
    keywords: '导出 配置 设置 JSON 文件 下载 保存 迁移',
  ),
  SettingsSearchEntry(
    id: 'about.importSettings',
    category: SettingsCategory.about,
    group: '备份与迁移',
    title: '导入配置',
    keywords: '导入 配置 设置 JSON 文件 恢复 覆盖 迁移',
  ),
  // 二改结束
];

final List<SettingsSearchEntry> settingsSearchEntries = List.unmodifiable([
  ..._baseEntries,
  for (final action in ShortcutAction.values)
    SettingsSearchEntry(
      id: 'shortcuts.action.${action.name}',
      category: SettingsCategory.shortcuts,
      group: '快捷键',
      title: action.label,
      keywords: '快捷键 键位 绑定 shortcut ${action.name}',
      fallbackId: _pageActions.contains(action)
          ? 'shortcuts.pageActions'
          : 'shortcuts.playerActions',
    ),
]);

final Map<String, SettingsSearchEntry> _entriesById = {
  for (final entry in settingsSearchEntries) entry.id: entry,
};

SettingsSearchEntry? settingsSearchEntryById(String id) => _entriesById[id];

List<SettingsSearchEntry> searchSettings(String query) {
  final tokens = query
      .trim()
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((token) => token.isNotEmpty)
      .toList();
  if (tokens.isEmpty) return const [];
  final joined = tokens.join(' ');
  final scored = <({SettingsSearchEntry entry, int score, int order})>[];
  for (var i = 0; i < settingsSearchEntries.length; i++) {
    final entry = settingsSearchEntries[i];
    final title = entry.title.toLowerCase();
    final group = entry.group.toLowerCase();
    final category = entry.category.label.toLowerCase();
    final directory = entry.category.directoryLabel.toLowerCase();
    final keywords = entry.keywords.toLowerCase();
    final haystacks = [title, group, category, directory, keywords];
    if (!tokens.every((token) => haystacks.any((h) => h.contains(token)))) {
      continue;
    }
    final int score;
    if (title == joined) {
      score = 0;
    } else if (title.startsWith(joined)) {
      score = 1;
    } else if (title.contains(joined)) {
      score = 2;
    } else if (group.contains(joined) ||
        category.contains(joined) ||
        directory.contains(joined)) {
      score = 3;
    } else {
      score = 4;
    }
    scored.add((entry: entry, score: score, order: i));
  }
  scored.sort((a, b) {
    final byScore = a.score.compareTo(b.score);
    return byScore != 0 ? byScore : a.order.compareTo(b.order);
  });
  return [for (final item in scored) item.entry];
}
// 二改结束
