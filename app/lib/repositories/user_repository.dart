import '../services/api_provider.dart';
import '../utils/cache_manager.dart';
import '../utils/storage.dart';

class UserRepository {
  Future<Map<String, dynamic>> login(String phone, String password) async {
    var response = await ApiProvider.login(phone, password);
    var data = response.data['data'];
    
    String token = data['token']?.toString() ?? '';
    var userInfo = data['userInfo'] as Map<String, dynamic>? ?? {};
    
    StorageUtil.setToken(token);
    StorageUtil.setUserInfo(userInfo);
    
    int authStatus = userInfo['authStatus'] ?? 0;
    StorageUtil.setAuthStatus(authStatus);
    
    return data;
  }

  Future<Map<String, dynamic>> register(String phone, String password) async {
    var response = await ApiProvider.register(phone, password);
    return response.data['data'];
  }

  Future<void> sendCode(String phone) async {
    await ApiProvider.sendCode(phone);
  }

  Future<Map<String, dynamic>> getAuthStatus() async {
    var response = await ApiProvider.getAuthStatus();
    var data = response.data['data'];
    
    int authStatus = data['authStatus'] ?? 0;
    StorageUtil.setAuthStatus(authStatus);
    
    return data;
  }

  Future<void> submitAuth(Map<String, dynamic> data) async {
    await ApiProvider.submitAuth(data);
    await CacheManager.remove('auth_status');
  }

  Future<void> logout() async {
    StorageUtil.clearAll();
    await CacheManager.clear();
  }

  Map<String, dynamic>? getUserInfo() {
    return StorageUtil.getUserInfo();
  }

  int getAuthStatusFromStorage() {
    return StorageUtil.getAuthStatus();
  }

  bool isLoggedIn() {
    return StorageUtil.isLoggedIn();
  }
}