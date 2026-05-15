import 'package:hive/hive.dart';

class StorageUtil {
  static late Box _box;

  static Future<void> init() async {
    _box = await Hive.openBox('mercouponx');
  }

  static String? getToken() {
    return _box.get('token');
  }

  static void setToken(String token) {
    _box.put('token', token);
  }

  static void removeToken() {
    _box.delete('token');
  }

  static Map<String, dynamic>? getUserInfo() {
    final result = _box.get('userInfo');
    if (result == null) return null;
    if (result is Map<String, dynamic>) return result;
    return Map<String, dynamic>.from(result);
  }

  static void setUserInfo(Map<String, dynamic> userInfo) {
    _box.put('userInfo', userInfo);
  }

  static void removeUserInfo() {
    _box.delete('userInfo');
  }

  static int getAuthStatus() {
    return _box.get('authStatus', defaultValue: 0);
  }

  static void setAuthStatus(int status) {
    _box.put('authStatus', status);
  }

  static void clearAll() {
    _box.clear();
  }

  static bool isLoggedIn() {
    return getToken() != null && getToken()!.isNotEmpty;
  }
}