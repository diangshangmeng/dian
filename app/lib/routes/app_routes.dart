import 'package:go_router/go_router.dart';

import '../screens/splash_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/auth_screen.dart';
import '../screens/auth_pending_screen.dart';
import '../screens/home_screen.dart';
import '../screens/coupon_detail_screen.dart';
import '../screens/order_create_screen.dart';
import '../screens/order_detail_screen.dart';
import '../screens/order_purchase_screen.dart';
import '../screens/order_buy_list_screen.dart';
import '../screens/order_sell_list_screen.dart';
import '../screens/orders_screen.dart';
import '../screens/user_profile_screen.dart';
import '../screens/product_add_screen.dart';
import '../screens/product_list_screen.dart';
import '../screens/product_detail_screen.dart';

class AppRoutes {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthScreen(),
      ),
      GoRoute(
        path: '/auth/pending',
        builder: (context, state) => const AuthPendingScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/coupon/detail',
        builder: (context, state) => CouponDetailScreen(
          id: state.uri.queryParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/product/detail',
        builder: (context, state) => CouponDetailScreen(
          id: state.uri.queryParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/order/create',
        builder: (context, state) => OrderCreateScreen(
          productId: state.uri.queryParameters['productId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/order/purchase',
        builder: (context, state) => OrderPurchaseScreen(
          productId: state.uri.queryParameters['productId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/order/detail',
        builder: (context, state) => OrderDetailScreen(
          orderNo: state.uri.queryParameters['orderNo'] ?? '',
        ),
      ),
      GoRoute(
        path: '/order/buy',
        builder: (context, state) => const OrderBuyListScreen(),
      ),
      GoRoute(
        path: '/order/sell',
        builder: (context, state) => const OrderSellListScreen(),
      ),
      GoRoute(
        path: '/orders',
        builder: (context, state) => const OrdersScreen(),
      ),
      GoRoute(
        path: '/user/profile',
        builder: (context, state) => const UserProfileScreen(),
      ),
      GoRoute(
        path: '/product/add',
        builder: (context, state) => const ProductAddScreen(),
      ),
      GoRoute(
        path: '/product/list',
        builder: (context, state) => const ProductListScreen(),
      ),
      GoRoute(
        path: '/product/:id',
        builder: (context, state) {
          final productId = state.pathParameters['id'] ?? '';
          return ProductDetailScreen(productId: productId);
        },
      ),
    ],
  );
}
