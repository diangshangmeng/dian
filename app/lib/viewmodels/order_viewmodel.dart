import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../repositories/order_repository.dart';

class OrderViewModel extends GetxController {
  final OrderRepository _orderRepository = OrderRepository();
  
  var buyOrders = <Map<String, dynamic>>[].obs;
  var sellOrders = <Map<String, dynamic>>[].obs;
  var selectedTab = 0.obs;
  var isLoading = true.obs;
  
  var orderDetails = <String, Map<String, dynamic>>{}.obs;
  var isDetailLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    debugPrint('OrderViewModel.onInit()');
    loadOrders(forceRefresh: true);
  }

  List<Map<String, dynamic>> _convertToList(dynamic data) {
    if (data == null) return [];
    if (data is List) {
      return data.map((item) {
        if (item is Map<String, dynamic>) return item;
        if (item is Map) return Map<String, dynamic>.from(item);
        return <String, dynamic>{};
      }).toList();
    }
    return [];
  }

  Future<void> loadOrders({bool refresh = false, bool forceRefresh = false}) async {
    isLoading.value = true;

    try {
      debugPrint('====================');
      debugPrint('加载订单数据...');
      
      var buyResponse = await _orderRepository.getMyBuyOrders(forceRefresh: forceRefresh);
      var sellResponse = await _orderRepository.getMySellOrders(forceRefresh: forceRefresh);
      
      debugPrint('购买订单响应: $buyResponse');
      debugPrint('卖出订单响应: $sellResponse');

      // 解析购买订单
      dynamic buyOrdersData;
      if (buyResponse is Map<String, dynamic> && buyResponse.containsKey('orders')) {
        buyOrdersData = buyResponse['orders'];
      } else if (buyResponse is Map<String, dynamic> && buyResponse.containsKey('list')) {
        buyOrdersData = buyResponse['list'];
      } else if (buyResponse is List) {
        buyOrdersData = buyResponse;
      }
      
      // 解析卖出订单
      dynamic sellOrdersData;
      if (sellResponse is Map<String, dynamic> && sellResponse.containsKey('orders')) {
        sellOrdersData = sellResponse['orders'];
      } else if (sellResponse is Map<String, dynamic> && sellResponse.containsKey('list')) {
        sellOrdersData = sellResponse['list'];
      } else if (sellResponse is List) {
        sellOrdersData = sellResponse;
      }

      var buyList = _convertToList(buyOrdersData);
      var sellList = _convertToList(sellOrdersData);
      
      if (buyList.isNotEmpty) {
        debugPrint('购买订单第一条数据: ${buyList[0]}');
        debugPrint('购买订单第一条keys: ${buyList[0].keys.toList()}');
      }
      if (sellList.isNotEmpty) {
        debugPrint('卖出订单第一条数据: ${sellList[0]}');
        debugPrint('卖出订单第一条keys: ${sellList[0].keys.toList()}');
      }
      
      debugPrint('购买订单数量: ${buyList.length}');
      debugPrint('卖出订单数量: ${sellList.length}');
      debugPrint('====================');
      
      buyOrders.value = buyList;
      sellOrders.value = sellList;
      isLoading.value = false;
    } catch (e) {
      debugPrint('加载订单异常: $e');
      isLoading.value = false;
    }
  }

  void refreshData() {
    loadOrders(refresh: true, forceRefresh: true);
  }

  Future<void> refreshBackground() async {
    try {
      var buyResponse = await _orderRepository.getMyBuyOrders(forceRefresh: true);
      var sellResponse = await _orderRepository.getMySellOrders(forceRefresh: true);

      // 解析购买订单
      dynamic buyOrdersData;
      if (buyResponse is Map<String, dynamic> && buyResponse.containsKey('orders')) {
        buyOrdersData = buyResponse['orders'];
      } else if (buyResponse is Map<String, dynamic> && buyResponse.containsKey('list')) {
        buyOrdersData = buyResponse['list'];
      } else if (buyResponse is List) {
        buyOrdersData = buyResponse;
      }
      
      // 解析卖出订单
      dynamic sellOrdersData;
      if (sellResponse is Map<String, dynamic> && sellResponse.containsKey('orders')) {
        sellOrdersData = sellResponse['orders'];
      } else if (sellResponse is Map<String, dynamic> && sellResponse.containsKey('list')) {
        sellOrdersData = sellResponse['list'];
      } else if (sellResponse is List) {
        sellOrdersData = sellResponse;
      }
      
      var newBuyOrders = _convertToList(buyOrdersData);
      var newSellOrders = _convertToList(sellOrdersData);

      var oldBuyDataJson = buyOrders.toString();
      var newBuyDataJson = newBuyOrders.toString();
      var oldSellDataJson = sellOrders.toString();
      var newSellDataJson = newSellOrders.toString();

      if (oldBuyDataJson != newBuyDataJson) {
        buyOrders.value = newBuyOrders;
      }
      if (oldSellDataJson != newSellDataJson) {
        sellOrders.value = newSellOrders;
      }
    } catch (e) {
      debugPrint('后台刷新订单失败: $e');
    }
  }

  Future<Map<String, dynamic>?> getOrderDetail(String orderNo, {bool forceRefresh = false}) async {
    if (!forceRefresh && orderDetails.containsKey(orderNo)) {
      return orderDetails[orderNo];
    }

    isDetailLoading.value = true;
    try {
      var response = await _orderRepository.getOrderDetail(orderNo, forceRefresh: forceRefresh);
      orderDetails[orderNo] = response;
      return response;
    } catch (e) {
      debugPrint('加载订单详情失败: $e');
      return null;
    } finally {
      isDetailLoading.value = false;
    }
  }

  Future<bool> confirmOrder(String orderNo) async {
    try {
      await _orderRepository.confirmOrder(orderNo);
      updateOrderStatus(orderNo, 2);
      _updateOrderDetailStatus(orderNo, 2);
      await loadOrders(forceRefresh: true);
      return true;
    } catch (e) {
      debugPrint('确认订单失败: $e');
      return false;
    }
  }

  Future<bool> cancelOrder(String orderNo) async {
    try {
      await _orderRepository.sellerCancelOrder(orderNo);
      updateOrderStatus(orderNo, 3);
      _updateOrderDetailStatus(orderNo, 3);
      await loadOrders(forceRefresh: true);
      return true;
    } catch (e) {
      debugPrint('取消订单失败: $e');
      return false;
    }
  }

  void refreshOrders() {
    loadOrders(forceRefresh: true);
  }

  void switchTab(int index) {
    selectedTab.value = index;
  }

  void updateOrderStatus(String orderNo, int newStatus) {
    _updateOrderStatusInList(buyOrders, orderNo, newStatus);
    _updateOrderStatusInList(sellOrders, orderNo, newStatus);
  }

  void _updateOrderStatusInList(RxList<Map<String, dynamic>> list, String orderNo, int newStatus) {
    int index = list.indexWhere((order) => order['order_no'] == orderNo);
    if (index != -1) {
      Map<String, dynamic> updatedOrder = Map.from(list[index]);
      updatedOrder['status'] = newStatus;
      list[index] = updatedOrder;
    }
  }

  void _updateOrderDetailStatus(String orderNo, int newStatus) {
    if (orderDetails.containsKey(orderNo)) {
      Map<String, dynamic> updatedDetail = Map.from(orderDetails[orderNo]!);
      updatedDetail['status'] = newStatus;
      orderDetails[orderNo] = updatedDetail;
    }
  }

  void clearOrderDetail(String orderNo) {
    orderDetails.remove(orderNo);
  }

  void clearAllCache() {
    orderDetails.clear();
    _orderRepository.clearOrderCache();
  }

  List<Map<String, dynamic>> getAllOrders() {
    return [...buyOrders, ...sellOrders];
  }

  List<Map<String, dynamic>> getFilteredOrders(int tabIndex) {
    List<Map<String, dynamic>> allOrders = getAllOrders();
    
    switch (tabIndex) {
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
}
