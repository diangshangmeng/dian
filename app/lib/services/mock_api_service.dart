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

  static Future<Response> getListingList() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return Response(
      data: {
        'code': 0,
        'message': 'success',
        'data': {
          'list': [
            {
              'id': 1,
              'couponCode': 'ABC12345678',
              'originalPrice': 1000.00,
              'sellingPrice': 950.00,
              'discount': 0.95,
              'status': 0,
              'createdAt': '2024-01-15 10:30:00',
            },
            {
              'id': 2,
              'couponCode': 'DEF98765432',
              'originalPrice': 500.00,
              'sellingPrice': 475.00,
              'discount': 0.95,
              'status': 0,
              'createdAt': '2024-01-14 15:20:00',
            },
            {
              'id': 3,
              'couponCode': 'GHI55556666',
              'originalPrice': 2000.00,
              'sellingPrice': 1800.00,
              'discount': 0.90,
              'status': 0,
              'createdAt': '2024-01-13 09:15:00',
            },
            {
              'id': 4,
              'couponCode': 'JKL77778888',
              'originalPrice': 800.00,
              'sellingPrice': 740.00,
              'discount': 0.925,
              'status': 0,
              'createdAt': '2024-01-12 14:45:00',
            },
            {
              'id': 5,
              'couponCode': 'MNO99990000',
              'originalPrice': 1500.00,
              'sellingPrice': 1350.00,
              'discount': 0.90,
              'status': 0,
              'createdAt': '2024-01-11 11:00:00',
            },
          ],
          'total': 5,
        }
      },
      statusCode: 200,
      requestOptions: RequestOptions(path: '/api/listing/list'),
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
    return Response(
      data: {
        'code': 0,
        'message': 'success',
        'data': {
          'orderNo': 'ESQ' + DateTime.now().millisecondsSinceEpoch.toString(),
          'listingId': data['listingId'],
          'buyerId': 1,
          'sellerId': 2,
          'status': 0,
          'createdAt': DateTime.now().toString(),
          'sellerPaymentCode': 'https://neeko-copilot.bytedance.net/api/text_to_image?prompt=payment%20qr%20code%20wechat%20alipay%20clean%20simple&image_size=square',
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
          'listingId': 1,
          'couponCode': 'ABC12345678',
          'originalPrice': 1000.00,
          'sellingPrice': 950.00,
          'buyerId': 1,
          'sellerId': 2,
          'status': 0,
          'statusText': '待付款',
          'paymentVoucher': '',
          'createdAt': '2024-01-15 10:30:00',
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
              'couponCode': 'ABC12345678',
              'originalPrice': 1000.00,
              'sellingPrice': 950.00,
              'status': 0,
              'statusText': '待付款',
              'createdAt': '2024-01-15 10:30:00',
            },
            {
              'orderNo': 'ESQ1705200000002',
              'couponCode': 'DEF98765432',
              'originalPrice': 500.00,
              'sellingPrice': 475.00,
              'status': 1,
              'statusText': '待确认',
              'createdAt': '2024-01-14 15:20:00',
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
              'couponCode': 'GHI55556666',
              'originalPrice': 2000.00,
              'sellingPrice': 1800.00,
              'status': 2,
              'statusText': '已完成',
              'createdAt': '2024-01-13 09:15:00',
            },
            {
              'orderNo': 'ESQ1705000000004',
              'couponCode': 'JKL77778888',
              'originalPrice': 800.00,
              'sellingPrice': 740.00,
              'status': 1,
              'statusText': '待确认',
              'createdAt': '2024-01-12 14:45:00',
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
}
