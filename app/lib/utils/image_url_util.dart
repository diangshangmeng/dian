import '../config/env.dart';

class ImageUrlUtil {
  /// 获取完整的图片URL
  /// 如果URL已经是完整路径（以http://或https://开头），直接返回
  /// 否则使用配置的 imageBaseUrl 进行拼接
  static String getFullImageUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    
    // 如果已经是完整URL，直接返回
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }
    
    // 使用 imageBaseUrl 拼接
    return '${Env.imageBaseUrl}$url';
  }

  /// 判断URL是否为完整路径
  static bool isFullUrl(String? url) {
    if (url == null || url.isEmpty) return false;
    return url.startsWith('http://') || url.startsWith('https://');
  }

  /// 获取相对路径
  static String getRelativeUrl(String? fullUrl) {
    if (fullUrl == null || fullUrl.isEmpty) return '';
    
    // 如果不是完整URL，直接返回
    if (!isFullUrl(fullUrl)) return fullUrl;
    
    // 移除基础URL部分
    final baseUrl = Env.imageBaseUrl;
    if (fullUrl.startsWith(baseUrl)) {
      return fullUrl.substring(baseUrl.length);
    }
    
    return fullUrl;
  }
}
