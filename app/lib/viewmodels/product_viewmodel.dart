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
    loadProducts();
  }

  Future<void> loadProducts({bool refresh = false}) async {
    isLoading.value = true;

    try {
      var response = await _productRepository.getMyProducts();
      
      debugPrint('====================');
      debugPrint('API响应完整数据:');
      debugPrint('response: $response');

      var list = List<Map<String, dynamic>>.from(response['list'] ?? []);
      
      if (list.isNotEmpty) {
        debugPrint('第一个商品数据: ${list[0]}');
        debugPrint('第一个商品的所有keys: ${(list[0] as Map).keys.toList()}');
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
    loadProducts(refresh: true);
  }
}

class ProductDetailViewModel extends GetxController {
  final ProductRepository _productRepository = ProductRepository();
  
  var product = <String, dynamic>{}.obs;
  var isLoading = true.obs;

  Future<void> loadProduct(int productId) async {
    isLoading.value = true;

    try {
      var response = await _productRepository.getProductDetail(productId);
      product.value = response;
      isLoading.value = false;
    } catch (e) {
      print('加载商品详情失败: $e');
      isLoading.value = false;
    }
  }
}