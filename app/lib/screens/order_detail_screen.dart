import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:image_picker/image_picker.dart';

import '../config/env.dart';
import '../services/api_provider.dart';
import '../utils/storage.dart';
import '../utils/theme.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderNo;

  const OrderDetailScreen({super.key, required this.orderNo});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final ImagePicker _picker = ImagePicker();

  Map<String, dynamic>? _orderDetail;
  bool _isLoading = true;
  int _remainingSeconds = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadOrderDetail();
  }

  void _loadOrderDetail() async {
    try {
      var response = await ApiProvider.getOrderDetail(widget.orderNo);
      var data = response.data['data'];

      debugPrint('========== 订单详情响应 ==========');
      debugPrint('完整响应: ${response.data}');
      debugPrint('data字段: $data');

      setState(() {
        _orderDetail = data;
        _isLoading = false;
      });

      int status = data['status'] as int? ?? 0;
      if (status == 0) {
        String? expiredAt = data['expired_at']?.toString();
        if (expiredAt != null && expiredAt.isNotEmpty) {
          DateTime expiredDateTime = DateTime.parse(expiredAt);
          DateTime now = DateTime.now();
          int remaining = expiredDateTime.difference(now).inSeconds;
          if (remaining > 0) {
            setState(() {
              _remainingSeconds = remaining;
            });
            _startTimer();
          }
        }
      }
    } catch (e) {
      debugPrint('========== 加载订单详情失败 ==========');
      debugPrint('错误: $e');
      BotToast.showText(text: '加载失败');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showFullScreenImage(String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(color: Colors.black87),
            ),
            Center(
              child: InteractiveViewer(
                child: Image.network(
                  _getFullImageUrl(imageUrl),
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(
                        child: CircularProgressIndicator(color: Colors.white));
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                        child: Text('图片加载失败',
                            style: TextStyle(color: Colors.white)));
                  },
                ),
              ),
            ),
            Positioned(
              top: 50,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getStatusText(int status, item) {
    String? statusText = '已付款';
    String? currentUserPhone = _getCurrentUserPhone();
    String? orderSellerPhone = item['seller_phone']?.toString();
    bool isSeller = currentUserPhone == orderSellerPhone;
    switch (status) {
      case 0:
        return '未付款';
      case 1:
        if (isSeller) statusText = '请确认';
        return statusText;
      case 2:
        return '交易完成';
      case 3:
        return '交易取消';
      case 4:
        return '超时关闭';
      default:
        return '未知';
    }
  }

  Color _getSellerStatusColor(item) {
    int? status = item['status'] ?? 0;
    String? currentUserPhone = _getCurrentUserPhone();
    String? orderSellerPhone = item['seller_phone']?.toString();
    bool isSeller = currentUserPhone == orderSellerPhone;
    Color color = AppTheme.info;

    switch (status) {
      case 0:
        return AppTheme.warning;
      case 1:
        if (isSeller) color = AppTheme.error;
        return color;
      case 2:
        return AppTheme.success;
      case 3:
        return AppTheme.textTertiary;
      case 4:
        return AppTheme.textTertiary;
      default:
        return AppTheme.textTertiary;
    }
  }

  void _confirmOrder() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认订单'),
        content: const Text('确认买家的付款凭证无误？确认后订单将完成，商品所有权将转移给买家。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              BotToast.showLoading();
              try {
                await ApiProvider.confirmOrder(widget.orderNo);
                BotToast.showText(text: '订单确认成功');
                _loadOrderDetail();
              } catch (e) {
                debugPrint('确认订单失败: $e');
                BotToast.showText(text: '确认失败');
              } finally {
                BotToast.closeAllLoading();
              }
            },
            child: const Text('确认'),
          ),
        ],
      ),
    );
  }

  void _cancelOrder() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('取消订单'),
        content: const Text('确定要取消此订单吗？订单将被关闭，买家需要重新上传付款凭证。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('返回'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              BotToast.showLoading();
              try {
                await ApiProvider.sellerCancelOrder(widget.orderNo);
                BotToast.showText(text: '订单已取消');
                _loadOrderDetail();
              } catch (e) {
                debugPrint('取消订单失败: $e');
                BotToast.showText(text: '取消失败');
              } finally {
                BotToast.closeAllLoading();
              }
            },
            child: const Text('确定取消'),
          ),
        ],
      ),
    );
  }

  void _uploadVoucher() async {
    if (_orderDetail == null) return;

    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      BotToast.showLoading();
      try {
        var uploadResponse =
            await ApiProvider.uploadOrderImage(image.path, widget.orderNo);
        debugPrint('上传凭证响应: ${uploadResponse.data}');

        var responseData = uploadResponse.data as Map<String, dynamic>;
        var data = responseData['data'] as Map<String, dynamic>? ?? {};
        String voucherUrl = data['url']?.toString() ?? '';

        await ApiProvider.uploadVoucher({
          'order_no': widget.orderNo,
          'payment_voucher': voucherUrl,
        });

        BotToast.showText(text: '上传成功');
        _loadOrderDetail();
      } catch (e) {
        debugPrint('上传凭证失败: $e');
        BotToast.showText(text: '上传失败');
      } finally {
        BotToast.closeAllLoading();
      }
    }
  }

  String? _getCurrentUserPhone() {
    final userInfo = StorageUtil.getUserInfo();
    return userInfo?['phone']?.toString();
  }

  Widget _buildBuyerPendingPayment() {
    String? paymentCodeUrl =
        _orderDetail!['payment_code_image_url']?.toString();
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppTheme.bgSecondary,
            borderRadius: BorderRadius.circular(12.r),
          ),
          padding: EdgeInsets.all(16.w),
          child: Column(
            children: [
              const Text(
                '请在规定时间内完成付款',
                style: TextStyle(fontSize: 16, color: AppTheme.textSecondary),
              ),
              SizedBox(height: 12.h),
              Text(
                _formatTime(_remainingSeconds),
                style: const TextStyle(
                  fontSize: 24,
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
            children: [
              const Text('卖家收款码', style: TextStyle(fontSize: 16)),
              SizedBox(height: 16.h),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.borderColor),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: paymentCodeUrl != null && paymentCodeUrl.isNotEmpty
                    ? Image.network(
                        _getFullImageUrl(paymentCodeUrl),
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(child: Text('收款码加载失败'));
                        },
                      )
                    : const Center(child: Text('暂无收款码')),
              ),
              SizedBox(height: 12.h),
              const Text(
                '长按保存收款码',
                style: TextStyle(fontSize: 12, color: AppTheme.textTertiary),
              ),
            ],
          ),
        ),
        SizedBox(height: 20.h),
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
            child: const Text('上传付款凭证',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildBuyerWaitingConfirmation() {
    String? paymentVoucher = _orderDetail!['payment_voucher']?.toString();
    return Column(
      children: [
        if (paymentVoucher != null && paymentVoucher.isNotEmpty) ...[
          Container(
            decoration: BoxDecoration(
              color: AppTheme.bgSecondary,
              borderRadius: BorderRadius.circular(12.r),
            ),
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('买家付款凭证',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                SizedBox(height: 12.h),
                GestureDetector(
                  onTap: () => _showFullScreenImage(paymentVoucher),
                  child: Container(
                    width: double.infinity,
                    height: 200.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: AppTheme.borderColor),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: Image.network(
                        _getFullImageUrl(paymentVoucher),
                        fit: BoxFit.contain,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(
                              child: CircularProgressIndicator());
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(child: Text('凭证加载失败'));
                        },
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                const Text('点击图片查看大图',
                    style:
                        TextStyle(fontSize: 12, color: AppTheme.textTertiary)),
              ],
            ),
          ),
        ],
        SizedBox(height: 20.h),
        const Center(
          child: Text('等待卖家确认...', style: TextStyle(color: AppTheme.info)),
        ),
      ],
    );
  }

  Widget _buildSellerWaitingConfirmation() {
    String? paymentVoucher = _orderDetail!['payment_voucher']?.toString();
    return Column(
      children: [
        if (paymentVoucher != null && paymentVoucher.isNotEmpty) ...[
          Container(
            decoration: BoxDecoration(
              color: AppTheme.bgSecondary,
              borderRadius: BorderRadius.circular(12.r),
            ),
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('买家付款凭证',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                SizedBox(height: 12.h),
                GestureDetector(
                  onTap: () => _showFullScreenImage(paymentVoucher),
                  child: Container(
                    width: double.infinity,
                    height: 200.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: AppTheme.borderColor),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: Image.network(
                        _getFullImageUrl(paymentVoucher),
                        fit: BoxFit.contain,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(
                              child: CircularProgressIndicator());
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(child: Text('凭证加载失败'));
                        },
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                const Text('点击图片查看大图',
                    style:
                        TextStyle(fontSize: 12, color: AppTheme.textTertiary)),
              ],
            ),
          ),
        ],
        SizedBox(height: 20.h),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 52.h,
                child: ElevatedButton(
                  onPressed: _cancelOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.warning,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: const Text('取消'),
                ),
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: SizedBox(
                height: 52.h,
                child: ElevatedButton(
                  onPressed: _confirmOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.success,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: const Text('确认'),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBuyerCompleted() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        borderRadius: BorderRadius.circular(12.r),
      ),
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          const Text('交易完成',
              style: TextStyle(
                  fontSize: 16,
                  color: AppTheme.success,
                  fontWeight: FontWeight.bold)),
          SizedBox(height: 12.h),
          Text('感谢您的购买！', style: TextStyle(color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildActionArea() {
    int status = _orderDetail!['status'] as int? ?? 0;

    switch (status) {
      case 0:
        return _buildBuyerPendingPayment();
      case 1:
        String? currentUserPhone = _getCurrentUserPhone();
        String? orderSellerPhone = _orderDetail!['seller_phone']?.toString();
        bool isSeller = currentUserPhone == orderSellerPhone;
        if (isSeller) {
          return _buildSellerWaitingConfirmation();
        } else {
          return _buildBuyerWaitingConfirmation();
        }
      case 2:
        return _buildBuyerCompleted();
      case 3:
        return const Center(
            child:
                Text('订单已取消', style: TextStyle(color: AppTheme.textTertiary)));
      case 4:
        return const Center(
            child: Text('订单已超时关闭',
                style: TextStyle(color: AppTheme.textTertiary)));
      default:
        return const Center(child: Text('未知状态'));
    }
  }

  String _getFullImageUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    return url.startsWith('http') ? url : '${Env.apiBaseUrl}$url';
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          timer.cancel();
          BotToast.showText(text: '订单已超时自动关闭');
        }
      });
    });
  }

  @override
  void dispose() {
    if (_timer != null) {
      _timer!.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(title: const Text('订单详情')),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _orderDetail == null
                ? const Center(child: Text('订单不存在'))
                : SingleChildScrollView(
                    padding: EdgeInsets.all(20.w),
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: AppTheme.bgSecondary,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.all(16.w),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('订单号: ${_orderDetail!['order_no']}'),
                              Text(
                                _getStatusText(
                                    _orderDetail!['status'] as int? ?? 0,
                                    _orderDetail),
                                style: TextStyle(
                                    color: _getSellerStatusColor(_orderDetail)),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Container(
                          decoration: BoxDecoration(
                            color: AppTheme.bgSecondary,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.all(16.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('商品信息',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                              SizedBox(height: 12.h),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (_orderDetail!['product_image_url'] !=
                                          null &&
                                      _orderDetail!['product_image_url']
                                          .toString()
                                          .isNotEmpty)
                                    Container(
                                      width: 80.w,
                                      height: 80.h,
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(8.r),
                                        image: DecorationImage(
                                          image: NetworkImage(
                                            _getFullImageUrl(_orderDetail![
                                                    'product_image_url']
                                                ?.toString()),
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _orderDetail!['product_title']
                                                  ?.toString() ??
                                              '',
                                          style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        SizedBox(height: 8.h),
                                        Text(
                                          _orderDetail!['product_description']
                                                  ?.toString() ??
                                              '',
                                          style: TextStyle(
                                              color: AppTheme.textSecondary,
                                              fontSize: 14),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Container(
                          decoration: BoxDecoration(
                            color: AppTheme.bgSecondary,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.all(16.w),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('订单金额'),
                              Text(
                                '¥${((_orderDetail!['price'] ?? 0) / 100)}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryBlue,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 20.h),
                        _buildActionArea(),
                      ],
                    ),
                  ),
      ),
    );
  }
}
