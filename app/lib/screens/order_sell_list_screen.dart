import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:bot_toast/bot_toast.dart';

import '../services/api_provider.dart';

class OrderSellListScreen extends StatefulWidget {
  const OrderSellListScreen({super.key});

  @override
  State<OrderSellListScreen> createState() => _OrderSellListScreenState();
}

class _OrderSellListScreenState extends State<OrderSellListScreen> {

  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadOrders();
  }

  void _loadOrders() async {
    setState(() {
      _isLoading = true;
    });

    try {
      var response = await ApiProvider.getMySellOrders();
      var data = response.data['data'];

      setState(() {
        _orders = List<Map<String, dynamic>>.from(data['orders'] ?? []);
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
        return '待审核';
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
        return const Color(0xFFFA8C16);
      case 1:
        return const Color(0xFF1890FF);
      case 2:
        return const Color(0xFF52C41A);
      case 3:
        return const Color(0xFF999999);
      default:
        return const Color(0xFF999999);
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
    BotToast.showLoading();
    try {
      await ApiProvider.confirmOrder(orderNo);
      BotToast.showText(text: '发券成功');
      _loadOrders();
    } catch (e) {
      BotToast.showText(text: '操作失败');
    } finally {
      BotToast.closeAllLoading();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(title: const Text('我的卖出')),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _orders.isEmpty
                ? const Center(child: Text('暂无卖出记录', style: TextStyle(color: Color(0xFF999999))))
                : ListView.builder(
                    padding: EdgeInsets.all(20.w),
                    itemCount: _orders.length,
                    itemBuilder: (context, index) {
                      var item = _orders[index];
                      return Container(
                        margin: EdgeInsets.only(bottom: 12.h),
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                GestureDetector(
                                  onTap: () => _goToDetail(item['order_no']),
                                  child: Text(item['order_no'], style: const TextStyle(fontSize: 14)),
                                ),
                                Text(
                                  _getStatusText(item['status']),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: _getStatusColor(item['status']),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('¥${(item['price'] ?? 0) / 100}',
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF007AFF))),
                                Text(_formatTime(item['created_at']),
                                    style: const TextStyle(fontSize: 12, color: Color(0xFF999999))),
                              ],
                            ),
                            if (item['status'] == 1)
                              Container(
                                margin: EdgeInsets.only(top: 12.h),
                                padding: EdgeInsets.only(top: 12.h),
                                decoration: const BoxDecoration(
                                  border: Border(top: BorderSide(color: Color(0xFFF0F0F0))),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    ElevatedButton(
                                      onPressed: () => _confirmOrder(item['order_no']),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF52C41A),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(6.r),
                                        ),
                                      ),
                                      child: const Text('确认发券', style: TextStyle(color: Colors.white)),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}