import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:bot_toast/bot_toast.dart';

import '../services/api_provider.dart';
import '../utils/storage.dart';
import '../utils/theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  int _countdown = 3;
  bool _authStatusChecked = false;
  int? _targetAuthStatus;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_countdown >= 1) {
          _countdown--;
        } else {
          _timer?.cancel();
          _tryNavigate();
        }
      });
    });
  }

  Future<void> _checkAuthStatus() async {
    try {
      String? token = StorageUtil.getToken();

      if (token == null || token.isEmpty) {
        _targetAuthStatus = -1;
        _authStatusChecked = true;
        _tryNavigate();
        return;
      }

      var response = await ApiProvider.getAuthStatus();
      var responseData = response.data as Map<String, dynamic>;
      var data = responseData['data'] as Map<String, dynamic>? ?? {};

      int authStatus = data['authStatus'] ?? 0;
      StorageUtil.setAuthStatus(authStatus);

      if (data['userInfo'] != null && data['userInfo'] is Map<String, dynamic>) {
        StorageUtil.setUserInfo(Map<String, dynamic>.from(data['userInfo']));
      }

      _targetAuthStatus = authStatus;
      _authStatusChecked = true;
      _tryNavigate();
    } catch (e) {
      BotToast.showText(text: '认证状态检查失败，请重新登录');
      StorageUtil.clearAll();
      _targetAuthStatus = -1;
      _authStatusChecked = true;
      _tryNavigate();
    }
  }

  void _tryNavigate() {
    if (_countdown > 0 || !_authStatusChecked) {
      return;
    }

    if (!mounted) {
      return;
    }

    if (_targetAuthStatus == -1) {
      context.go('/login');
    } else if (_targetAuthStatus == 2) {
      context.go('/home');
    } else if (_targetAuthStatus == 1) {
      context.go('/auth/pending');
    } else {
      context.go('/auth');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBlue,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 100.w,
                    height: 100.h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.card_giftcard,
                      size: 50.sp,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    '滇商盟',
                    style: TextStyle(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 30.h,
              child: const Center(
                child: Text(
                  '@2026 滇商盟',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white54,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 20.w,
              bottom: 60.h,
              child: Text(
                '${_countdown}秒进入交易大厅',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.white70,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
