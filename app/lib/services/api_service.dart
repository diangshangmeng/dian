import 'package:dio/dio.dart';
import 'package:bot_toast/bot_toast.dart';

import '../utils/storage.dart';
import '../config/env.dart';

class ApiService {
  late Dio _dio;
  bool _isInitialized = false;
  
  static final ApiService _instance = ApiService._internal();
  
  factory ApiService() {
    return _instance;
  }
  
  ApiService._internal();

  Future<ApiService> init() async {
    if (_isInitialized) {
      return this;
    }
    
    _dio = Dio(BaseOptions(
      baseUrl: Env.apiBaseUrl,
      connectTimeout: Env.connectTimeout,
      receiveTimeout: Env.receiveTimeout,
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        String? token = StorageUtil.getToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        // FormData会自动设置Content-Type，不要强制设置application/json
        if (options.data is! FormData) {
          options.headers['Content-Type'] = 'application/json';
        }
        handler.next(options);
      },
      onResponse: (response, handler) {
        if (response.data is Map<String, dynamic>) {
          final code = response.data['code'] ?? 0;
          final message = response.data['message'] ?? '';

          if (code != 0) {
            handler.reject(
              DioException(
                requestOptions: response.requestOptions,
                response: response,
                error: message,
                type: DioExceptionType.badResponse,
              ),
            );
            return;
          }
        }
        handler.next(response);
      },
      onError: (error, handler) {
        _handleError(error);
        handler.next(error);
      },
    ));
    
    _isInitialized = true;

    return this;
  }

  void _handleError(DioException error) {
    String message;

    if (error.response?.data is Map<String, dynamic>) {
      final data = error.response!.data as Map<String, dynamic>;
      message = data['message'] ?? data['msg'] ?? '请求失败';
    } else {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          message = '网络连接超时，请检查网络';
          break;
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          if (statusCode == 401) {
            message = '登录已过期，请重新登录';
            StorageUtil.clearAll();
          } else if (statusCode == 400) {
            message = error.response?.data?['message'] ?? '请求参数错误';
          } else if (statusCode == 429) {
            message = '请求过于频繁，请稍后再试';
          } else if (statusCode == 500) {
            message = '服务器错误，请稍后再试';
          } else {
            message = error.response?.data?['message'] ?? '请求失败';
          }
          break;
        case DioExceptionType.cancel:
          message = '请求已取消';
          break;
        case DioExceptionType.unknown:
          message = '网络连接失败，请检查网络';
          break;
        case DioExceptionType.badCertificate:
          message = '证书验证失败';
          break;
        case DioExceptionType.connectionError:
          message = '网络连接失败';
          break;
      }
    }

    BotToast.showText(text: message);
  }

  Future<Response> sendCode(String phone) async {
    return await _dio.post('/api/auth/send-code', data: {'phone': phone});
  }

  Future<Response> register(String phone, String password) async {
    return await _dio.post('/api/auth/register',
        data: {'phone': phone, 'password': password});
  }

  Future<Response> login(String phone, String password) async {
    return await _dio
        .post('/api/auth/login', data: {'phone': phone, 'password': password});
  }

  Future<Response> getAuthStatus() async {
    return await _dio.get('/api/user/auth/status');
  }

  Future<Response> submitAuth(Map<String, dynamic> data) async {
    return await _dio.post('/api/user/auth/submit', data: data);
  }

  Future<Response> getProductList({int page = 1, int pageSize = 20}) async {
    return await _dio.get(
      '/api/app/product/list',
      queryParameters: {'page': page, 'page_size': pageSize},
    );
  }

  Future<Response> getProductDetail(int id) async {
    return await _dio.get('/api/app/product/$id');
  }

  Future<Response> addCoupon(Map<String, dynamic> data) async {
    return await _dio.post('/api/coupon/add', data: data);
  }

  Future<Response> getMyCoupons() async {
    return await _dio.get('/api/coupon/list');
  }

  Future<Response> createListing(Map<String, dynamic> data) async {
    return await _dio.post('/api/listing/create', data: data);
  }

  Future<Response> createOrder(int productId) async {
    return await _dio
        .post('/api/app/order/create', data: {'product_id': productId});
  }

  Future<Response> getOrderStatus(int productId) async {
    return await _dio.get('/api/app/order/status',
        queryParameters: {'product_id': productId});
  }

  Future<Response> getOrderDetail(String orderNo) async {
    return await _dio
        .get('/api/order/detail', queryParameters: {'order_no': orderNo});
  }

  Future<Response> uploadVoucher(Map<String, dynamic> data) async {
    return await _dio.post('/api/order/upload-voucher', data: data);
  }

  Future<Response> confirmOrder(String orderNo) async {
    return await _dio.post('/api/order/confirm', data: {'order_no': orderNo});
  }

  Future<Response> sellerCancelOrder(String orderNo) async {
    return await _dio.post('/api/order/seller-cancel', data: {'order_no': orderNo});
  }

  Future<Response> getMyAllOrders() async {
    return await _dio.get('/api/order/all');
  }

  Future<Response> getMyBuyOrders() async {
    return await _dio.get('/api/order/my-buy');
  }

  Future<Response> getMySellOrders() async {
    return await _dio.get('/api/order/my-sell');
  }

  Future<Response> uploadImage(String filePath) async {
    FormData formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
    });
    return await _dio.post('/api/upload/image', data: formData);
  }

  Future<Response> uploadAuthImage(String filePath, String imageType) async {
    FormData formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
      'image_type': imageType,
    });
    return await _dio.post('/api/upload/auth-image', data: formData);
  }

  Future<Response> uploadOrderImage(String filePath, String orderNo) async {
    FormData formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
      'order_no': orderNo,
    });
    return await _dio.post('/api/upload/order-image', data: formData);
  }

  Future<Response> addProduct(Map<String, dynamic> data) async {
    return await _dio.post('/api/product/add', data: data);
  }

  Future<Response> getMyProducts() async {
    return await _dio.get('/api/product/my-list');
  }

  Future<Response> createProductListing(Map<String, dynamic> data) async {
    return await _dio.post('/api/product-listing/create', data: data);
  }

  // ===== 新添加的方法（不影响原有API）=====
  Future<Response> getMyProductsV2({int page = 1, int pageSize = 20}) async {
    return await _dio.get(
      '/api/app/product/my',
      queryParameters: {
        'page': page,
        'page_size': pageSize,
      },
    );
  }

  Future<Response> getMyProductDetail(int id) async {
    return await _dio.get('/api/product/$id');
  }

  Future<Response> publishProduct(int productId) async {
    return await _dio.post('/api/app/product/$productId/publish');
  }
}
