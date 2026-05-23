import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:image_picker/image_picker.dart';

import '../config/env.dart';
import '../services/api_provider.dart';
import '../utils/theme.dart';

class OrderPurchaseScreen extends StatefulWidget {
  final String productId;

  const OrderPurchaseScreen({super.key, required this.productId});

  @override
  State<OrderPurchaseScreen> createState() => _OrderPurchaseScreenState();
}

class _OrderPurchaseScreenState extends State<OrderPurchaseScreen> {
  final ImagePicker _picker = ImagePicker();

  Map<String, dynamic>? _productInfo;
  Map<String, dynamic>? _orderInfo;
  String _sellerPaymentCode = '';
  bool _isLoading = true;
  bool _isOrderCreated = false;
  int _remainingSeconds = 15 * 60;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _loadProductInfo();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _loadProductInfo() async {
    try {
      var response =
          await ApiProvider.getProductDetail(int.parse(widget.productId));
      var data = response.data['data'];
      debugPrint('商品详情响应: ${response.data}');

      // 尝试多种可能的字段名格式
      String title = data['title']?.toString() ??
          data['Title']?.toString() ??
          data['product_title']?.toString() ??
          data['productTitle']?.toString() ??
          '';
      String description = data['description']?.toString() ??
          data['Description']?.toString() ??
          data['product_description']?.toString() ??
          data['productDescription']?.toString() ??
          '';
      String imageUrl = data['image_url']?.toString() ??
          data['ImageURL']?.toString() ??
          data['DisplayImageURL']?.toString() ??
          data['product_image_url']?.toString() ??
          data['productImageURL']?.toString() ??
          '';
      num price = data['price'] ?? data['Price'] ?? 0;
      num originalPrice =
          data['original_price'] ?? data['OriginalPrice'] ?? price;
      String paymentCode = data['seller_payment_code_image_url']?.toString() ??
          data['SellerPaymentCodeImageURL']?.toString() ??
          '';

      debugPrint('解析商品标题: $title');
      debugPrint('解析商品描述: $description');
      debugPrint('解析商品图片: $imageUrl');
      debugPrint('解析商品价格: $price');
      debugPrint('解析商品原价: $originalPrice');
      debugPrint('解析收款码: $paymentCode');

      setState(() {
        _productInfo = {
          'title': title,
          'description': description,
          'image_url': imageUrl,
          'price': price,
          'original_price': originalPrice,
        };
        _sellerPaymentCode = paymentCode;
        _isLoading = false;
      });
      debugPrint('解析完成，_productInfo: $_productInfo');
    } catch (e) {
      debugPrint('加载商品详情失败: $e');
      BotToast.showText(text: '加载商品失败');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _createOrder() async {
    if (_productInfo == null) return;

    BotToast.showLoading();
    try {
      var response = await ApiProvider.createOrder(int.parse(widget.productId));
      debugPrint('创建订单完整响应: ${response.data}');
      var data = response.data['data'];

      // 尝试多种可能的字段名格式
      var orderData = data['order'] ?? data;
      String orderNo = orderData['order_no']?.toString() ??
          orderData['orderNo']?.toString() ??
          orderData['OrderNo']?.toString() ??
          '';
      String productTitle = orderData['product_title']?.toString() ??
          orderData['productTitle']?.toString() ??
          orderData['ProductTitle']?.toString() ??
          '';
      String productImage = orderData['product_image_url']?.toString() ??
          orderData['productImageUrl']?.toString() ??
          orderData['ProductImageURL']?.toString() ??
          '';
      int price = (orderData['price'] ?? orderData['Price'] ?? 0) as int;
      String paymentCode = data['seller_payment_code_image_url']?.toString() ??
          data['SellerPaymentCodeImageURL']?.toString() ??
          '';

      debugPrint('解析订单号: $orderNo');
      debugPrint('解析商品标题: $productTitle');
      debugPrint('解析商品图片: $productImage');
      debugPrint('解析价格: $price');
      debugPrint('解析收款码: $paymentCode');

      setState(() {
        _orderInfo = {
          'orderNo': orderNo,
          'productTitle': productTitle,
          'productImage': productImage,
          'price': price,
        };
        _sellerPaymentCode = paymentCode;
        _isOrderCreated = true;
      });
      debugPrint('解析出的订单信息: ${_orderInfo!['orderNo']}');

      _startTimer();
      BotToast.closeAllLoading();
      BotToast.showText(text: '订单创建成功');
    } catch (e) {
      debugPrint('创建订单失败: $e');
      BotToast.closeAllLoading();
      BotToast.showText(text: '创建订单失败');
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
    debugPrint('开始上传凭证, 订单号: ${_orderInfo!['orderNo']}, 图片路径: ${image.path}');
    BotToast.showLoading();
    try {
      var uploadResponse = await ApiProvider.uploadOrderImage(
          image.path, _orderInfo!['orderNo']);
      debugPrint('上传凭证响应: ${uploadResponse.data}');

      var responseData = uploadResponse.data as Map<String, dynamic>;
      var data = responseData['data'] as Map<String, dynamic>? ?? {};
      String voucherUrl = data['url']?.toString() ?? '';
      debugPrint('解析出的图片URL: $voucherUrl');

      var uploadVoucherData = {
        'order_no': _orderInfo!['orderNo'],
        'payment_voucher': voucherUrl,
      };
      debugPrint('准备调用uploadVoucher，参数: $uploadVoucherData');

      var voucherResponse = await ApiProvider.uploadVoucher(uploadVoucherData);
      debugPrint('uploadVoucher响应: ${voucherResponse.data}');

      BotToast.showText(text: '上传成功');
      _timer.cancel();
      Future.delayed(const Duration(milliseconds: 1500), () {
        context.go('/order/buy');
      });
    } catch (e) {
      debugPrint('上传凭证失败: $e');
      BotToast.showText(text: '上传失败: $e');
    } finally {
      BotToast.closeAllLoading();
    }
  }

  void _savePaymentCode() {
    BotToast.showText(text: '长按图片保存到相册');
  }

  String _getFullImageUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    return url.startsWith('http') ? url : '${Env.apiBaseUrl}$url';
  }

  Widget _buildProductInfo() {
    if (_productInfo == null) return const SizedBox();

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        borderRadius: BorderRadius.circular(12.r),
      ),
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('商品信息',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if ((_productInfo!['image_url']?.toString().isNotEmpty ?? false))
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: Image.network(
                    _getFullImageUrl(
                        _productInfo!['image_url']?.toString() ?? ''),
                    width: 100.w,
                    height: 100.h,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 100.w,
                        height: 100.h,
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.image, color: Colors.grey),
                      );
                    },
                  ),
                ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _productInfo!['title']?.toString() ?? '',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      _productInfo!['description']?.toString() ?? '',
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 14),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceInfo() {
    if (_productInfo == null) return const SizedBox();

    num price = _productInfo!['price'] ?? 0;
    num originalPrice = _productInfo!['original_price'] ?? price;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        borderRadius: BorderRadius.circular(12.r),
      ),
      padding: EdgeInsets.all(16.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('商品价格',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(height: 4.h),
              if (originalPrice > 0 && originalPrice != price)
                Text(
                  '原价: ¥${originalPrice / 100}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textTertiary,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
            ],
          ),
          Text(
            '¥${price / 100}',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.error,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCode() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        borderRadius: BorderRadius.circular(12.r),
      ),
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          const Text('卖家收款码 3', style: TextStyle(fontSize: 16)),
          SizedBox(height: 16.h),
          GestureDetector(
            onLongPress: _savePaymentCode,
            child: Container(
              width: 250.w,
              height: 250.h,
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.borderColor),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: _sellerPaymentCode.isNotEmpty
                  ? Image.network(
                      _getFullImageUrl(_sellerPaymentCode),
                      width: 250.w,
                      height: 250.h,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(child: Text('收款码加载失败'));
                      },
                    )
                  : const Center(child: Text('暂无收款码')),
            ),
          ),
          SizedBox(height: 12.h),
          const Text(
            '长按保存收款码',
            style: TextStyle(fontSize: 12, color: AppTheme.textTertiary),
          ),
        ],
      ),
    );
  }

  // 付款流程说明组件（注意：我修正了拼写错误，从_PaymentRuls改为_PaymentRules）
  Widget _PaymentRules() {
    // 构建单个规则项的内部方法
    Widget _buildRuleItem(int stepNumber, String title, String description) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 左侧步骤数字圆形
          Container(
            width: 24.w,
            height: 24.w,
            decoration: BoxDecoration(
              color: AppTheme.success,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Center(
              child: Text(
                '$stepNumber',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          // 右侧文字内容
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppTheme.textPrimary,
                  height: 1.5, // 行高优化，提高可读性
                ),
                children: [
                  TextSpan(
                    text: '$title：',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: description),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return Container(
      // width: double.infinity,
      // margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题
          Text(
            '付款流程说明',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          SizedBox(height: 16.h),
          // 4个步骤
          _buildRuleItem(1, '保存收款码', '长按收款码图片保存到手机相册'),
          SizedBox(height: 16.h),
          _buildRuleItem(2, '完成付款', '打开微信/支付宝，扫描相册中的收款码支付对应金额'),
          SizedBox(height: 16.h),
          _buildRuleItem(3, '上传凭证', '返回App，在订单详情页点击"上传付款凭证"，选择付款截图'),
          SizedBox(height: 16.h),
          _buildRuleItem(4, '等待确认', '卖家确认收款后，交易自动完成'),
        ],
      ),
    );
  }

  Widget _buildOrderCreatedView() {
    if (_orderInfo == null) return const SizedBox();

    String imageUrl =
        _getFullImageUrl(_orderInfo!['productImage']?.toString() ?? '');

    return Column(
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
                style: TextStyle(fontSize: 16, color: AppTheme.textSecondary),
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
                  if (imageUrl.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: Image.network(
                        imageUrl,
                        width: 80.w,
                        height: 80.h,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 80.w,
                            height: 80.h,
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.image, color: Colors.grey),
                          );
                        },
                      ),
                    ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              const Divider(height: 1),
              SizedBox(height: 16.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('订单号'),
                  Flexible(
                      child: Text(_orderInfo!['orderNo'] ?? '',
                          overflow: TextOverflow.ellipsis)),
                ],
              ),
              SizedBox(height: 10.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('售价'),
                  Text(
                    '¥${((_orderInfo!['price'] ?? 0) as num) / 100}',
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
        _buildPaymentCode(),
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
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPurchaseView() {
    return Column(
      children: [
        _buildProductInfo(),
        SizedBox(height: 20.h),
        _buildPriceInfo(),
        SizedBox(height: 20.h),
        _PaymentRules(),
        SizedBox(height: 30.h),
        SizedBox(
          width: double.infinity,
          height: 52.h,
          child: ElevatedButton(
            onPressed: _createOrder,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: const Text(
              '确认购买',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDisabled,
      appBar: AppBar(
        title: const Text('确认购买'),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _productInfo == null
                ? const Center(child: Text('商品不存在'))
                : SingleChildScrollView(
                    padding: EdgeInsets.all(20.w),
                    child: _isOrderCreated
                        ? _buildOrderCreatedView()
                        : _buildPurchaseView(),
                  ),
      ),
    );
  }
}
