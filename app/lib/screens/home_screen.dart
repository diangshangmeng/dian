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
        return '可售卖';
      case 1:
        return '已挂单';
      case 2:
        return '交易中';
      default:
        return '';
    }
  }

  Color _getStatusColor(int status) {
    switch (status) {
      case 0:
        return Colors.green;
      case 1:
        return Colors.orange;
      case 2:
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
                          childAspectRatio: 0.75,
                        ),
                        itemCount: _products.length,
                        itemBuilder: (context, index) {
                          var item = _products[index];
                          String displayImageUrl = _getDisplayImageUrl(item['DisplayImageURL']);
                          int status = item['Status'] ?? 0;
                          
                          return GestureDetector(
                            onTap: () {
                              if (status == 0) {
                                _goToProductDetail(item['ID'].toString());
                              } else {
                                BotToast.showText(text: '该商品当前不可购买');
                              }
                            },
                            child: Container(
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
                                  Expanded(
                                    flex: 3,
                                    child: Container(
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade200,
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(16.r),
                                          topRight: Radius.circular(16.r),
                                        ),
                                      ),
                                      child: Stack(
                                        children: [
                                          displayImageUrl.isNotEmpty
                                              ? ClipRRect(
                                                  borderRadius: BorderRadius.only(
                                                    topLeft: Radius.circular(16.r),
                                                    topRight: Radius.circular(16.r),
                                                  ),
                                                  child: Image.network(
                                                    displayImageUrl,
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (context, error, stackTrace) {
                                                      return Center(
                                                        child: Icon(
                                                          Icons.image,
                                                          size: 40.sp,
                                                          color: Colors.grey,
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                )
                                              : Center(
                                                  child: Icon(
                                                    Icons.image,
                                                    size: 40.sp,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                          Positioned(
                                            top: 8.w,
                                            right: 8.w,
                                            child: Container(
                                              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                              decoration: BoxDecoration(
                                                color: _getStatusColor(status),
                                                borderRadius: BorderRadius.circular(12.r),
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
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Padding(
                                      padding: EdgeInsets.all(12.w),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            item['Title'] ?? '',
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w600,
                                              color: AppTheme.textPrimary,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            _formatPrice(item['Price'] ?? 0),
                                            style: TextStyle(
                                              fontSize: 18.sp,
                                              fontWeight: FontWeight.bold,
                                              color: AppTheme.error,
                                            ),
                                          ),
                                        ],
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
