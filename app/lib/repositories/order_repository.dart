import '../services/api_provider.dart';
import '../utils/cache_manager.dart';

class OrderRepository {
  static const String _buyOrdersCacheKey = 'buy_orders';
  static const String _sellOrdersCacheKey = 'sell_orders';
  static const String _orderDetailCacheKeyPrefix = 'order_detail_';
  static const int _cacheExpireSeconds = 604800; // 7天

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
    print('🛒 OrderRepository.getMyBuyOrders: 开始，forceRefresh=$forceRefresh');
    
    if (!forceRefresh) {
      print('🛒 OrderRepository.getMyBuyOrders: 尝试从缓存读取...');
      var cachedData = await CacheManager.get(_buyOrdersCacheKey, expireSeconds: _cacheExpireSeconds);
      if (cachedData != null) {
        print('✅ OrderRepository.getMyBuyOrders: 使用缓存数据！类型=${cachedData.runtimeType}');
        if (cachedData is Map) {
          print('   缓存是Map，keys=${(cachedData as Map).keys.toList()}');
        }
        return cachedData;
      }
    }

    print('🛒 OrderRepository.getMyBuyOrders: 调用API...');
    var response = await ApiProvider.getMyBuyOrders();
    print('🛒 OrderRepository.getMyBuyOrders: API返回原始response: ${response.runtimeType}');
    print('🛒 OrderRepository.getMyBuyOrders: response.data: ${response.data}');
    
    var data = response.data['data'];
    print('🛒 OrderRepository.getMyBuyOrders: 提取到data: ${data.runtimeType}, $data');
    
    await CacheManager.set(_buyOrdersCacheKey, data, expireSeconds: _cacheExpireSeconds);
    
    print('✅ OrderRepository.getMyBuyOrders: 返回数据');
    return data;
  }

  Future<Map<String, dynamic>> getMySellOrders({bool forceRefresh = false}) async {
    print('💰 OrderRepository.getMySellOrders: 开始，forceRefresh=$forceRefresh');
    
    if (!forceRefresh) {
      print('💰 OrderRepository.getMySellOrders: 尝试从缓存读取...');
      var cachedData = await CacheManager.get(_sellOrdersCacheKey, expireSeconds: _cacheExpireSeconds);
      if (cachedData != null) {
        print('✅ OrderRepository.getMySellOrders: 使用缓存数据！类型=${cachedData.runtimeType}');
        if (cachedData is Map) {
          print('   缓存是Map，keys=${(cachedData as Map).keys.toList()}');
        }
        return cachedData;
      }
    }

    print('💰 OrderRepository.getMySellOrders: 调用API...');
    var response = await ApiProvider.getMySellOrders();
    print('💰 OrderRepository.getMySellOrders: API返回原始response: ${response.runtimeType}');
    print('💰 OrderRepository.getMySellOrders: response.data: ${response.data}');
    
    var data = response.data['data'];
    print('💰 OrderRepository.getMySellOrders: 提取到data: ${data.runtimeType}, $data');
    
    await CacheManager.set(_sellOrdersCacheKey, data, expireSeconds: _cacheExpireSeconds);
    
    print('✅ OrderRepository.getMySellOrders: 返回数据');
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
