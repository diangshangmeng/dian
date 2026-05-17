import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:bot_toast/bot_toast.dart';

import '../services/api_provider.dart';
import '../utils/theme.dart';

enum OrderTab { all, pending, reviewing, completed }

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  OrderTab _currentTab = OrderTab.all;
  List<Map<String, dynamic>> _buyOrders = [];
  List<Map<String, dynamic>> _sellOrders = [];
  bool _isLoading = true;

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

      setState(() {
        _buyOrders = List<Map<String, dynamic>>.from(buyResponse.data['data']['list'] ?? []);
        _sellOrders = List<Map<String, dynamic>>.from(sellResponse.data['data']['list'] ?? []);
        _isLoading = false;
      });
    } catch (e) {
      BotToast.showText(text: '加载失败');
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> _getFilteredOrders() {
    List<Map<String, dynamic>> allOrders = [..._buyOrders, ..._sellOrders];
    
    switch (_currentTab) {
      case OrderTab.all:
        return allOrders;
      case OrderTab.pending:
        return allOrders.where((order) => order['status'] == 0).toList();
      case OrderTab.reviewing:
        return allOrders.where((order) => order['status'] == 1).toList();
      case OrderTab.completed:
        return allOrders.where((order) => order['status'] == 2).toList();
    }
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
    context.push('/order/detail?order_no=$orderNo');
  }

  void _confirmOrder(String orderNo) async {
    BotToast.showLoading();
    try {
      await ApiProvider.confirmOrder(orderNo);
      BotToast.showText(text: '确认成功');
      _loadOrders();
    } catch (e) {
      BotToast.showText(text: '操作失败');
    } finally {
      BotToast.closeAllLoading();
    }
  }

  Widget _buildTabBar() {
    return Row(
      children: [
        _buildTab(OrderTab.all, '全部'),
        _buildTab(OrderTab.pending, '未付款'),
        _buildTab(OrderTab.reviewing, '已付款'),
        _buildTab(OrderTab.completed, '已完成'),
      ],
    );
  }

  Widget _buildTab(OrderTab tab, String label) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _currentTab = tab;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          alignment: Alignment.center,
          decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: _currentTab == tab ? AppTheme.primaryBlue : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: _currentTab == tab ? FontWeight.bold : FontWeight.normal,
              color: _currentTab == tab ? AppTheme.primaryBlue : AppTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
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
                    child: _buildTabBar(),
                  ),
                  Expanded(
                    child: filteredOrders.isEmpty
                        ? const Center(
                            child: Text('暂无订单记录', style: TextStyle(color: AppTheme.textTertiary)),
                          )
                        : ListView.builder(
                            padding: EdgeInsets.all(16.w),
                            itemCount: filteredOrders.length,
                            itemBuilder: (context, index) {
                              var item = filteredOrders[index];
                              return GestureDetector(
                                onTap: () => _goToDetail(item['order_no'] ?? ''),
                                child: Container(
                                  margin: EdgeInsets.only(bottom: 12.h),
                                  padding: EdgeInsets.all(16.w),
                                  decoration: BoxDecoration(
                                    color: AppTheme.bgSecondary,
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(item['order_no'] ?? '', style: const TextStyle(fontSize: 14)),
                                          Text(
                                            _getStatusText(item['status'] ?? 0),
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: _getStatusColor(item['status'] ?? 0),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 12.h),
                                      Row(
                                        children: [
                                          Container(
                                            width: 70.w,
                                            height: 70.h,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(8.r),
                                              color: const Color(0xFFE0E0E0),
                                            ),
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(8.r),
                                              child: item['product_image_url'] != null && item['product_image_url'].isNotEmpty
                                                  ? Image.network(
                                                      item['product_image_url'],
                                                      fit: BoxFit.cover,
                                                      errorBuilder: (context, error, stackTrace) {
                                                        return const Icon(Icons.image, color: Color(0xFF999999));
                                                      },
                                                    )
                                                  : const Icon(Icons.image, color: Color(0xFF999999)),
                                            ),
                                          ),
                                          SizedBox(width: 12.w),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  item['product_title'] ?? '',
                                                  style: const TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                                SizedBox(height: 8.h),
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          '原价: ¥${(item['original_price'] ?? 0) / 100}',
                                                          style: TextStyle(
                                                            fontSize: 12,
                                                            color: AppTheme.textTertiary,
                                                            decoration: TextDecoration.lineThrough,
                                                          ),
                                                        ),
                                                        SizedBox(height: 4.h),
                                                        Text(
                                                          '¥${(item['selling_price'] ?? 0) / 100}',
                                                          style: const TextStyle(
                                                            fontSize: 18,
                                                            fontWeight: FontWeight.bold,
                                                            color: AppTheme.primaryBlue,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Text(
                                                      _formatTime(item['created_at'] ?? ''),
                                                      style: const TextStyle(fontSize: 12, color: AppTheme.textTertiary),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (item['status'] == 1)
                                        Container(
                                          margin: EdgeInsets.only(top: 12.h),
                                          padding: EdgeInsets.only(top: 12.h),
                                          decoration: const BoxDecoration(
                                            border: Border(top: BorderSide(color: AppTheme.borderLight)),
                                          ),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.end,
                                            children: [
                                              ElevatedButton(
                                                onPressed: () => _confirmOrder(item['order_no'] ?? ''),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: AppTheme.success,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(6.r),
                                                  ),
                                                ),
                                                child: const Text('确认收款', style: TextStyle(color: Colors.white)),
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
                ],
              ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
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