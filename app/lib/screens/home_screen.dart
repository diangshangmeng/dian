import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../services/api_provider.dart';
import '../utils/storage.dart';
import '../utils/theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final RefreshController _refreshController =
      RefreshController(initialRefresh: false);

  List<Map<String, dynamic>> _listings = [];
  bool _isLoading = true;
  String _userCity = '';
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    try {
      var userInfo = StorageUtil.getUserInfo();
      if (userInfo != null) {
        setState(() {
          _userCity = userInfo['city'] ?? '';
          _isAdmin = userInfo['role'] == 'admin' || userInfo['isAdmin'] == true;
        });
      }

      var response = await ApiProvider.getListingList();
      var data = response.data['data'];

      setState(() {
        _listings = List<Map<String, dynamic>>.from(data['list'] ?? []);
        _isLoading = false;
      });
    } catch (e) {
      BotToast.showText(text: '加载失败');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onRefresh() async {
    try {
      var response = await ApiProvider.getListingList();
      var data = response.data['data'];
      setState(() {
        _listings = List<Map<String, dynamic>>.from(data['list'] ?? []);
      });
      _refreshController.refreshCompleted();
    } catch (e) {
      _refreshController.refreshFailed();
    }
  }

  void _goToCouponDetail(String listingId) {
    context.push('/coupon/detail?id=$listingId');
  }

  String _formatTime(String timeStr) {
    if (timeStr.isEmpty) return '';
    DateTime date = DateTime.parse(timeStr);
    DateTime now = DateTime.now();
    Duration diff = now.difference(date);
    if (diff.inMinutes < 1) {
      return '刚刚发布';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}分钟前';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}小时前';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}天前';
    } else {
      return '${date.month}-${date.day}';
    }
  }

  void _showCityPicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '选择城市',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  '昆明市',
                  '北京市',
                  '上海市',
                  '广州市',
                  '深圳市',
                ].map((city) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _userCity = city;
                      });
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: _userCity == city
                            ? AppTheme.primaryBlue
                            : Colors.grey[200],
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        city,
                        style: TextStyle(
                          color:
                              _userCity == city ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              SizedBox(height: 16.h),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text(
          '交易大厅',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 16.w),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on, size: 14),
                SizedBox(width: 4.w),
                Text(
                  '${_userCity.isEmpty ? '昆明市' : _userCity}交易区',
                  style: const TextStyle(fontSize: 14),
                ),
                GestureDetector(
                  onTap: _isAdmin ? _showCityPicker : null,
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: _isAdmin ? AppTheme.primaryBlue : Colors.grey,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SmartRefresher(
                controller: _refreshController,
                onRefresh: _onRefresh,
                child: _listings.isEmpty
                    ? const Center(
                        child: Text('暂无挂单',
                            style: TextStyle(color: AppTheme.textTertiary)),
                      )
                    : GridView.builder(
                        padding: EdgeInsets.all(16.w),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12.w,
                          mainAxisSpacing: 12.h,
                          childAspectRatio: 0.85,
                        ),
                        itemCount: _listings.length,
                        itemBuilder: (context, index) {
                          var item = _listings[index];
                          return GestureDetector(
                            onTap: () =>
                                _goToCouponDetail(item['id'].toString()),
                            child: Container(
                              padding: EdgeInsets.all(16.w),
                              decoration: BoxDecoration(
                                color: AppTheme.bgSecondary,
                                borderRadius: BorderRadius.circular(16.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '¥${item['originalPrice']}',
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.error,
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    '售价: ¥${item['sellingPrice']}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    _formatTime(item['createdAt'] ?? ''),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textTertiary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home, size: 24),
            label: '首页',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.card_giftcard, size: 24),
            label: '券包',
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
              context.go('/coupon/list');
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
