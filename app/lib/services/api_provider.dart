import 'package:dio/dio.dart';

import './api_service.dart';
import './mock_api_service.dart';

enum ApiMode {
  real,
  mock,
}

class ApiProvider {
  static ApiMode _mode = ApiMode.real;

  static void setMode(ApiMode mode) {
    _mode = mode;
  }

  static ApiMode get mode => _mode;

  static Future<Response> sendCode(String phone) async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.sendCode(phone);
    }
    ApiService api = await ApiService().init();
    return await api.sendCode(phone);
  }

  static Future<Response> register(String phone, String password) async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.register(phone, password);
    }
    ApiService api = await ApiService().init();
    return await api.register(phone, password);
  }

  static Future<Response> login(String phone, String password) async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.login(phone, password);
    }
    ApiService api = await ApiService().init();
    return await api.login(phone, password);
  }

  static Future<Response> getAuthStatus() async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.getAuthStatus();
    }
    ApiService api = await ApiService().init();
    return await api.getAuthStatus();
  }

  static Future<Response> submitAuth(Map<String, dynamic> data) async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.submitAuth(data);
    }
    ApiService api = await ApiService().init();
    return await api.submitAuth(data);
  }

  static Future<Response> getProductList({int page = 1, int pageSize = 20}) async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.getProductList(page: page, pageSize: pageSize);
    }
    ApiService api = await ApiService().init();
    return await api.getProductList(page: page, pageSize: pageSize);
  }

  static Future<Response> getProductDetail(int id) async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.getProductDetail(id);
    }
    ApiService api = await ApiService().init();
    return await api.getProductDetail(id);
  }

  static Future<Response> addCoupon(Map<String, dynamic> data) async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.addCoupon(data);
    }
    ApiService api = await ApiService().init();
    return await api.addCoupon(data);
  }

  static Future<Response> getMyCoupons() async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.getMyCoupons();
    }
    ApiService api = await ApiService().init();
    return await api.getMyCoupons();
  }

  static Future<Response> createListing(Map<String, dynamic> data) async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.createListing(data);
    }
    ApiService api = await ApiService().init();
    return await api.createListing(data);
  }

  static Future<Response> createOrder(Map<String, dynamic> data) async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.createOrder(data);
    }
    ApiService api = await ApiService().init();
    return await api.createOrder(data);
  }

  static Future<Response> getOrderDetail(String orderNo) async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.getOrderDetail(orderNo);
    }
    ApiService api = await ApiService().init();
    return await api.getOrderDetail(orderNo);
  }

  static Future<Response> uploadVoucher(Map<String, dynamic> data) async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.uploadVoucher(data);
    }
    ApiService api = await ApiService().init();
    return await api.uploadVoucher(data);
  }

  static Future<Response> confirmOrder(String orderNo) async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.confirmOrder(orderNo);
    }
    ApiService api = await ApiService().init();
    return await api.confirmOrder(orderNo);
  }

  static Future<Response> getMyBuyOrders() async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.getMyBuyOrders();
    }
    ApiService api = await ApiService().init();
    return await api.getMyBuyOrders();
  }

  static Future<Response> getMySellOrders() async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.getMySellOrders();
    }
    ApiService api = await ApiService().init();
    return await api.getMySellOrders();
  }

  static Future<Response> uploadImage(String filePath) async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.uploadImage(filePath);
    }
    ApiService api = await ApiService().init();
    return await api.uploadImage(filePath);
  }

  static Future<Response> uploadAuthImage(String filePath, String imageType) async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.uploadAuthImage(filePath, imageType);
    }
    ApiService api = await ApiService().init();
    return await api.uploadAuthImage(filePath, imageType);
  }

  static Future<Response> uploadOrderImage(String filePath, String orderNo) async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.uploadOrderImage(filePath, orderNo);
    }
    ApiService api = await ApiService().init();
    return await api.uploadOrderImage(filePath, orderNo);
  }

  static Future<Response> addProduct(Map<String, dynamic> data) async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.addProduct(data);
    }
    ApiService api = await ApiService().init();
    return await api.addProduct(data);
  }

  static Future<Response> getMyProducts() async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.getMyProducts();
    }
    ApiService api = await ApiService().init();
    return await api.getMyProducts();
  }

  static Future<Response> createProductListing(Map<String, dynamic> data) async {
    if (_mode == ApiMode.mock) {
      return await MockApiService.createProductListing(data);
    }
    ApiService api = await ApiService().init();
    return await api.createProductListing(data);
  }
}
