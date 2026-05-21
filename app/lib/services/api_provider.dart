import 'package:dio/dio.dart';

import './api_service.dart';

class ApiProvider {
  static late ApiService _apiService;

  static Future<void> init() async {
    _apiService = await ApiService().init();
  }

  static Future<Response> sendCode(String phone) async {
    return await _apiService.sendCode(phone);
  }

  static Future<Response> register(String phone, String password) async {
    return await _apiService.register(phone, password);
  }

  static Future<Response> login(String phone, String password) async {
    return await _apiService.login(phone, password);
  }

  static Future<Response> getAuthStatus() async {
    return await _apiService.getAuthStatus();
  }

  static Future<Response> submitAuth(Map<String, dynamic> data) async {
    return await _apiService.submitAuth(data);
  }

  static Future<Response> getProductList({int page = 1, int pageSize = 20}) async {
    return await _apiService.getProductList(page: page, pageSize: pageSize);
  }

  static Future<Response> getProductDetail(int id) async {
    return await _apiService.getProductDetail(id);
  }

  static Future<Response> addCoupon(Map<String, dynamic> data) async {
    return await _apiService.addCoupon(data);
  }

  static Future<Response> getMyCoupons() async {
    return await _apiService.getMyCoupons();
  }

  static Future<Response> createListing(Map<String, dynamic> data) async {
    return await _apiService.createListing(data);
  }

  static Future<Response> createOrder(int productId) async {
    return await _apiService.createOrder(productId);
  }

  static Future<Response> getOrderStatus(int productId) async {
    return await _apiService.getOrderStatus(productId);
  }

  static Future<Response> getOrderDetail(String orderNo) async {
    return await _apiService.getOrderDetail(orderNo);
  }

  static Future<Response> uploadVoucher(Map<String, dynamic> data) async {
    return await _apiService.uploadVoucher(data);
  }

  static Future<Response> confirmOrder(String orderNo) async {
    return await _apiService.confirmOrder(orderNo);
  }

  static Future<Response> sellerCancelOrder(String orderNo) async {
    return await _apiService.sellerCancelOrder(orderNo);
  }

  static Future<Response> getMyBuyOrders() async {
    return await _apiService.getMyBuyOrders();
  }

  static Future<Response> getMySellOrders() async {
    return await _apiService.getMySellOrders();
  }

  static Future<Response> uploadImage(String filePath) async {
    return await _apiService.uploadImage(filePath);
  }

  static Future<Response> uploadAuthImage(String filePath, String imageType) async {
    return await _apiService.uploadAuthImage(filePath, imageType);
  }

  static Future<Response> uploadOrderImage(String filePath, String orderNo) async {
    return await _apiService.uploadOrderImage(filePath, orderNo);
  }

  static Future<Response> addProduct(Map<String, dynamic> data) async {
    return await _apiService.addProduct(data);
  }

  static Future<Response> getMyProducts() async {
    return await _apiService.getMyProducts();
  }

  static Future<Response> createProductListing(Map<String, dynamic> data) async {
    return await _apiService.createProductListing(data);
  }

  // ===== 新添加的方法（不影响原有API）=====
  static Future<Response> getMyProductsV2({int page = 1, int pageSize = 20}) async {
    return await _apiService.getMyProductsV2(page: page, pageSize: pageSize);
  }

  static Future<Response> getMyProductDetail(int id) async {
    return await _apiService.getMyProductDetail(id);
  }

  static Future<Response> publishProduct(int productId) async {
    return await _apiService.publishProduct(productId);
  }
}
