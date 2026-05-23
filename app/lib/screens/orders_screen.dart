import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../services/api_provider.dart';
import '../utils/theme.dart';
import '../widgets/common/app_bottom_navigation_bar.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final RefreshController _refreshController =
      RefreshController(initialRefresh: false);
  List<Map<String, dynamic>> _buyOrders = [];
  List<Map<String, dynamic>> _sellOrders = [];
  bool _isLoading = true;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  void _loadOrders() async {
    setState(() {
      _isLoading = true;
    });

    try {
      var buyResponse = await ApiProvider.getMyBuyOrders();
      var sellResponse = await ApiProvider.getMySellOrders();

      var buyData = buyResponse.data['data'];
      var sellData = sellResponse.data['data'];

      setState(() {
        _buyOrders = List<Map<String, dynamic>>.from(buyData['orders'] ?? []);
        _sellOrders = List<Map<String, dynamic>>.from(sellData['orders'] ?? []);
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
    _loadOrders();
    await Future.delayed(const Duration(milliseconds: 500));
    _refreshController.refreshCompleted();
  }

  String _getStatusText(int status) {
    switch (status) {
      case 0:
        return '未付款';
      case 1:
        return '已付款待确认';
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
      case 4:
        return AppTheme.textTertiary;
      default:
        return AppTheme.textTertiary;
    }
  }

  String _formatTime(String timeStr) {
    if (timeStr.isEmpty) return '';
    DateTime date = DateTime.parse(timeStr);
    return '${date.month}-${date.day} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _goToDetail(String orderNo) {
    context.push('/order/detail?orderNo=$orderNo');
  }

  void _confirmOrder(String orderNo) async {
    try {
      await ApiProvider.confirmOrder(orderNo);
      BotToast.showText(text: '确认成功');
      _loadOrders();
    } catch (e) {
      BotToast.showText(text: '确认失败');
    }
  }

  List<Map<String, dynamic>> _getFilteredOrders() {
    List<Map<String, dynamic>> allOrders = [..._buyOrders, ..._sellOrders];

    switch (_selectedTab) {
      case 0:
        return allOrders;
      case 1:
        return allOrders.where((order) => order['status'] == 0).toList();
      case 2:
        return allOrders.where((order) => order['status'] == 1).toList();
      case 3:
        return allOrders.where((order) => order['status'] == 2).toList();
      default:
        return allOrders;
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> filteredOrders = _getFilteredOrders();

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(title: const Text('订单管理')),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Container(
                    color: AppTheme.bgSecondary,
                    child: Row(
                      children: [
                        _buildTab(0, '全部'),
                        _buildTab(1, '未付款'),
                        _buildTab(2, '已付款'),
                        _buildTab(3, '已完成'),
                      ],
                    ),
                  ),
                  Expanded(
                    child: filteredOrders.isEmpty
                        ? const Center(
                            child: Text('暂无订单记录',
                                style: TextStyle(color: AppTheme.textTertiary)),
                          )
                        : SmartRefresher(
                            controller: _refreshController,
                            onRefresh: _onRefresh,
                            child: ListView.builder(
                              padding: EdgeInsets.all(16.w),
                              itemCount: filteredOrders.length,
                              itemBuilder: (context, index) {
                                var item = filteredOrders[index];
                                return GestureDetector(
                                  onTap: () =>
                                      _goToDetail(item['order_no'] ?? ''),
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
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.all(16.w),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(item['order_no'] ?? '',
                                                  style: const TextStyle(
                                                      fontSize: 14)),
                                              Text(
                                                _getStatusText(
                                                    item['status'] ?? 0),
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: _getStatusColor(
                                                      item['status'] ?? 0),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Padding(
                                          padding: EdgeInsets.fromLTRB(
                                              16.w, 0, 16.w, 16.h),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 70.w,
                                                height: 70.h,
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.r),
                                                  color:
                                                      const Color(0xFFE0E0E0),
                                                ),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.r),
                                                  child: item['product_image_url'] !=
                                                              null &&
                                                          item['product_image_url']
                                                              .toString()
                                                              .isNotEmpty
                                                      ? Image.network(
                                                          item[
                                                              'product_image_url'],
                                                          fit: BoxFit.cover,
                                                          errorBuilder:
                                                              (context, error,
                                                                  stackTrace) {
                                                            return const Center(
                                                                child: Icon(
                                                                    Icons.image,
                                                                    color: Color(
                                                                        0xFFCCCCCC)));
                                                          },
                                                        )
                                                      : const Center(
                                                          child: Icon(
                                                              Icons.image,
                                                              color: Color(
                                                                  0xFFCCCCCC))),
                                                ),
                                              ),
                                              SizedBox(width: 12.w),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      item['product_title'] ??
                                                          '',
                                                      style: const TextStyle(
                                                        fontSize: 15,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                    SizedBox(height: 8.h),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                          '¥${(item['price'] ?? 0) / 100}',
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 18,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color: AppTheme
                                                                .primaryBlue,
                                                          ),
                                                        ),
                                                        Text(
                                                          _formatTime(item[
                                                                  'created_at'] ??
                                                              ''),
                                                          style: const TextStyle(
                                                              fontSize: 12,
                                                              color: AppTheme
                                                                  .textTertiary),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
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
                ],
              ),
      ),
      bottomNavigationBar: const AppBottomNavigationBar(currentIndex: 2),
    );
  }

  Widget _buildTab(int index, String label) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = index;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: _selectedTab == index
                    ? AppTheme.primaryBlue
                    : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight:
                  _selectedTab == index ? FontWeight.w600 : FontWeight.normal,
              color: _selectedTab == index
                  ? AppTheme.primaryBlue
                  : AppTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
