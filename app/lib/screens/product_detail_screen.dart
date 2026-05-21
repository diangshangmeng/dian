import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:get/get.dart';
import 'package:bot_toast/bot_toast.dart';

import '../viewmodels/product_detail_viewmodel.dart';
import '../utils/theme.dart';

class ProductDetailScreen extends StatelessWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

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

  void _publishProduct(BuildContext context, ProductDetailViewModel viewModel) async {
    if (viewModel.productDetail.isEmpty) return;

    int productId = viewModel.productDetail['ID'] ?? viewModel.productDetail['id'] ?? 0;
    if (productId == 0) {
      BotToast.showText(text: '商品ID无效');
      return;
    }

    BotToast.showLoading();
    bool success = await viewModel.publishProduct(productId);
    BotToast.closeAllLoading();

    if (success) {
      BotToast.showText(text: '上架成功');
      context.go('/product/list');
    } else {
      BotToast.showText(text: viewModel.errorMessage.value.isNotEmpty 
          ? viewModel.errorMessage.value 
          : '上架失败');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProductDetailViewModel viewModel = Get.find<ProductDetailViewModel>();
    
    final extraData = GoRouterState.of(context).extra;
    if (extraData != null && extraData is Map<String, dynamic>) {
      viewModel.productDetail.assignAll(extraData);
      viewModel.isLoading.value = false;
    } else {
      final id = int.tryParse(productId) ?? 0;
      if (id > 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          viewModel.getProductDetail(id);
        });
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('商品详情'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Obx(
        () => viewModel.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : viewModel.productDetail.isEmpty
                ? const Center(child: Text('商品不存在'))
                : Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.all(16.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF0F0F0),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12.r),
                                  child: viewModel.productDetail['DisplayImageURL'] != null &&
                                          viewModel.productDetail['DisplayImageURL'].isNotEmpty
                                      ? Image.network(
                                          viewModel.productDetail['DisplayImageURL'],
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return const Center(
                                              child: Icon(Icons.image,
                                                  size: 80, color: Color(0xFFCCCCCC)),
                                            );
                                          },
                                        )
                                      : const Center(
                                          child: Icon(Icons.image,
                                              size: 80, color: Color(0xFFCCCCCC)),
                                        ),
                                ),
                              ),
                              SizedBox(height: 20.h),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(16.w),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      viewModel.productDetail['Title'] ?? '',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF333333),
                                      ),
                                    ),
                                    SizedBox(height: 12.h),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '¥${((viewModel.productDetail['Price'] ?? 0) / 100).toStringAsFixed(2)}',
                                          style: TextStyle(
                                            fontSize: 28,
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.primaryBlue,
                                          ),
                                        ),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 12.w, vertical: 6.h),
                                          decoration: BoxDecoration(
                                            color: _getStatusColor(
                                                    viewModel.productDetail['Status'] ?? 0)
                                                .withOpacity(0.12),
                                            borderRadius: BorderRadius.circular(6.r),
                                          ),
                                          child: Text(
                                            _getStatusText(
                                                viewModel.productDetail['Status'] ?? 0),
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: _getStatusColor(
                                                  viewModel.productDetail['Status'] ?? 0),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 16.h),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(16.w),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      '商品描述',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF333333),
                                      ),
                                    ),
                                    SizedBox(height: 12.h),
                                    Text(
                                      viewModel.productDetail['Description'] ?? '暂无描述',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF666666),
                                        height: 1.6,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 16.h),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(16.w),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      '付款码',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF333333),
                                      ),
                                    ),
                                    SizedBox(height: 12.h),
                                    Container(
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF0F0F0),
                                        borderRadius: BorderRadius.circular(8.r),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8.r),
                                        child: viewModel.productDetail['PaymentImageURL'] !=
                                                    null &&
                                                viewModel.productDetail['PaymentImageURL']
                                                    .isNotEmpty
                                            ? Image.network(
                                                viewModel.productDetail['PaymentImageURL'],
                                                width: double.infinity,
                                                fit: BoxFit.contain,
                                                errorBuilder: (context, error, stackTrace) {
                                                  return const Center(
                                                    child: Text(
                                                      '暂无付款码',
                                                      style: TextStyle(
                                                        color: Color(0xFF999999),
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                  );
                                                },
                                              )
                                            : const Center(
                                                child: Text(
                                                  '暂无付款码',
                                                  style: TextStyle(
                                                    color: Color(0xFF999999),
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 100.h),
                            ],
                          ),
                        ),
                      ),
                      if (viewModel.productDetail['Status'] == 0)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, -5),
                              ),
                            ],
                          ),
                          child: SafeArea(
                            top: false,
                            child: SizedBox(
                              height: 52.h,
                              child: ElevatedButton(
                                onPressed: () => _publishProduct(context, viewModel),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryBlue,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  elevation: 0,
                                ),
                                child: const Text(
                                  '售卖',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
      ),
    );
  }
}