import '../services/api_provider.dart';
import '../utils/cache_manager.dart';

class OrderRepository {
  static const String _buyOrdersCacheKey = 'buy_orders';
  static const String _sellOrdersCacheKey = 'sell_orders';
  static const String _orderDetailCacheKeyPrefix = 'order_detail_';

  Future<Map<String, dynamic>> createOrder(int productId) async {
    var response = await ApiProvider.createOrder(productId);
    return response.data['data'];
  }

  Future<Map<String, dynamic>> getOrderStatus(int productId) async {
    var response = await ApiProvider.getOrderStatus(productId);
    return response.data['data'];
  }

  Future<Map<String, dynamic>> getOrderDetail(String orderNo, {bool forceRefresh = false}) async {
    String cacheKey = '$_orderDetailCacheKeyPrefix$orderNo';
    
    if (!forceRefresh) {
      var cachedData = await CacheManager.get(cacheKey);
      if (cachedData != null) {
        return cachedData;
      }
    }

    var response = await ApiProvider.getOrderDetail(orderNo);
    var data = response.data['data'];
    
    await CacheManager.set(cacheKey, data);
    
    return data;
  }

  Future<Map<String, dynamic>> getMyBuyOrders({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      var cachedData = await CacheManager.get(_buyOrdersCacheKey);
      if (cachedData != null) {
        return cachedData;
      }
    }

    var response = await ApiProvider.getMyBuyOrders();
    var data = response.data['data'];
    
    await CacheManager.set(_buyOrdersCacheKey, data);
    
    return data;
  }

  Future<Map<String, dynamic>> getMySellOrders({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      var cachedData = await CacheManager.get(_sellOrdersCacheKey);
      if (cachedData != null) {
        return cachedData;
      }
    }

    var response = await ApiProvider.getMySellOrders();
    var data = response.data['data'];
    
    await CacheManager.set(_sellOrdersCacheKey, data);
    
    return data;
  }

  Future<void> uploadVoucher(Map<String, dynamic> data) async {
    await ApiProvider.uploadVoucher(data);
    String orderNo = data['order_no']?.toString() ?? '';
    if (orderNo.isNotEmpty) {
      await CacheManager.remove('$_orderDetailCacheKeyPrefix$orderNo');
    }
  }

  Future<void> confirmOrder(String orderNo) async {
    await ApiProvider.confirmOrder(orderNo);
    await CacheManager.remove('$_orderDetailCacheKeyPrefix$orderNo');
    await CacheManager.remove(_buyOrdersCacheKey);
    await CacheManager.remove(_sellOrdersCacheKey);
  }

  Future<void> sellerCancelOrder(String orderNo) async {
    await ApiProvider.sellerCancelOrder(orderNo);
    await CacheManager.remove('$_orderDetailCacheKeyPrefix$orderNo');
    await CacheManager.remove(_sellOrdersCacheKey);
  }

  Future<void> clearOrderCache() async {
    await CacheManager.remove(_buyOrdersCacheKey);
    await CacheManager.remove(_sellOrdersCacheKey);
  }
}
