import 'package:get/get.dart';
import '../repositories/product_repository.dart';

class ProductDetailViewModel extends GetxController {
  final ProductRepository _productRepository = ProductRepository();

  var productDetail = <String, dynamic>{}.obs;
  var isLoading = true.obs;
  var errorMessage = ''.obs;

  Future<void> getProductDetail(int productId) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      var response = await _productRepository.getMyProductDetail(productId);
      productDetail.assignAll(response);
    } catch (e) {
      errorMessage.value = '加载商品详情失败: $e';
      print(errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> publishProduct(int productId) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      await _productRepository.publishProduct(productId);
      await refresh();
      return true;
    } catch (e) {
      errorMessage.value = '上架商品失败: $e';
      print(errorMessage.value);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refresh() async {
    if (productDetail.isNotEmpty && productDetail['id'] != null) {
      await getProductDetail(productDetail['id']);
    }
  }
}
