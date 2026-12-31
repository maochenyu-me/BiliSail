// 二改开始：扫码登录-跳转登录
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// 拉起官方哔哩哔哩 App 内置浏览器打开扫码登录页，失败由调用方提示。
final officialAppLoginLauncherProvider = Provider<Future<bool> Function(Uri)>(
  (ref) => (uri) async {
    if (uri.scheme != 'bilibili' || uri.host != 'browser') return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  },
);
// 二改结束
