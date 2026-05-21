import 'package:get/get.dart';
import '../repositories/order_repository.dart';

class OrderViewModel extends GetxController {
  final OrderRepository _orderRepository = OrderRepository();
  
  var buyOrders = <Map<String, dynamic>>[].obs;
  var sellOrders = <Map<String, dynamic>>[].obs;
  var selectedTab = 0.obs;
  var isLoading = true.obs;
  var isRefreshing = false.obs;
  
  var orderDetails = <String, Map<String, dynamic>>{}.obs;
  var isDetailLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadOrders();
  }

  Future<void> loadOrders({bool forceRefresh = false}) async {
    if (forceRefresh) {
      isRefreshing.value = true;
    } else if (isLoading.value) {
      return;
    }

    isLoading.value = true;

    try {
      await Future.wait([
        _loadBuyOrders(forceRefresh),
        _loadSellOrders(forceRefresh),
      ]);
    } catch (e) {
      print('加载订单失败: $e');
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  Future<void> _loadBuyOrders(bool forceRefresh) async {
    try {
      var response = await _orderRepository.getMyBuyOrders(forceRefresh: forceRefresh);
      buyOrders.value = List<Map<String, dynamic>>.from(response['list'] ?? []);
    } catch (e) {
      print('加载购买订单失败: $e');
    }
  }

  Future<void> _loadSellOrders(bool forceRefresh) async {
    try {
      var response = await _orderRepository.getMySellOrders(forceRefresh: forceRefresh);
      sellOrders.value = List<Map<String, dynamic>>.from(response['list'] ?? []);
    } catch (e) {
      print('加载出售订单失败: $e');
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
      print('加载订单详情失败: $e');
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
      print('确认订单失败: $e');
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
      print('取消订单失败: $e');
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
