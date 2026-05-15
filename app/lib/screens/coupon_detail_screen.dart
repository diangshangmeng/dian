import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:bot_toast/bot_toast.dart';

import '../services/api_provider.dart';
import '../utils/theme.dart';

class CouponDetailScreen extends StatefulWidget {
  final String id;

  const CouponDetailScreen({super.key, required this.id});

  @override
  State<CouponDetailScreen> createState() => _CouponDetailScreenState();
}

class _CouponDetailScreenState extends State<CouponDetailScreen> {
  Map<String, dynamic>? _couponInfo;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCouponInfo();
  }

  void _loadCouponInfo() async {
    try {
      var response = await ApiProvider.getListingList();
      var data = response.data['data'];
      List<Map<String, dynamic>> listings = List<Map<String, dynamic>>.from(data['list'] ?? []);
      
      setState(() {
        _couponInfo = listings.firstWhere(
          (item) => item['id'].toString() == widget.id,
          orElse: () => {},
        );
        _isLoading = false;
      });
    } catch (e) {
      BotToast.showText(text: '加载失败');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _buyNow() {
    if (_couponInfo == null || _couponInfo!.isEmpty) return;
    context.push('/order/create?listingId=${_couponInfo!['id']}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('券详情'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _couponInfo == null || _couponInfo!.isEmpty
              ? const Center(child: Text('券信息不存在'))
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                        margin: EdgeInsets.all(16.w),
                        padding: EdgeInsets.all(24.w),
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
                          children: [
                            Text(
                              '¥${_couponInfo!['originalPrice']}',
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.error,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              '面值',
                              style: TextStyle(
                                fontSize: 16,
                                color: AppTheme.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.symmetric(horizontal: 16.w),
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: AppTheme.bgSecondary,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              '售价',
                              style: TextStyle(fontSize: 16),
                            ),
                            Text(
                              '¥${_couponInfo!['sellingPrice']}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppTheme.bgSecondary,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          height: 52.h,
          child: ElevatedButton(
            onPressed: _buyNow,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: const Text(
              '立即购买',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }
}