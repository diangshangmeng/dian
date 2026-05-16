import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../services/api_provider.dart';
import '../utils/storage.dart';
import '../utils/theme.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  Map<String, dynamic>? _userInfo;
  int _authStatus = 0;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
    _loadAuthStatus();
  }

  void _loadUserInfo() {
    var userInfo = StorageUtil.getUserInfo();
    setState(() {
      _userInfo = userInfo;
    });
  }

  void _loadAuthStatus() async {
    try {
      var response = await ApiProvider.getAuthStatus();
      var data = response.data['data'];
      setState(() {
        _authStatus = data['authStatus'] ?? 0;
      });
      StorageUtil.setAuthStatus(_authStatus);
    } catch (e) {
      print(e);
    }
  }

  String _maskPhone(String phone) {
    if (phone.length >= 11) {
      return '${phone.substring(0, 3)}****${phone.substring(7)}';
    }
    return phone;
  }

  String _getAuthStatusText() {
    switch (_authStatus) {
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

  Color _getAuthStatusColor() {
    switch (_authStatus) {
      case 0:
        return const Color(0xFF999999);
      case 1:
        return const Color(0xFFFAAD14);
      case 2:
        return const Color(0xFF52C41A);
      case 3:
        return const Color(0xFFFF4D4F);
      default:
        return const Color(0xFF999999);
    }
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('提示'),
        content: const Text('确定要退出登录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              StorageUtil.clearAll();
              Navigator.pop(dialogContext);
              context.go('/login');
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(title: const Text('个人中心')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.all(24.w),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('手机号', style: TextStyle(fontSize: 14, color: Color(0xFF666666))),
                        Text(_userInfo != null ? _maskPhone(_userInfo!['phone'] ?? '') : '',
                            style: const TextStyle(fontSize: 16)),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('认证状态', style: TextStyle(fontSize: 14, color: Color(0xFF666666))),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4.r),
                            color: _getAuthStatusColor().withValues(alpha: 0.1),
                          ),
                          child: Text(
                            _getAuthStatusText(),
                            style: TextStyle(color: _getAuthStatusColor()),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.h),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('我的购买'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => context.push('/order/buy'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('我的卖出'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => context.push('/order/sell'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('我的商品'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => context.push('/product/list'),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.h),
              SizedBox(
                width: double.infinity,
                height: 48.h,
                child: OutlinedButton(
                  onPressed: _logout,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFFF4D4F)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: const Text('退出登录', style: TextStyle(color: Color(0xFFFF4D4F))),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 3,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home, size: 24),
            label: '首页',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.card_giftcard, size: 24),
            label: '商品',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart, size: 24),
            label: '订单',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person, size: 24),
            label: '我的',
          ),
        ],
        selectedItemColor: AppTheme.primaryBlue,
        unselectedItemColor: AppTheme.textSecondary,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        onTap: (index) {
          switch (index) {
            case 0:
              context.go('/home');
              break;
            case 1:
              context.go('/product/list');
              break;
            case 2:
              context.go('/orders');
              break;
            case 3:
              context.go('/user/profile');
              break;
          }
        },
      ),
    );
  }
}