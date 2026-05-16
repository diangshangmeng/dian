import 'package:dio/dio.dart';

import '../utils/storage.dart';

class MockApiService {
  static Future<Response> sendCode(String phone) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Response(
      data: {'code': 0, 'message': '发送成功', 'data': null},
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/auth/send-code'),
    );
  }

  static Future<Response> register(String phone, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Response(
      data: {
        'code': 0,
        'message': 'success',
        'data': {
          'userInfo': {
            'id': 999,
            'phone': phone,
            'status': 1,
            'city_id': 0,
            'authStatus': 0,
          }
        }
      },
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/auth/register'),
    );
  }

  static Future<Response> login(String phone, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    String token = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJleHAiOjE3Nzg4MjgxMTksInBob25lIjoiMTM4MDAxMzgwMDAiLCJ1c2VyX2lkIjoxfQ.mock-token';
    StorageUtil.setToken(token);
    
    return Response(
      data: {
        'code': 0,
        'message': 'success',
        'data': {
          'token': token,
          'userInfo': {
            'id': 1,
            'phone': phone,
            'status': 1,
            'city_id': 1,
            'authStatus': 0,
          }
        }
      },
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/auth/login'),
    );
  }

  static Future<Response> getAuthStatus() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Response(
      data: {
        'code': 0,
        'message': 'success',
        'data': {
          'authStatus': 0,
          'auditRemark': '',
          'city_id': 1,
        }
      },
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/user/auth/status'),
    );
  }

  static Future<Response> submitAuth(Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Response(
      data: {'code': 0, 'message': '提交成功', 'data': null},
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/user/auth/submit'),
    );
  }

  static Future<Response> getProductList({int page = 1, int pageSize = 20}) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return Response(
      data: {
        'code': 0,
        'message': 'success',
        'data': {
          'list': [
            {
              'ID': 1,
              'Title': '云南白药气雾剂30g/50g装',
              'Description': '云南白药气雾剂，正品保障，快速镇痛',
              'Price': 2800,
              'DisplayImageURL': '/uploads/products/yunnan_white_medicine.png',
              'PaymentImageURL': '/uploads/products/payment_qr.png',
              'OwnerID': 1,
              'OwnerPhone': '13800138001',
              'Status': 0,
              'CreatedAt': '2026-05-16T10:00:00Z',
            },
            {
              'ID': 2,
              'Title': '红塔山经典1956',
              'Description': '红塔山香烟，正品保证，口感醇和',
              'Price': 7500,
              'DisplayImageURL': '/uploads/products/hongtashan.png',
              'PaymentImageURL': '/uploads/products/payment_qr.png',
              'OwnerID': 2,
              'OwnerPhone': '13800138002',
              'Status': 1,
              'CreatedAt': '2026-05-15T15:30:00Z',
            },
            {
              'ID': 3,
              'Title': '玉溪软盒香烟',
              'Description': '玉溪软包，正品，口感细腻',
              'Price': 23000,
              'DisplayImageURL': '/uploads/products/yuxi.png',
              'PaymentImageURL': '/uploads/products/payment_qr.png',
              'OwnerID': 3,
              'OwnerPhone': '13800138003',
              'Status': 2,
              'CreatedAt': '2026-05-14T09:20:00Z',
            },
            {
              'ID': 4,
              'Title': '云烟紫波多尼古丁',
              'Description': '云烟紫波，高端香烟，口感独特',
              'Price': 18000,
              'DisplayImageURL': '/uploads/products/yunyan_purple.png',
              'PaymentImageURL': '/uploads/products/payment_qr.png',
              'OwnerID': 4,
              'OwnerPhone': '13800138004',
              'Status': 0,
              'CreatedAt': '2026-05-13T14:45:00Z',
            },
          ],
          'total': 4,
          'page': page,
          'page_size': pageSize,
        }
      },
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/app/product/list'),
    );
  }

  static Future<Response> getProductDetail(int id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final productDetails = {
      1: {
        'ID': 1,
        'Title': '云南白药气雾剂30g/50g装',
        'Description': '云南白药气雾剂，正品保障，快速镇痛。适用于运动损伤、跌打损伤等。',
        'Price': 2800,
        'DisplayImageURL': '/uploads/products/yunnan_white_medicine.png',
        'PaymentImageURL': '/uploads/products/payment_qr.png',
        'OwnerID': 1,
        'OwnerPhone': '13800138001',
        'CreatedAt': '2026-05-16T10:00:00Z',
      },
      2: {
        'ID': 2,
        'Title': '红塔山经典1956',
        'Description': '红塔山香烟，正品保证，口感醇和。经典款式，回味悠长。',
        'Price': 7500,
        'DisplayImageURL': '/uploads/products/hongtashan.png',
        'PaymentImageURL': '/uploads/products/payment_qr.png',
        'OwnerID': 2,
        'OwnerPhone': '13800138002',
        'CreatedAt': '2026-05-15T15:30:00Z',
      },
    };
    return Response(
      data: {
        'code': 0,
        'message': 'success',
        'data': productDetails[id] ?? productDetails[1],
      },
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/app/product/$id'),
    );
  }

  static Future<Response> addCoupon(Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Response(
      data: {
        'code': 0,
        'message': 'success',
        'data': {
          'id': 100,
          'code': data['code'],
          'originalPrice': data['originalPrice'],
          'status': 0,
        }
      },
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/coupon/add'),
    );
  }

  static Future<Response> getMyCoupons() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Response(
      data: {
        'code': 0,
        'message': 'success',
        'data': {
          'list': [
            {
              'id': 1,
              'code': 'MYCOUPON001',
              'originalPrice': 1000.00,
              'status': 0,
              'createdAt': '2024-01-15 10:30:00',
            },
            {
              'id': 2,
              'code': 'MYCOUPON002',
              'originalPrice': 500.00,
              'status': 1,
              'createdAt': '2024-01-14 15:20:00',
            },
            {
              'id': 3,
              'code': 'MYCOUPON003',
              'originalPrice': 2000.00,
              'status': 0,
              'createdAt': '2024-01-13 09:15:00',
            },
          ],
          'total': 3,
        }
      },
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/coupon/list'),
    );
  }

  static Future<Response> createListing(Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Response(
      data: {
        'code': 0,
        'message': 'success',
        'data': {
          'id': 100,
          'couponId': data['couponId'],
          'sellingPrice': data['sellingPrice'],
          'status': 0,
        }
      },
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/listing/create'),
    );
  }

  static Future<Response> createOrder(Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 600));
    
    final productId = int.tryParse(data['productId'].toString()) ?? 1;
    final productDetails = {
      1: {
        'title': '云南白药气雾剂30g/50g装',
        'image': 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=云南白药气雾剂%20药品%20包装%20白色背景&image_size=square',
        'originalPrice': 2800,
        'sellingPrice': 2660,
        'paymentCode': 'https://neeko-copilot.bytedance.net/api/text_to_image?prompt=payment%20qr%20code%20wechat%20alipay%20clean%20simple&image_size=square',
      },
      2: {
        'title': '红塔山经典1956',
        'image': 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=红塔山香烟%20包装%20白色背景&image_size=square',
        'originalPrice': 7500,
        'sellingPrice': 7125,
        'paymentCode': 'https://neeko-copilot.bytedance.net/api/text_to_image?prompt=payment%20qr%20code%20wechat%20alipay%20clean%20simple&image_size=square',
      },
      3: {
        'title': '玉溪软盒香烟',
        'image': 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=玉溪香烟%20包装%20白色背景&image_size=square',
        'originalPrice': 23000,
        'sellingPrice': 21850,
        'paymentCode': 'https://neeko-copilot.bytedance.net/api/text_to_image?prompt=payment%20qr%20code%20wechat%20alipay%20clean%20simple&image_size=square',
      },
      4: {
        'title': '云烟紫波多尼古丁',
        'image': 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=云烟紫波%20包装%20白色背景&image_size=square',
        'originalPrice': 18000,
        'sellingPrice': 17100,
        'paymentCode': 'https://neeko-copilot.bytedance.net/api/text_to_image?prompt=payment%20qr%20code%20wechat%20alipay%20clean%20simple&image_size=square',
      },
    };
    
    final product = productDetails[productId] ?? productDetails[1] ?? {};
    
    return Response(
      data: {
        'code': 0,
        'message': 'success',
        'data': {
          'orderNo': 'ESQ' + DateTime.now().millisecondsSinceEpoch.toString(),
          'productId': productId,
          'productTitle': product['title'] ?? '',
          'productImage': product['image'] ?? '',
          'originalPrice': product['originalPrice'] ?? 0,
          'sellingPrice': product['sellingPrice'] ?? 0,
          'buyerId': 1,
          'sellerId': 2,
          'status': 0,
          'createdAt': DateTime.now().toString(),
          'sellerPaymentCode': product['paymentCode'] ?? '',
        }
      },
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/order/create'),
    );
  }

  static Future<Response> getOrderDetail(String orderNo) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Response(
      data: {
        'code': 0,
        'message': 'success',
        'data': {
          'orderNo': orderNo,
          'productId': 1,
          'productTitle': '云南白药气雾剂30g/50g装',
          'productDescription': '云南白药气雾剂，正品保障，快速镇痛',
          'productImageURL': '/uploads/products/yunnan_white_medicine.png',
          'originalPrice': 28.00,
          'sellingPrice': 25.00,
          'buyerId': 1,
          'sellerId': 2,
          'status': 0,
          'statusText': '待付款',
          'paymentVoucher': '',
          'createdAt': '2026-05-16 10:30:00',
        }
      },
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/order/detail'),
    );
  }

  static Future<Response> uploadVoucher(Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Response(
      data: {'code': 0, 'message': '上传成功', 'data': null},
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/order/upload-voucher'),
    );
  }

  static Future<Response> confirmOrder(String orderNo) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Response(
      data: {'code': 0, 'message': '确认成功', 'data': null},
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/order/confirm'),
    );
  }

  static Future<Response> getMyBuyOrders() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Response(
      data: {
        'code': 0,
        'message': 'success',
        'data': {
          'list': [
            {
              'orderNo': 'ESQ1705300000001',
              'productId': 1,
              'productTitle': '云南白药气雾剂30g/50g装',
              'productImage': '/uploads/products/yunnan_white_medicine.png',
              'originalPrice': 2800,
              'sellingPrice': 2600,
              'status': 0,
              'statusText': '待付款',
              'createdAt': '2026-05-15 10:30:00',
            },
            {
              'orderNo': 'ESQ1705200000002',
              'productId': 2,
              'productTitle': '红塔山经典1956',
              'productImage': '/uploads/products/hongtashan.png',
              'originalPrice': 7500,
              'sellingPrice': 7200,
              'status': 1,
              'statusText': '待确认',
              'createdAt': '2026-05-14 15:20:00',
            },
          ],
          'total': 2,
        }
      },
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/order/my-buy'),
    );
  }

  static Future<Response> getMySellOrders() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Response(
      data: {
        'code': 0,
        'message': 'success',
        'data': {
          'list': [
            {
              'orderNo': 'ESQ1705100000003',
              'productId': 3,
              'productTitle': '玉溪软盒香烟',
              'productImage': '/uploads/products/yuxi.png',
              'originalPrice': 23000,
              'sellingPrice': 22000,
              'status': 2,
              'statusText': '已完成',
              'createdAt': '2026-05-13 09:15:00',
            },
            {
              'orderNo': 'ESQ1705000000004',
              'productId': 4,
              'productTitle': '云烟紫波多尼古丁',
              'productImage': '/uploads/products/yunyan_purple.png',
              'originalPrice': 18000,
              'sellingPrice': 17500,
              'status': 1,
              'statusText': '待确认',
              'createdAt': '2026-05-12 14:45:00',
            },
          ],
          'total': 2,
        }
      },
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/order/my-sell'),
    );
  }

  static Future<Response> uploadImage(String filePath) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return Response(
      data: {
        'code': 0,
        'message': 'success',
        'data': {
          'url': 'https://example.com/images/' + DateTime.now().millisecondsSinceEpoch.toString() + '.jpg',
        }
      },
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/upload/image'),
    );
  }

  static Future<Response> uploadAuthImage(String filePath, String imageType) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return Response(
      data: {
        'code': 0,
        'message': 'success',
        'data': {
          'url': '/uploads/auth/123_' + imageType + '.jpg',
          'type': imageType,
        }
      },
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/upload/auth-image'),
    );
  }

  static Future<Response> uploadOrderImage(String filePath, String orderNo) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return Response(
      data: {
        'code': 0,
        'message': 'success',
        'data': {
          'url': '/uploads/orders/' + orderNo + '_' + DateTime.now().millisecondsSinceEpoch.toString() + '.jpg',
          'type': 'payment_voucher',
          'order_no': orderNo,
        }
      },
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/upload/order-image'),
    );
  }

  static Future<Response> addProduct(Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Response(
      data: {
        'code': 0,
        'message': 'success',
        'data': {
          'id': 100,
          'title': data['title'],
          'description': data['description'],
          'price': data['price'],
          'displayImageURL': data['displayImageURL'],
          'paymentImageURL': data['paymentImageURL'],
          'ownerId': 1,
          'createdAt': DateTime.now().toString(),
        }
      },
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/product/add'),
    );
  }

  static Future<Response> getMyProducts() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Response(
      data: {
        'code': 0,
        'message': 'success',
        'data': {
          'list': [
            {
              'ID': 1,
              'Title': '云南白药气雾剂30g/50g装',
              'Description': '云南白药气雾剂，正品保障，快速镇痛',
              'Price': 2800,
              'DisplayImageURL': '/uploads/products/yunnan_white_medicine.png',
              'PaymentImageURL': '/uploads/products/payment_qr.png',
              'OwnerID': 1,
              'OwnerPhone': '13800138001',
              'Status': 0,
              'CreatedAt': '2026-05-16T10:00:00Z',
            },
            {
              'ID': 2,
              'Title': '红塔山经典1956',
              'Description': '红塔山香烟，正品保证，口感醇和',
              'Price': 7500,
              'DisplayImageURL': '/uploads/products/hongtashan.png',
              'PaymentImageURL': '/uploads/products/payment_qr.png',
              'OwnerID': 1,
              'OwnerPhone': '13800138001',
              'Status': 1,
              'CreatedAt': '2026-05-15T15:30:00Z',
            },
          ],
          'total': 2,
        }
      },
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/product/my-list'),
    );
  }

  static Future<Response> createProductListing(Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Response(
      data: {
        'code': 0,
        'message': 'success',
        'data': {
          'id': 100,
          'productId': data['productId'],
          'sellingPrice': data['sellingPrice'],
          'status': 0,
          'createdAt': DateTime.now().toString(),
        }
      },
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/product-listing/create'),
    );
  }
}
