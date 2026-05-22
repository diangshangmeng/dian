import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:get/get.dart';

import '../config/env.dart';
import '../utils/theme.dart';
import '../viewmodels/home_viewmodel.dart';
import '../widgets/common/app_bottom_navigation_bar.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final RefreshController _refreshController =
      RefreshController(initialRefresh: false);

  final HomeViewModel _viewModel = Get.find<HomeViewModel>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _viewModel.refreshBackground();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _onRefresh() async {
    _viewModel.refreshData();
    await Future.delayed(const Duration(milliseconds: 500));
    _refreshController.refreshCompleted();
  }

  void _onLoading() async {
    if (_viewModel.hasMore.value) {
      _viewModel.loadMore();
    }
    await Future.delayed(const Duration(milliseconds: 500));
    _refreshController.loadComplete();
  }

  void _goToProductDetail(BuildContext context, String productId, Map<String, dynamic> product) {
    context.push('/product/detail?id=$productId', extra: product);
  }

  String _formatPrice(int price) {
    return '¥${(price / 100).toStringAsFixed(2)}';
  }

  String _getDisplayImageUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    return url.startsWith('http') ? url : '${Env.apiBaseUrl}$url';
  }

  String _getStatusText(int status) {
    switch (status) {
      case 0:
        return '未上架的商品';
      case 1:
        return '热卖中';
      case 2:
        return '等待支付';
      case 4:
        return '等待确认';
      default:
        return '';
    }
  }

  Color _getStatusColor(int status) {
    switch (status) {
      case 0:
        return Colors.grey;
      case 1:
        return Colors.green;
      case 2:
        return Colors.orange;
      case 4:
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.refreshBackground();
    });
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text(
          '交易大厅',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Obx(
            () => Container(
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
                    '${_viewModel.userCity.value.isEmpty ? '昆明市' : _viewModel.userCity.value}交易区',
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(
          () => _viewModel.isLoading.value && _viewModel.products.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : SmartRefresher(
                  controller: _refreshController,
                  onRefresh: _onRefresh,
                  onLoading: _onLoading,
                  enablePullUp: _viewModel.hasMore.value,
                  child: _viewModel.products.isEmpty
                      ? const Center(
                          child: Text('暂无商品',
                              style: TextStyle(color: AppTheme.textTertiary)),
                        )
                      : GridView.builder(
                          padding: EdgeInsets.all(16.w),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12.w,
                            mainAxisSpacing: 12.h,
                            childAspectRatio: 0.65,
                          ),
                          itemCount: _viewModel.products.length,
                          itemBuilder: (context, index) {
                            var item = _viewModel.products[index];
                            String displayImageUrl =
                                _getDisplayImageUrl(item['DisplayImageURL']);
                            int status = item['Status'] ?? 0;

                            return GestureDetector(
                              onTap: () {
                                if (status == 1) {
                                  _goToProductDetail(context, item['ID'].toString(), item);
                                } else {
                                  BotToast.showText(
                                      text: '该商品当前不可购买');
                                }
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16.r),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    displayImageUrl.isNotEmpty
                                        ? Image.network(
                                            displayImageUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error,
                                                stackTrace) {
                                              return Container(
                                                color: Colors.grey.shade200,
                                                child: Center(
                                                  child: Icon(
                                                    Icons.image,
                                                    size: 40.sp,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              );
                                            },
                                          )
                                        : Container(
                                            color: Colors.grey.shade200,
                                            child: Center(
                                              child: Icon(
                                                Icons.image,
                                                size: 40.sp,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ),
                                    Positioned(
                                      bottom: 0,
                                      left: 0,
                                      right: 0,
                                      child: Container(
                                        height: 80,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.transparent,
                                              Colors.black.withValues(
                                                  alpha: 0.7),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 0,
                                      left: 0,
                                      right: 0,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.transparent,
                                              Colors.black.withValues(
                                                  alpha: 0.6),
                                            ],
                                          ),
                                        ),
                                        padding: EdgeInsets.all(12.w),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              item['Title'] ?? '',
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            SizedBox(height: 4.h),
                                            Text(
                                              _formatPrice(item['Price'] ?? 0),
                                              style: TextStyle(
                                                fontSize: 18.sp,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 8.w,
                                      right: 8.w,
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 8.w, vertical: 4.h),
                                        decoration: BoxDecoration(
                                          color: _getStatusColor(status),
                                          borderRadius:
                                              BorderRadius.circular(12.r),
                                        ),
                                        child: Text(
                                          _getStatusText(status),
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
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
      bottomNavigationBar: const AppBottomNavigationBar(currentIndex: 0),
    );
  }
}
