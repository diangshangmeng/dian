import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../services/api_provider.dart';
import '../utils/storage.dart';
import '../utils/theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final RefreshController _refreshController =
      RefreshController(initialRefresh: false);

  List<Map<String, dynamic>> _products = [];
  bool _isLoading = true;
  String _userCity = '';
  int _currentPage = 1;
  int _total = 0;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
    }

    if (!_hasMore && !refresh) return;

    try {
      var userInfo = StorageUtil.getUserInfo();
      if (userInfo != null) {
        setState(() {
          _userCity = userInfo['city'] ?? '';
        });
      }

      var response = await ApiProvider.getProductList(
        page: _currentPage,
        pageSize: 20,
      );
      var data = response.data['data'];

      setState(() {
        if (refresh) {
          _products = List<Map<String, dynamic>>.from(data['list'] ?? []);
        } else {
          _products.addAll(List<Map<String, dynamic>>.from(data['list'] ?? []));
        }
        _total = data['total'] ?? 0;
        _hasMore = _products.length < _total;
        _currentPage++;
        _isLoading = false;
      });
    } catch (e) {
      BotToast.showText(text: '加载失败');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onRefresh() async {
    await _loadData(refresh: true);
    _refreshController.refreshCompleted();
  }

  void _onLoading() async {
    if (_hasMore) {
      await _loadData();
    }
    _refreshController.loadComplete();
  }

  void _goToProductDetail(String productId) {
    context.push('/product/detail?id=$productId');
  }

  String _formatPrice(int price) {
    return '¥${(price / 100).toStringAsFixed(2)}';
  }

  String _getDisplayImageUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    const baseUrl = 'http://192.168.1.15:8080';
    return url.startsWith('http') ? url : '$baseUrl$url';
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
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text(
          '交易大厅',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Container(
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
                  '${_userCity.isEmpty ? '昆明市' : _userCity}交易区',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading && _products.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : SmartRefresher(
                controller: _refreshController,
                onRefresh: _onRefresh,
                onLoading: _onLoading,
                enablePullUp: _hasMore,
                child: _products.isEmpty
                    ? const Center(
                        child: Text('暂无商品',
                            style: TextStyle(color: AppTheme.textTertiary)),
                      )
                    : GridView.builder(
                        padding: EdgeInsets.all(16.w),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12.w,
                          mainAxisSpacing: 12.h,
                          childAspectRatio: 0.65,
                        ),
                        itemCount: _products.length,
                        itemBuilder: (context, index) {
                          var item = _products[index];
                          String displayImageUrl =
                              _getDisplayImageUrl(item['DisplayImageURL']);
                          int status = item['Status'] ?? 0;

                          return GestureDetector(
                            onTap: () {
                              if (status == 1) {
                                _goToProductDetail(item['ID'].toString());
                              } else {
                                BotToast.showText(text: '该商品当前不可购买');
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
                                          errorBuilder:
                                              (context, error, stackTrace) {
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
                                            Colors.black.withValues(alpha: 0.7),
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
                                            Colors.black.withValues(alpha: 0.6),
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
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home, size: 24),
            label: '首页',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.card_giftcard, size: 24),
            label: '商品',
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
              context.go('/product/list');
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
