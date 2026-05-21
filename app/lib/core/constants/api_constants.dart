class ApiConstants {
  static const String basePrefix = '/api';

  static const AuthEndpoints auth = AuthEndpoints();
  static const UserEndpoints user = UserEndpoints();
  static const ProductEndpoints product = ProductEndpoints();
  static const CouponEndpoints coupon = CouponEndpoints();
  static const ListingEndpoints listing = ListingEndpoints();
  static const OrderEndpoints order = OrderEndpoints();
  static const UploadEndpoints upload = UploadEndpoints();
}

class AuthEndpoints {
  const AuthEndpoints();

  static const String sendCode = '${ApiConstants.basePrefix}/auth/send-code';
  static const String register = '${ApiConstants.basePrefix}/auth/register';
  static const String login = '${ApiConstants.basePrefix}/auth/login';
}

class UserEndpoints {
  const UserEndpoints();

  static const String authStatus = '${ApiConstants.basePrefix}/user/auth/status';
  static const String authSubmit = '${ApiConstants.basePrefix}/user/auth/submit';
}

class ProductEndpoints {
  const ProductEndpoints();

  static const String list = '${ApiConstants.basePrefix}/app/product/list';
  static const String detail = '${ApiConstants.basePrefix}/app/product';
  static const String myList = '${ApiConstants.basePrefix}/product/my-list';
  static const String myProducts = '${ApiConstants.basePrefix}/app/product/my';
  static const String add = '${ApiConstants.basePrefix}/product/add';
  static const String publish = '${ApiConstants.basePrefix}/app/product';
  static const String getProduct = '${ApiConstants.basePrefix}/product';
}

class CouponEndpoints {
  const CouponEndpoints();

  static const String add = '${ApiConstants.basePrefix}/coupon/add';
  static const String list = '${ApiConstants.basePrefix}/coupon/list';
}

class ListingEndpoints {
  const ListingEndpoints();

  static const String create = '${ApiConstants.basePrefix}/listing/create';
  static const String productListingCreate = '${ApiConstants.basePrefix}/product-listing/create';
}

class OrderEndpoints {
  const OrderEndpoints();

  static const String create = '${ApiConstants.basePrefix}/app/order/create';
  static const String status = '${ApiConstants.basePrefix}/app/order/status';
  static const String detail = '${ApiConstants.basePrefix}/order/detail';
  static const String uploadVoucher = '${ApiConstants.basePrefix}/order/upload-voucher';
  static const String confirm = '${ApiConstants.basePrefix}/order/confirm';
  static const String sellerCancel = '${ApiConstants.basePrefix}/order/seller-cancel';
  static const String all = '${ApiConstants.basePrefix}/order/all';
  static const String myBuy = '${ApiConstants.basePrefix}/order/my-buy';
  static const String mySell = '${ApiConstants.basePrefix}/order/my-sell';
}

class UploadEndpoints {
  const UploadEndpoints();

  static const String image = '${ApiConstants.basePrefix}/upload/image';
  static const String authImage = '${ApiConstants.basePrefix}/upload/auth-image';
  static const String orderImage = '${ApiConstants.basePrefix}/upload/order-image';
}
