import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:get/get.dart';

import '../viewmodels/auth_viewmodel.dart';
import '../utils/storage.dart';
import '../utils/theme.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthViewModel viewModel = Get.find<AuthViewModel>();
    bool showPassword = false;

    void handleLogin() async {
      bool success = await viewModel.login();

      if (success) {
        BotToast.showText(text: '登录成功');
        await Future.delayed(const Duration(milliseconds: 500));

        int authStatus = StorageUtil.getAuthStatus();

        if (authStatus == 2) {
          context.go('/home');
        } else if (authStatus == 1) {
          context.go('/auth/pending');
        } else {
          context.go('/auth');
        }
      } else if (viewModel.errorMessage.value.isNotEmpty) {
        BotToast.showText(text: viewModel.errorMessage.value);
      }
    }

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              children: [
                SizedBox(height: 40.h),
                // Logo区域
                Container(
                  width: 100.w,
                  height: 100.h,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue,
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
                SizedBox(height: 10.h),
                const Text(
                  '滇商盟',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryBlue,
                  ),
                ),
                const Text(
                  'B2B代金券交易平台',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.info,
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
                              padding: EdgeInsets.symmetric(
                                  horizontal: 12.w, vertical: 16.h),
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
                                onChanged: (value) =>
                                    viewModel.phone.value = value,
                                keyboardType: TextInputType.phone,
                                maxLength: 11,
                                decoration: InputDecoration(
                                  hintText: '请输入手机号',
                                  hintStyle: const TextStyle(
                                      color: AppTheme.textTertiary),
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
                                    borderSide: const BorderSide(
                                        color: AppTheme.primaryBlue, width: 2),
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
                      StatefulBuilder(
                        builder: (context, setState) => TextField(
                          onChanged: (value) =>
                              viewModel.password.value = value,
                          keyboardType: TextInputType.text,
                          obscureText: !showPassword,
                          decoration: InputDecoration(
                            hintText: '请输入密码',
                            hintStyle:
                                const TextStyle(color: AppTheme.textTertiary),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.r),
                              borderSide:
                                  const BorderSide(color: AppTheme.borderColor),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.r),
                              borderSide: const BorderSide(
                                  color: AppTheme.primaryBlue, width: 2),
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 16.h,
                            ),
                            filled: true,
                            fillColor: AppTheme.bgTertiary,
                            suffixIcon: IconButton(
                              icon: Icon(
                                showPassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: AppTheme.textTertiary,
                              ),
                              onPressed: () {
                                setState(() {
                                  showPassword = !showPassword;
                                });
                              },
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 30.h),

                      // 登录按钮
                      SizedBox(
                        width: double.infinity,
                        height: 52.h,
                        child: Obx(() => ElevatedButton(
                              onPressed: viewModel.isLoading.value
                                  ? null
                                  : handleLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryBlue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                elevation: 0,
                              ),
                              child: viewModel.isLoading.value
                                  ? const CircularProgressIndicator(
                                      color: Colors.white)
                                  : const Text(
                                      '登录',
                                      style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold),
                                    ),
                            )),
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
                      style: TextStyle(
                          fontSize: 14, color: AppTheme.textSecondary),
                    ),
                    TextButton(
                      onPressed: () {
                        context.push('/register');
                      },
                      child: const Text(
                        '立即注册',
                        style: TextStyle(
                            fontSize: 14, color: AppTheme.primaryBlue),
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
