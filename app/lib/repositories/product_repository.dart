import '../services/api_provider.dart';
import '../utils/cache_manager.dart';

class ProductRepository {
  static const String _productListCacheKey = 'product_list';
  static const String _productDetailCacheKeyPrefix = 'product_detail_';

  Future<dynamic> getProductList({int page = 1, int pageSize = 20, bool forceRefresh = false}) async {
    String cacheKey = '${_productListCacheKey}_${page}_${pageSize}';
    
    // 如果强制刷新，先清除缓存
    if (forceRefresh) {
      await CacheManager.remove(cacheKey);
    }
    
    var cachedData = await CacheManager.get(cacheKey);
    if (cachedData != null) {
      return cachedData;
    }

    var response = await ApiProvider.getProductList(page: page, pageSize: pageSize);
    var data = response.data['data'];
    
    await CacheManager.set(cacheKey, data);
    
    return data;
  }

  Future<dynamic> getProductDetail(int id, {bool forceRefresh = false}) async {
    String cacheKey = '$_productDetailCacheKeyPrefix$id';
    
    if (forceRefresh) {
      await CacheManager.remove(cacheKey);
    }
    
    var cachedData = await CacheManager.get(cacheKey);
    if (cachedData != null) {
      return cachedData;
    }

    var response = await ApiProvider.getProductDetail(id);
    var data = response.data['data'];
    
    await CacheManager.set(cacheKey, data);
    
    return data;
  }

  Future<dynamic> getMyProducts({int page = 1, int pageSize = 20, bool forceRefresh = false}) async {
    String cacheKey = 'my_products_${page}_${pageSize}';
    
    if (forceRefresh) {
      await CacheManager.remove(cacheKey);
    }
    
    var cachedData = await CacheManager.get(cacheKey);
    if (cachedData != null) {
      return cachedData;
    }

    var response = await ApiProvider.getMyProductsV2(page: page, pageSize: pageSize);
    var data = response.data['data'];
    
    await CacheManager.set(cacheKey, data);
    
    return data;
  }

  Future<dynamic> getMyProductDetail(int id, {bool forceRefresh = false}) async {
    String cacheKey = 'my_product_detail_$id';
    
    if (forceRefresh) {
      await CacheManager.remove(cacheKey);
    }
    
    var cachedData = await CacheManager.get(cacheKey);
    if (cachedData != null) {
      return cachedData;
    }

    var response = await ApiProvider.getMyProductDetail(id);
    var data = response.data['data'];
    
    await CacheManager.set(cacheKey, data);
    
    return data;
  }

  Future<dynamic> addProduct(Map<String, dynamic> data) async {
    var response = await ApiProvider.addProduct(data);
    await CacheManager.remove('my_products_1_20');
    return response.data['data'];
  }

  Future<void> publishProduct(int productId) async {
    await ApiProvider.publishProduct(productId);
    await CacheManager.remove('my_product_detail_$productId');
    await CacheManager.remove('my_products_1_20');
  }

  Future<void> clearProductCache() async {
    await CacheManager.remove(_productListCacheKey);
  }
  
  Future<void> clearAllCache() async {
    await CacheManager.clear();
  }
}
