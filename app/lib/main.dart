import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'config/env.dart';

import 'routes/app_routes.dart';
import 'utils/storage.dart';
import 'utils/cache_manager.dart';
import 'utils/theme.dart';
import 'services/api_provider.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/home_viewmodel.dart';
import 'viewmodels/product_viewmodel.dart';
import 'viewmodels/product_detail_viewmodel.dart';
import 'viewmodels/order_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 切换到测试环境
  Env.switchToTesting();

  // 切换到正式环境
  // Env.switchToProduction();

  // 切换到开发环境（默认）
  // Env.switchToDevelopment();

  await Hive.initFlutter();
  await StorageUtil.init();
  await CacheManager.init();
  await ApiProvider.init();

  // 注册全局 ViewModel
  Get.put(AuthViewModel());
  Get.put(HomeViewModel());
  Get.put(ProductListViewModel());
  Get.put(ProductDetailViewModel());
  Get.put(OrderViewModel());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp.router(
          title: '滇商盟',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.theme,
          routerDelegate: AppRoutes.router.routerDelegate,
          routeInformationParser: AppRoutes.router.routeInformationParser,
          routeInformationProvider: AppRoutes.router.routeInformationProvider,
          builder: BotToastInit(),
        );
      },
    );
  }
}
