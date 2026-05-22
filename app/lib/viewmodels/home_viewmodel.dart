import 'package:get/get.dart';
import '../config/env.dart';
import '../repositories/product_repository.dart';
import '../utils/storage.dart';

class HomeViewModel extends GetxController {
  final ProductRepository _productRepository = ProductRepository();
  
  var products = <Map<String, dynamic>>[].obs;
  var isLoading = true.obs;
  var userCity = ''.obs;
  var hasMore = true.obs;
  var currentPage = 1;
  var total = 0;

  @override
  void onInit() {
    super.onInit();
    // 首次加载强制从API获取数据
    loadData(forceRefresh: true);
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

  Future<void> loadData({bool refresh = false, bool forceRefresh = false}) async {
    if (refresh) {
      currentPage = 1;
      hasMore.value = true;
    }

    if (!hasMore.value && !refresh) return;

    try {
      var userInfo = StorageUtil.getUserInfo();
      if (userInfo != null) {
        userCity.value = userInfo['city'] ?? '';
      }

      var response = await _productRepository.getProductList(
        page: currentPage,
        pageSize: 20,
        forceRefresh: forceRefresh,
      );

      var listData = response['list'];
      var list = _convertToList(listData);
      total = (response['total'] ?? 0) as int;

      if (refresh) {
        products.value = list;
      } else {
        products.addAll(list);
      }

      hasMore.value = products.length < total;
      currentPage++;
      isLoading.value = false;
    } catch (e) {
      print('加载商品列表失败: $e');
      isLoading.value = false;
    }
  }

  void refreshData() {
    isLoading.value = true;
    loadData(refresh: true, forceRefresh: true);
  }

  void loadMore() {
    if (hasMore.value) {
      loadData();
    }
  }

  Future<void> refreshBackground() async {
    try {
      var userInfo = StorageUtil.getUserInfo();
      if (userInfo != null) {
        userCity.value = userInfo['city'] ?? '';
      }

      var response = await _productRepository.getProductList(
        page: 1,
        pageSize: 20,
        forceRefresh: true,
      );

      var listData = response['list'];
      var list = _convertToList(listData);
      total = (response['total'] ?? 0) as int;

      var oldDataJson = products.toString();
      var newDataJson = list.toString();

      if (oldDataJson != newDataJson) {
        products.value = list;
      }

      hasMore.value = products.length < total;
      currentPage = 2;
    } catch (e) {
      print('后台刷新商品列表失败: $e');
    }
  }

  String formatPrice(int price) {
    return '¥${(price / 100).toStringAsFixed(2)}';
  }

  String getDisplayImageUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    if (url.startsWith('http')) return url;
    return '${Env.apiBaseUrl}$url';
  }
}
