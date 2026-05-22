import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:bot_toast/bot_toast.dart';

import '../config/env.dart';
import '../services/api_provider.dart';
import '../utils/storage.dart';
import '../utils/theme.dart';

class CouponDetailScreen extends StatefulWidget {
  final String id;

  const CouponDetailScreen({super.key, required this.id});

  @override
  State<CouponDetailScreen> createState() => _CouponDetailScreenState();
}

class _CouponDetailScreenState extends State<CouponDetailScreen> {
  Map<String, dynamic>? _productInfo;
  Map<String, dynamic>? _userInfo;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProductInfo();
    _loadUserInfo();
  }

  void _loadUserInfo() async {
    var userInfo = await StorageUtil.getUserInfo();
    setState(() {
      _userInfo = userInfo;
    });
  }

  bool _isOwner() {
    if (_userInfo == null || _productInfo == null) return false;
    return _userInfo!['phone'] == _productInfo!['OwnerPhone'];
  }

  void _loadProductInfo() async {
    try {
      var response = await ApiProvider.getProductDetail(int.parse(widget.id));
      var data = response.data['data'];

      setState(() {
        _productInfo = Map<String, dynamic>.from(data ?? {});
        _isLoading = false;
      });
    } catch (e) {
      BotToast.showText(text: '加载失败');
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _formatPrice(int price) {
    return '¥${(price / 100).toStringAsFixed(2)}';
  }

  String _getFullImageUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    return url.startsWith('http') ? url : '${Env.apiBaseUrl}$url';
  }

  void _buyNow() {
    if (_productInfo == null || _productInfo!.isEmpty) return;
    context.push('/order/purchase?productId=${_productInfo!['ID']}');
  }

  @override
  Widget build(BuildContext context) {
    var extra = GoRouterState.of(context).extra;
    if (extra != null && _isLoading) {
      _productInfo = Map<String, dynamic>.from(extra as Map);
      _isLoading = false;
    }
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('商品详情'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _productInfo == null || _productInfo!.isEmpty
              ? const Center(child: Text('商品信息不存在'))
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        color: Colors.grey.shade200,
                        child:
                            _getFullImageUrl(_productInfo!['DisplayImageURL'])
                                    .isNotEmpty
                                ? Image.network(
                                    _getFullImageUrl(
                                        _productInfo!['DisplayImageURL']),
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Center(
                                        child: Icon(
                                          Icons.image,
                                          size: 80.sp,
                                          color: Colors.grey,
                                        ),
                                      );
                                    },
                                  )
                                : Center(
                                    child: Icon(
                                      Icons.image,
                                      size: 80.sp,
                                      color: Colors.grey,
                                    ),
                                  ),
                      ),
                      Container(
                        width: double.infinity,
                        margin: EdgeInsets.all(16.w),
                        padding: EdgeInsets.all(20.w),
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
                              _productInfo!['Title'] ?? '',
                              style: TextStyle(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              _formatPrice(_productInfo!['Price'] ?? 0),
                              style: TextStyle(
                                fontSize: 28.sp,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.error,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              _productInfo!['Description'] ?? '',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: AppTheme.textSecondary,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
      bottomNavigationBar: _isOwner()
          ? null
          : Container(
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
