import 'package:dio/dio.dart';

import './api_service.dart';

class ApiProvider {
  static Future<Response> sendCode(String phone) async {
    ApiService api = await ApiService().init();
    return await api.sendCode(phone);
  }

  static Future<Response> register(String phone, String password) async {
    ApiService api = await ApiService().init();
    return await api.register(phone, password);
  }

  static Future<Response> login(String phone, String password) async {
    ApiService api = await ApiService().init();
    return await api.login(phone, password);
  }

  static Future<Response> getAuthStatus() async {
    ApiService api = await ApiService().init();
    return await api.getAuthStatus();
  }

  static Future<Response> submitAuth(Map<String, dynamic> data) async {
    ApiService api = await ApiService().init();
    return await api.submitAuth(data);
  }

  static Future<Response> getProductList({int page = 1, int pageSize = 20}) async {
    ApiService api = await ApiService().init();
    return await api.getProductList(page: page, pageSize: pageSize);
  }

  static Future<Response> getProductDetail(int id) async {
    ApiService api = await ApiService().init();
    return await api.getProductDetail(id);
  }

  static Future<Response> addCoupon(Map<String, dynamic> data) async {
    ApiService api = await ApiService().init();
    return await api.addCoupon(data);
  }

  static Future<Response> getMyCoupons() async {
    ApiService api = await ApiService().init();
    return await api.getMyCoupons();
  }

  static Future<Response> createListing(Map<String, dynamic> data) async {
    ApiService api = await ApiService().init();
    return await api.createListing(data);
  }

  static Future<Response> createOrder(int productId) async {
    ApiService api = await ApiService().init();
    return await api.createOrder(productId);
  }

  static Future<Response> getOrderStatus(int productId) async {
    ApiService api = await ApiService().init();
    return await api.getOrderStatus(productId);
  }

  static Future<Response> getOrderDetail(String orderNo) async {
    ApiService api = await ApiService().init();
    return await api.getOrderDetail(orderNo);
  }

  static Future<Response> uploadVoucher(Map<String, dynamic> data) async {
    ApiService api = await ApiService().init();
    return await api.uploadVoucher(data);
  }

  static Future<Response> confirmOrder(String orderNo) async {
    ApiService api = await ApiService().init();
    return await api.confirmOrder(orderNo);
  }

  static Future<Response> sellerCancelOrder(String orderNo) async {
    ApiService api = await ApiService().init();
    return await api.sellerCancelOrder(orderNo);
  }

  static Future<Response> getMyBuyOrders() async {
    ApiService api = await ApiService().init();
    return await api.getMyBuyOrders();
  }

  static Future<Response> getMySellOrders() async {
    ApiService api = await ApiService().init();
    return await api.getMySellOrders();
  }

  static Future<Response> uploadImage(String filePath) async {
    ApiService api = await ApiService().init();
    return await api.uploadImage(filePath);
  }

  static Future<Response> uploadAuthImage(String filePath, String imageType) async {
    ApiService api = await ApiService().init();
    return await api.uploadAuthImage(filePath, imageType);
  }

  static Future<Response> uploadOrderImage(String filePath, String orderNo) async {
    ApiService api = await ApiService().init();
    return await api.uploadOrderImage(filePath, orderNo);
  }

  static Future<Response> addProduct(Map<String, dynamic> data) async {
    ApiService api = await ApiService().init();
    return await api.addProduct(data);
  }

  static Future<Response> getMyProducts() async {
    ApiService api = await ApiService().init();
    return await api.getMyProducts();
  }

  static Future<Response> createProductListing(Map<String, dynamic> data) async {
    ApiService api = await ApiService().init();
    return await api.createProductListing(data);
  }

  // ===== 新添加的方法（不影响原有API）=====
  static Future<Response> getMyProductsV2({int page = 1, int pageSize = 20}) async {
    ApiService api = await ApiService().init();
    return await api.getMyProductsV2(page: page, pageSize: pageSize);
  }

  static Future<Response> getMyProductDetail(int id) async {
    ApiService api = await ApiService().init();
    return await api.getMyProductDetail(id);
  }

  static Future<Response> publishProduct(int productId) async {
    ApiService api = await ApiService().init();
    return await api.publishProduct(productId);
  }
}
