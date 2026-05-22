import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../repositories/product_repository.dart';

class ProductListViewModel extends GetxController {
  final ProductRepository _productRepository = ProductRepository();
  
  var products = <Map<String, dynamic>>[].obs;
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadProducts(forceRefresh: true);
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

  Future<void> loadProducts({bool refresh = false, bool forceRefresh = false}) async {
    isLoading.value = true;

    try {
      var response = await _productRepository.getMyProducts(
        forceRefresh: forceRefresh,
      );
      
      debugPrint('====================');
      debugPrint('API响应完整数据:');
      debugPrint('response: $response');

      var listData = response['list'];
      var list = _convertToList(listData);
      
      if (list.isNotEmpty) {
        debugPrint('第一个商品数据: ${list[0]}');
        debugPrint('第一个商品的所有keys: ${list[0].keys.toList()}');
      }
      debugPrint('====================');
      
      products.value = list;
      isLoading.value = false;
    } catch (e) {
      debugPrint('加载商品异常: $e');
      isLoading.value = false;
    }
  }

  void refreshData() {
    loadProducts(refresh: true, forceRefresh: true);
  }

  Future<void> refreshBackground() async {
    try {
      var response = await _productRepository.getMyProducts(
        forceRefresh: true,
      );

      var listData = response['list'];
      var list = _convertToList(listData);

      var oldDataJson = products.toString();
      var newDataJson = list.toString();

      if (oldDataJson != newDataJson) {
        products.value = list;
      }
    } catch (e) {
      debugPrint('后台刷新商品失败: $e');
    }
  }
}
