import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:image_picker/image_picker.dart';

import '../services/api_provider.dart';
import '../utils/theme.dart';

class OrderCreateScreen extends StatefulWidget {
  final String productId;

  const OrderCreateScreen({super.key, required this.productId});

  @override
  State<OrderCreateScreen> createState() => _OrderCreateScreenState();
}

class _OrderCreateScreenState extends State<OrderCreateScreen> {
  final ImagePicker _picker = ImagePicker();

  Map<String, dynamic>? _orderInfo;
  String _sellerPaymentCode = '';
  bool _isLoading = true;
  int _remainingSeconds = 15 * 60;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _createOrder();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _createOrder() async {
    try {
      var response = await ApiProvider.createOrder(int.parse(widget.productId));

      var data = response.data['data'];
      setState(() {
        _orderInfo = {
          'orderNo': data['order']?['order_no'] ?? '',
          'productTitle': data['order']?['product_title'] ?? '',
          'productImage': data['order']?['product_image_url'] ?? '',
          'originalPrice': data['order']?['price'] ?? 0,
          'sellingPrice': data['order']?['price'] ?? 0,
        };
        _sellerPaymentCode =
            data['seller_payment_code_image_url']?.toString() ?? '';
        _isLoading = false;
      });

      _startTimer();
    } catch (e) {
      BotToast.showText(text: '创建订单失败');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          timer.cancel();
          BotToast.showText(text: '订单已超时自动取消');
          Future.delayed(const Duration(milliseconds: 1500), () {
            context.go('/home');
          });
        }
      });
    });
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _uploadVoucher() async {
    if (_orderInfo == null) return;

    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      _autoUploadVoucher(image);
    }
  }

  void _autoUploadVoucher(XFile image) async {
    BotToast.showLoading();
    try {
      var uploadResponse = await ApiProvider.uploadOrderImage(
          image.path, _orderInfo!['orderNo']);
      debugPrint('上传凭证响应: ${uploadResponse.data}');

      var responseData = uploadResponse.data as Map<String, dynamic>;
      var data = responseData['data'] as Map<String, dynamic>? ?? {};
      String voucherUrl = data['url']?.toString() ?? '';

      await ApiProvider.uploadVoucher({
        'order_no': _orderInfo!['orderNo'],
        'payment_voucher': voucherUrl,
      });

      BotToast.showText(text: '上传成功');
      _timer.cancel();
      Future.delayed(const Duration(milliseconds: 1500), () {
        context.go('/order/buy');
      });
    } catch (e) {
      debugPrint('上传凭证失败: $e');
      BotToast.showText(text: '手慢了，该券已被抢购，请浏览其他商品');
    } finally {
      BotToast.closeAllLoading();
    }
  }

  void _savePaymentCode() async {
    BotToast.showText(text: '长按图片保存到相册');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.accentGoldLighter,
      appBar: AppBar(
        title: const Text('订单创建成功'),
        leading: Container(),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _orderInfo == null
                ? const Center(child: Text('订单创建失败'))
                : SingleChildScrollView(
                    padding: EdgeInsets.all(20.w),
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: AppTheme.accentGoldLight,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.all(16.w),
                          child: Column(
                            children: [
                              const Text(
                                '请在规定时间内完成付款',
                                style: TextStyle(
                                    fontSize: 16,
                                    color: AppTheme.textSecondary),
                              ),
                              SizedBox(height: 12.h),
                              Text(
                                _formatTime(_remainingSeconds),
                                style: const TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.error,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 20.h),
                        Container(
                          decoration: BoxDecoration(
                            color: AppTheme.bgSecondary,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.all(16.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  if (_orderInfo!['productImage'] != null)
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8.r),
                                      child: Image.network(
                                        _orderInfo!['productImage'],
                                        width: 80.w,
                                        height: 80.h,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _orderInfo!['productTitle'] ?? '',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        SizedBox(height: 8.h),
                                        if (_orderInfo!['originalPrice'] !=
                                            null)
                                          Text(
                                            '原价: ¥${(_orderInfo!['originalPrice'] as num) / 100}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppTheme.textTertiary,
                                              decoration:
                                                  TextDecoration.lineThrough,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 16.h),
                              const Divider(height: 1),
                              SizedBox(height: 16.h),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('订单号'),
                                  Text(_orderInfo!['orderNo']),
                                ],
                              ),
                              SizedBox(height: 10.h),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('售价'),
                                  Text(
                                    '¥${(_orderInfo!['sellingPrice'] as num) / 100}',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryBlue,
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
                            color: AppTheme.bgSecondary,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.all(16.w),
                          child: Column(
                            children: [
                              const Text('卖家收款码 1',
                                  style: TextStyle(fontSize: 16)),
                              SizedBox(height: 16.h),
                              GestureDetector(
                                onLongPress: _savePaymentCode,
                                child: Container(
                                  width: 250.w,
                                  height: 250.h,
                                  decoration: BoxDecoration(
                                    border:
                                        Border.all(color: AppTheme.borderColor),
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  child: _sellerPaymentCode.isNotEmpty
                                      ? Image.network(
                                          _sellerPaymentCode,
                                          width: 250.w,
                                          height: 250.h,
                                          fit: BoxFit.contain,
                                        )
                                      : const Center(child: Text('暂无收款码')),
                                ),
                              ),
                              SizedBox(height: 12.h),
                              const Text(
                                '长按保存收款码',
                                style: TextStyle(
                                    fontSize: 12, color: AppTheme.textTertiary),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 30.h),
                        SizedBox(
                          width: double.infinity,
                          height: 52.h,
                          child: ElevatedButton(
                            onPressed: _uploadVoucher,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryBlue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                            child: const Text(
                              '上传付款凭证',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}
