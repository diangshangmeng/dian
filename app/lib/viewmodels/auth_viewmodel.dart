import 'package:get/get.dart';
import '../services/api_provider.dart';
import '../utils/storage.dart';

class AuthViewModel extends GetxController {
  var phone = ''.obs;
  var code = ''.obs;
  var password = ''.obs;
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  Future<void> sendCode() async {
    errorMessage.value = '';
    
    if (phone.value.isEmpty) {
      errorMessage.value = '请输入手机号';
      return;
    }
    
    if (phone.value.length != 11) {
      errorMessage.value = '请输入正确的手机号';
      return;
    }

    isLoading.value = true;
    try {
      await ApiProvider.sendCode(phone.value);
    } catch (e) {
      errorMessage.value = '发送验证码失败: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> login() async {
    errorMessage.value = '';
    
    if (phone.value.isEmpty) {
      errorMessage.value = '请输入手机号';
      return false;
    }
    
    if (password.value.isEmpty) {
      errorMessage.value = '请输入密码';
      return false;
    }

    isLoading.value = true;
    try {
      var response = await ApiProvider.login(phone.value, password.value);
      var data = response.data['data'];
      
      String token = data['token']?.toString() ?? '';
      var userInfo = data['userInfo'] as Map<String, dynamic>? ?? {};
      
      StorageUtil.setToken(token);
      StorageUtil.setUserInfo(userInfo);
      
      int authStatus = userInfo['authStatus'] ?? 0;
      StorageUtil.setAuthStatus(authStatus);
      
      return true;
    } catch (e) {
      errorMessage.value = '登录失败: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> register() async {
    errorMessage.value = '';
    
    if (phone.value.isEmpty) {
      errorMessage.value = '请输入手机号';
      return false;
    }
    
    if (phone.value.length != 11) {
      errorMessage.value = '请输入正确的手机号';
      return false;
    }
    
    if (code.value.isEmpty) {
      errorMessage.value = '请输入验证码';
      return false;
    }
    
    if (password.value.isEmpty) {
      errorMessage.value = '请输入密码';
      return false;
    }
    
    if (password.value.length < 6) {
      errorMessage.value = '密码长度不能少于6位';
      return false;
    }

    isLoading.value = true;
    try {
      var response = await ApiProvider.register(phone.value, password.value);
      var data = response.data['data'];
      
      String token = data['token']?.toString() ?? '';
      var userInfo = data['userInfo'] as Map<String, dynamic>? ?? {};
      
      StorageUtil.setToken(token);
      StorageUtil.setUserInfo(userInfo);
      
      int authStatus = userInfo['authStatus'] ?? 0;
      StorageUtil.setAuthStatus(authStatus);
      
      return true;
    } catch (e) {
      errorMessage.value = '注册失败: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  void clearError() {
    errorMessage.value = '';
  }
}