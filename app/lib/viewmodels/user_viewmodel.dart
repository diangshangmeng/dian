import 'package:get/get.dart';
import '../repositories/user_repository.dart';

class UserViewModel extends GetxController {
  final UserRepository _userRepository = UserRepository();
  
  var userInfo = <String, dynamic>{}.obs;
  var authStatus = 0.obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserInfo();
  }

  void loadUserInfo() {
    var info = _userRepository.getUserInfo();
    if (info != null) {
      userInfo.value = info;
    }
    authStatus.value = _userRepository.getAuthStatusFromStorage();
  }

  Future<void> refreshAuthStatus() async {
    try {
      var response = await _userRepository.getAuthStatus();
      authStatus.value = response['authStatus'] ?? 0;
    } catch (e) {
      print('获取认证状态失败: $e');
    }
  }

  Future<void> logout() async {
    await _userRepository.logout();
    userInfo.value = {};
    authStatus.value = 0;
  }

  String getAuthStatusText() {
    switch (authStatus.value) {
      case 0:
        return '未认证';
      case 1:
        return '审核中';
      case 2:
        return '已认证';
      case 3:
        return '已驳回';
      default:
        return '未知';
    }
  }

  String maskPhone(String phone) {
    if (phone.length >= 11) {
      return '${phone.substring(0, 3)}****${phone.substring(7)}';
    }
    return phone;
  }
}