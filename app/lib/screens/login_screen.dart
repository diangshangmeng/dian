import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:bot_toast/bot_toast.dart';

import '../services/api_provider.dart';
import '../utils/storage.dart';
import '../utils/theme.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _showPassword = false;

  void _login() async {
    String phone = _phoneController.text.trim();
    String password = _passwordController.text.trim();

    if (phone.length != 11) {
      BotToast.showText(text: '请输入正确的手机号');
      return;
    }

    if (password.length < 6) {
      BotToast.showText(text: '密码长度不能少于6位');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      var response = await ApiProvider.login(phone, password);
      var responseData = response.data as Map<String, dynamic>;
      
      debugPrint('登录响应数据: $responseData');
      
      int code = responseData['code'] ?? 0;
      if (code != 0) {
        String message = responseData['message'] ?? '登录失败';
        BotToast.showText(text: message);
        return;
      }
      
      var data = responseData['data'] as Map<String, dynamic>? ?? {};
      String token = data['token']?.toString() ?? '';
      var userInfoMap = data['userInfo'] as Map<String, dynamic>? ?? {};
      
      if (token.isEmpty) {
        BotToast.showText(text: '登录失败：未获取到令牌');
        return;
      }
      
      StorageUtil.setToken(token);
      StorageUtil.setUserInfo(userInfoMap);

      int authStatus = userInfoMap['authStatus'] ?? 0;
      StorageUtil.setAuthStatus(authStatus);

      debugPrint('authStatus: $authStatus');

      BotToast.showText(text: '登录成功');

      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      if (authStatus == 2) {
        context.go('/home');
      } else if (authStatus == 1) {
        context.go('/auth/pending');
      } else {
        context.go('/auth');
      }
    } catch (e) {
      debugPrint('登录错误: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              children: [
                SizedBox(height: 80.h),
                
                // Logo区域
                Container(
                  width: 100.w,
                  height: 100.h,
                  decoration: BoxDecoration(
                    color: AppTheme.accentGold,
                    borderRadius: BorderRadius.circular(20.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.card_giftcard,
                      size: 50,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
                const Text(
                  '滇商盟',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const Text(
                  'B2B代金券交易平台',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
                
                SizedBox(height: 50.h),
                
                // 登录表单
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.bgSecondary,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  padding: EdgeInsets.all(24.w),
                  child: Column(
                    children: [
                      const Text(
                        '商家登录',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      SizedBox(height: 30.h),
                      
                      // 手机号输入
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: AppTheme.borderColor),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
                              decoration: BoxDecoration(
                                color: AppTheme.bgTertiary,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(11.r),
                                  bottomLeft: Radius.circular(11.r),
                                ),
                              ),
                              child: Text(
                                '+86',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  color: AppTheme.textPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Expanded(
                              child: TextField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                maxLength: 11,
                                decoration: InputDecoration(
                                  hintText: '请输入手机号',
                                  hintStyle: const TextStyle(color: AppTheme.textTertiary),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.only(
                                      topRight: Radius.circular(11.r),
                                      bottomRight: Radius.circular(11.r),
                                    ),
                                    borderSide: BorderSide.none,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.only(
                                      topRight: Radius.circular(11.r),
                                      bottomRight: Radius.circular(11.r),
                                    ),
                                    borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 2),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                    vertical: 16.h,
                                  ),
                                  counterText: '',
                                  filled: true,
                                  fillColor: AppTheme.bgTertiary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),
                      
                      // 密码输入
                      TextField(
                        controller: _passwordController,
                        keyboardType: TextInputType.text,
                        obscureText: !_showPassword,
                        decoration: InputDecoration(
                          hintText: '请输入密码',
                          hintStyle: const TextStyle(color: AppTheme.textTertiary),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: const BorderSide(color: AppTheme.borderColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 2),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 16.h,
                          ),
                          filled: true,
                          fillColor: AppTheme.bgTertiary,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _showPassword ? Icons.visibility : Icons.visibility_off,
                              color: AppTheme.textTertiary,
                            ),
                            onPressed: () {
                              setState(() {
                                _showPassword = !_showPassword;
                              });
                            },
                          ),
                        ),
                      ),
                      SizedBox(height: 30.h),
                      
                      // 登录按钮
                      SizedBox(
                        width: double.infinity,
                        height: 52.h,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryBlue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            elevation: 0,
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text(
                                  '登录',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // 忘记密码
                SizedBox(height: 20.h),
                TextButton(
                  onPressed: () {
                    context.push('/forgot-password');
                  },
                  child: const Text(
                    '忘记密码',
                    style: TextStyle(fontSize: 14, color: AppTheme.primaryBlue),
                  ),
                ),
                
                // 注册跳转
                SizedBox(height: 10.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      '还没有账号？',
                      style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                    ),
                    TextButton(
                      onPressed: () {
                        context.push('/register');
                      },
                      child: const Text(
                        '立即注册',
                        style: TextStyle(fontSize: 14, color: AppTheme.primaryBlue),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}