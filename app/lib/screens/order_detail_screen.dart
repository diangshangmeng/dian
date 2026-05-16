import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:image_picker/image_picker.dart';

import '../services/api_provider.dart';
import '../utils/theme.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderNo;

  const OrderDetailScreen({super.key, required this.orderNo});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final ImagePicker _picker = ImagePicker();
  static const String baseUrl = 'http://192.168.1.15:8080';

  Map<String, dynamic>? _orderDetail;
  bool _isLoading = true;
  bool _isBuyer = true;

  @override
  void initState() {
    super.initState();
    _loadOrderDetail();
  }

  void _loadOrderDetail() async {
    try {
      var response = await ApiProvider.getOrderDetail(widget.orderNo);
      var data = response.data['data'];

      setState(() {
        _orderDetail = data;
        _isLoading = false;
      });
    } catch (e) {
      BotToast.showText(text: '加载失败');
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _getStatusText(int status) {
    switch (status) {
      case 0:
        return '待付款';
      case 1:
        return _isBuyer ? '待确认' : '待审核';
      case 2:
        return '已完成';
      case 3:
        return '已取消';
      default:
        return '未知';
    }
  }

  Color _getStatusColor(int status) {
    switch (status) {
      case 0:
        return AppTheme.warning;
      case 1:
        return AppTheme.info;
      case 2:
        return AppTheme.success;
      case 3:
        return AppTheme.textTertiary;
      default:
        return AppTheme.textTertiary;
    }
  }

  void _uploadVoucher() async {
    if (_orderDetail == null) return;

    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      BotToast.showLoading();
      try {
        var uploadResponse = await ApiProvider.uploadOrderImage(image.path, widget.orderNo);
        debugPrint('上传凭证响应: ${uploadResponse.data}');

        var responseData = uploadResponse.data as Map<String, dynamic>;
        var data = responseData['data'] as Map<String, dynamic>? ?? {};
        String voucherUrl = data['url']?.toString() ?? '';

        await ApiProvider.uploadVoucher({
          'order_no': widget.orderNo,
          'voucher_url': voucherUrl,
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



  void _confirmOrder() async {
    BotToast.showLoading();
    try {
      await ApiProvider.confirmOrder(widget.orderNo);
      BotToast.showText(text: '发货成功');
      _loadOrderDetail();
    } catch (e) {
      BotToast.showText(text: '操作失败');
    } finally {
      BotToast.closeAllLoading();
    }
  }

  Widget _buildWatermarkedImage(String imageUrl, String orderNo) {
    String displayUrl = imageUrl;
    if (imageUrl.isNotEmpty && !imageUrl.startsWith('http')) {
      displayUrl = '$baseUrl$imageUrl';
    }
    final String timestamp = DateTime.now().toString().substring(0, 19);

    return Stack(
      alignment: Alignment.center,
      children: [
        Image.network(
          displayUrl,
          width: double.infinity,
          height: 300.h,
          fit: BoxFit.contain,
        ),
        Container(
          width: double.infinity,
          height: 300.h,
          color: Colors.black.withValues(alpha: 0.2),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  orderNo,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    shadows: const [
                      Shadow(color: Colors.black, blurRadius: 4),
                      Shadow(color: Colors.black, blurRadius: 4, offset: Offset(1, 1)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  timestamp,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    shadows: const [
                      Shadow(color: Colors.black, blurRadius: 4),
                      Shadow(color: Colors.black, blurRadius: 4, offset: Offset(1, 1)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBuyerPendingPayment() {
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
              const Text('卖家收款码', style: TextStyle(fontSize: 16)),
              SizedBox(height: 16.h),
              Container(
                width: 200.w,
                height: 200.h,
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.borderColor),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Image.network(
                  'https://neeko-copilot.bytedance.net/api/text_to_image?prompt=payment%20qr%20code%20wechat%20alipay%20clean%20simple&image_size=square',
                  width: 200.w,
                  height: 200.h,
                  fit: BoxFit.contain,
                ),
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
            child: const Text('上传付款凭证', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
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
          const Text('交易完成', style: TextStyle(fontSize: 16, color: AppTheme.success, fontWeight: FontWeight.bold)),
          SizedBox(height: 12.h),
          Text('感谢您的购买！', style: TextStyle(color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildSellerReviewing() {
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
              const Text('买家付款凭证', style: TextStyle(fontSize: 16)),
              SizedBox(height: 12.h),
              _orderDetail!['paymentVoucher'] != null && _orderDetail!['paymentVoucher'].isNotEmpty
                  ? _buildWatermarkedImage(_orderDetail!['paymentVoucher'], widget.orderNo)
                  : Container(
                      width: double.infinity,
                      height: 200.h,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppTheme.borderColor),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: const Center(child: Text('暂无付款凭证')),
                    ),
            ],
          ),
        ),
        SizedBox(height: 20.h),
        SizedBox(
          width: double.infinity,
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
            child: const Text('确认发货', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildActionArea() {
    int status = _orderDetail!['status'] ?? 0;

    if (_isBuyer) {
      switch (status) {
        case 0:
          return _buildBuyerPendingPayment();
        case 1:
          return const Center(child: Text('等待卖家确认...', style: TextStyle(color: AppTheme.info)));
        case 2:
          return _buildBuyerCompleted();
        case 3:
          return const Center(child: Text('订单已取消', style: TextStyle(color: AppTheme.textTertiary)));
        default:
          return const Center(child: Text('未知状态'));
      }
    } else {
      switch (status) {
        case 0:
          return const Center(child: Text('等待买家付款...', style: TextStyle(color: AppTheme.warning)));
        case 1:
          return _buildSellerReviewing();
        case 2:
          return const Center(child: Text('交易已完成', style: TextStyle(color: AppTheme.success)));
        case 3:
          return const Center(child: Text('订单已取消', style: TextStyle(color: AppTheme.textTertiary)));
        default:
          return const Center(child: Text('未知状态'));
      }
    }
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
                              Text('订单号: ${_orderDetail!['orderNo']}'),
                              Text(
                                _getStatusText(_orderDetail!['status']),
                                style: TextStyle(color: _getStatusColor(_orderDetail!['status'])),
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
                              const Text('商品信息', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              SizedBox(height: 12.h),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (_orderDetail!['productImageURL'] != null && _orderDetail!['productImageURL'].isNotEmpty)
                                    Container(
                                      width: 80.w,
                                      height: 80.h,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8.r),
                                        image: DecorationImage(
                                          image: NetworkImage(
                                            _orderDetail!['productImageURL'].startsWith('http')
                                                ? _orderDetail!['productImageURL']
                                                : '$baseUrl${_orderDetail!['productImageURL']}',
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _orderDetail!['productTitle'] ?? '',
                                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                        ),
                                        SizedBox(height: 8.h),
                                        Text(
                                          _orderDetail!['productDescription'] ?? '',
                                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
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
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('原价'),
                                  Text('¥${_orderDetail!['originalPrice']}'),
                                ],
                              ),
                              SizedBox(height: 10.h),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('售价'),
                                  Text(
                                    '¥${_orderDetail!['sellingPrice']}',
                                    style: const TextStyle(
                                      fontSize: 18,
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
                        _buildActionArea(),
                      ],
                    ),
                  ),
      ),
    );
  }
}