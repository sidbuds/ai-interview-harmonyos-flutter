class UriUtils {
  /// 安全解码 URI 编码的字符串，处理非法百分号编码
  static String safeDecode(String encoded) {
    if (encoded.isEmpty) return encoded;
    try {
      return Uri.decodeComponent(encoded);
    } catch (_) {
      // 处理非法编码：将孤立的 % 替换为 %25 后重试
      try {
        final fixed = encoded.replaceAll(RegExp(r'%(?![0-9a-fA-F]{2})'), '%25');
        return Uri.decodeComponent(fixed);
      } catch (_) {
        return encoded;
      }
    }
  }
}
