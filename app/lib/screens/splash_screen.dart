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
    print('[SplashScreen] initState called');
    _checkAuthStatus();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    print('[SplashScreen] Starting countdown from 3');
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_countdown >= 1) {
          _countdown--;
          print('[SplashScreen] Countdown: $_countdown');
        } else {
          _timer?.cancel();
          print('[SplashScreen] Countdown finished');
          _tryNavigate();
        }
      });
    });
  }

  Future<void> _checkAuthStatus() async {
    print('[SplashScreen] _checkAuthStatus called');

    try {
      String? token = StorageUtil.getToken();
      print(
          '[SplashScreen] Token exists: ${token != null && token.isNotEmpty}');

      if (token == null || token.isEmpty) {
        print('[SplashScreen] No token, will go to login');
        _targetAuthStatus = -1;
        _authStatusChecked = true;
        _tryNavigate();
        return;
      }

      print('[SplashScreen] Calling getAuthStatus API');
      var response = await ApiProvider.getAuthStatus();
      print('[SplashScreen] getAuthStatus response: ${response.data}');

      var responseData = response.data as Map<String, dynamic>;
      var data = responseData['data'] as Map<String, dynamic>? ?? {};
      print('[SplashScreen] Response data: $data');

      int authStatus = data['authStatus'] ?? 0;
      print('[SplashScreen] authStatus: $authStatus');

      StorageUtil.setAuthStatus(authStatus);
      print('[SplashScreen] authStatus saved to storage');

      // 如果返回了 userInfo，也同步更新
      if (data['userInfo'] != null &&
          data['userInfo'] is Map<String, dynamic>) {
        print('[SplashScreen] Updating userInfo from API');
        StorageUtil.setUserInfo(Map<String, dynamic>.from(data['userInfo']));
      }

      _targetAuthStatus = authStatus;
      _authStatusChecked = true;
      _tryNavigate();
    } catch (e, stackTrace) {
      print('[SplashScreen] Error checking auth status: $e');
      print('[SplashScreen] Stack trace: $stackTrace');
      BotToast.showText(text: '认证状态检查失败，请重新登录');
      StorageUtil.clearAll();
      _targetAuthStatus = -1;
      _authStatusChecked = true;
      _tryNavigate();
    }
  }

  void _tryNavigate() {
    print('[SplashScreen] _tryNavigate called');
    print(
        '[SplashScreen] _countdown: $_countdown, _authStatusChecked: $_authStatusChecked');

    if (_countdown > 0 || !_authStatusChecked) {
      print('[SplashScreen] Not ready to navigate yet');
      return;
    }

    if (!mounted) {
      print('[SplashScreen] Widget not mounted, skip navigation');
      return;
    }

    print('[SplashScreen] _targetAuthStatus: $_targetAuthStatus');

    if (_targetAuthStatus == -1) {
      print('[SplashScreen] Navigating to /login');
      context.go('/login');
    } else if (_targetAuthStatus == 2) {
      print('[SplashScreen] Navigating to /home');
      context.go('/home');
    } else if (_targetAuthStatus == 1) {
      print('[SplashScreen] Navigating to /auth/pending');
      context.go('/auth/pending');
    } else {
      print('[SplashScreen] Navigating to /auth');
      context.go('/auth');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBlue,
      body: SafeArea(
        child: Center(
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
              SizedBox(height: 40.h),
              Text(
                '$_countdown',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
