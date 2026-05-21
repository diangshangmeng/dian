import 'package:get/get.dart';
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
    loadData();
  }

  Future<void> loadData({bool refresh = false}) async {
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
      );

      var list = List<Map<String, dynamic>>.from(response['list'] ?? []);
      total = response['total'] ?? 0;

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
    loadData(refresh: true);
  }

  void loadMore() {
    if (hasMore.value) {
      loadData();
    }
  }

  String formatPrice(int price) {
    return '¥${(price / 100).toStringAsFixed(2)}';
  }

  String getDisplayImageUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    if (url.startsWith('http')) return url;
    return '${Get.find<dynamic>().env.apiBaseUrl}$url';
  }
}