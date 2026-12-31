// 二改开始：扫码登录-跳转登录
/// 构建拉起官方哔哩哔哩 App 内置浏览器打开扫码登录页的 URI。
///
/// 只接受 http/https 且 host 非空的 URL；内层 URL 整段按
/// `A-Za-z0-9-_.!~*'()` 之外的字符全部百分号编码一次，与 bdFun 保持一致。
String? officialAppLoginUri(String url) {
  final parsed = Uri.tryParse(url);
  if (parsed == null ||
      (parsed.scheme != 'http' && parsed.scheme != 'https') ||
      parsed.host.isEmpty) {
    return null;
  }
  return 'bilibili://browser?url=${Uri.encodeComponent(url)}';
}
// 二改结束
