import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:bot_toast/bot_toast.dart';

import '../services/api_provider.dart';
import '../utils/theme.dart';

class CouponListScreen extends StatefulWidget {
  const CouponListScreen({super.key});

  @override
  State<CouponListScreen> createState() => _CouponListScreenState();
}

class _CouponListScreenState extends State<CouponListScreen> {
  List<Map<String, dynamic>> _coupons = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCoupons();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadCoupons();
  }

  void _loadCoupons() async {
    setState(() {
      _isLoading = true;
    });

    try {
      var response = await ApiProvider.getMyCoupons();
      var data = response.data['data'];

      setState(() {
        _coupons = List<Map<String, dynamic>>.from(data['list'] ?? []);
        _isLoading = false;
      });
    } catch (e) {
      BotToast.showText(text: '加载失败');
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _maskCode(String code) {
    if (code.length <= 8) {
      return '${code.substring(0, 4).toUpperCase()}****';
    }
    int midEnd = code.length ~/ 2 + 2;
    return '${code.substring(0, 4).toUpperCase()}-****-${code.substring(midEnd).toUpperCase()}';
  }

  String _getStatusText(int status) {
    switch (status) {
      case 0:
        return '可售卖';
      case 1:
        return '已挂单';
      case 2:
        return '交易中';
      default:
        return '未知';
    }
  }

  Color _getStatusColor(int status) {
    switch (status) {
      case 0:
        return const Color(0xFF52C41A);
      case 1:
        return const Color(0xFFFAAD14);
      case 2:
        return const Color(0xFF1890FF);
      default:
        return const Color(0xFF999999);
    }
  }

  void _createListing(String couponId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('设置售价'),
        content: TextField(
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(hintText: '请输入售价'),
          onSubmitted: (value) {
            double? price = double.tryParse(value);
            if (price != null && price > 0) {
              _submitListing(couponId, price);
            }
            Navigator.pop(context);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              // 处理提交
              Navigator.pop(context);
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  void _submitListing(String couponId, double price) async {
    BotToast.showLoading();
    try {
      await ApiProvider.createListing({
        'couponId': couponId,
        'sellingPrice': price,
      });

      BotToast.showText(text: '挂单成功');
      _loadCoupons();
    } catch (e) {
      BotToast.showText(text: '挂单失败');
    } finally {
      BotToast.closeAllLoading();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('我的资产 (可售卖)'),
        actions: [
          TextButton(
            onPressed: () => context.push('/coupon/add'),
            child: const Text('添加券码', style: TextStyle(color: Color(0xFF007AFF))),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _coupons.isEmpty
                ? const Center(child: Text('暂无券码', style: TextStyle(color: Color(0xFF999999))))
                : ListView.builder(
                    padding: EdgeInsets.all(20.w),
                    itemCount: _coupons.length,
                    itemBuilder: (context, index) {
                      var item = _coupons[index];
                      return Container(
                          margin: EdgeInsets.only(bottom: 12.h),
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: AppTheme.bgSecondary,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _maskCode(item['code']),
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                                  ),
                                  SizedBox(height: 6.h),
                                  Text(
                                    '面值: ¥${item['originalPrice']}',
                                    style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                                  ),
                                  SizedBox(height: 6.h),
                                  Text(
                                    _getStatusText(item['status'] ?? 0),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: _getStatusColor(item['status'] ?? 0),
                                    ),
                                  ),
                                ],
                              ),
                              if (item['status'] == 0)
                                ElevatedButton(
                                  onPressed: () => _createListing(item['id'].toString()),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.primaryBlue,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6.r),
                                    ),
                                  ),
                                  child: const Text('一键挂单', style: TextStyle(color: Colors.white)),
                                ),
                            ],
                          ),
                        );
                    },
                  ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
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