import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../viewmodels/product_viewmodel.dart';
import '../utils/theme.dart';
import '../widgets/common/app_bottom_navigation_bar.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> with WidgetsBindingObserver {
  final RefreshController _refreshController =
      RefreshController(initialRefresh: false);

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final ProductListViewModel viewModel = Get.find<ProductListViewModel>();
      viewModel.refreshBackground();
    }
  }

  @override
  void dispose() {
    _refreshController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _onRefresh() async {
    final ProductListViewModel viewModel = Get.find<ProductListViewModel>();
    viewModel.refreshData();
    await Future.delayed(const Duration(milliseconds: 500));
    _refreshController.refreshCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final ProductListViewModel viewModel = Get.find<ProductListViewModel>();
    
    // 每次页面显示时后台刷新数据
    WidgetsBinding.instance.addPostFrameCallback((_) {
      viewModel.refreshBackground();
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('我的商品'),
      ),
      body: SafeArea(
        child: Obx(
          () => viewModel.isLoading.value
              ? const Center(child: CircularProgressIndicator())
              : viewModel.products.isEmpty
                  ? const Center(
                      child: Text('暂无商品',
                          style: TextStyle(color: Color(0xFF999999))))
                  : SmartRefresher(
                      controller: _refreshController,
                      onRefresh: _onRefresh,
                      child: ListView.builder(
                      padding: EdgeInsets.all(16.w),
                      itemCount: viewModel.products.length,
                      itemBuilder: (context, index) {
                        var item = viewModel.products[index];
                        return GestureDetector(
                          onTap: () =>
                              context.push('/product/${item['ID']}', extra: item),
                          child: Container(
                            margin: EdgeInsets.only(bottom: 16.h),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12.r),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: double.infinity,
                                  height: 200.h,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF0F0F0),
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(12.r),
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(12.r),
                                    ),
                                    child: item['DisplayImageURL'] != null &&
                                            item['DisplayImageURL'].isNotEmpty
                                        ? Image.network(
                                            item['DisplayImageURL'],
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                              return const Center(
                                                child: Icon(Icons.image,
                                                    size: 80,
                                                    color: Color(0xFFCCCCCC)),
                                              );
                                            },
                                          )
                                        : const Center(
                                            child: Icon(Icons.image,
                                                size: 80,
                                                color: Color(0xFFCCCCCC)),
                                          ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.all(16.w),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['Title'] ?? '',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF333333),
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: 12.h),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            '¥${(item['Price'] ?? 0) / 100}',
                                            style: TextStyle(
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold,
                                              color: AppTheme.primaryBlue,
                                            ),
                                          ),
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 12.w,
                                                vertical: 6.h),
                                            decoration: BoxDecoration(
                                              color: (_getStatusColor(
                                                      item['Status'] ?? 0))
                                                  .withOpacity(0.12),
                                              borderRadius:
                                                  BorderRadius.circular(6.r),
                                            ),
                                            child: Text(
                                              _getStatusText(
                                                  item['Status'] ?? 0),
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: _getStatusColor(
                                                    item['Status'] ?? 0),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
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
      ),
      bottomNavigationBar: AppBottomNavigationBar(currentIndex: 1),
    );
  }
}
