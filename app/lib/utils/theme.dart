import 'package:flutter/material.dart';

// ====================
// 滇商盟 B2B 交易平台 - 蓝金主题配色
// 基于logo配色设计，专业商务风格
// ====================

class AppTheme {
  // --------------------------
  // 1. 品牌主色（核心）
  // --------------------------
  static const Color primaryBlue = Color(0xFF0057B8); // 主蓝色（logo主色、导航栏、主按钮）
  static const Color primaryBlueDark = Color(0xFF003A70); // 深蓝（按钮悬停、强调边框）
  static const Color primaryBlueLight = Color(0xFFE6F0FF); // 浅蓝（背景、选中态、提示框）
  static const Color primaryBlueLighter = Color(0xFFF0F7FF); // 极浅蓝（卡片背景、分割线）

  // --------------------------
  // 2. 强调金色（交易属性）
  // --------------------------
  static const Color accentGold = Color(0xFFFFD700); // 主金色（logo金币、价格、强调文字）
  static const Color accentGoldDark = Color(0xFFE6B800); // 深金（金色按钮悬停）
  static const Color accentGoldLight = Color(0xFFFFF8E1); // 浅金（价格背景、标签背景）
  static const Color accentGoldLighter = Color(0xFFFFFEF0); // 极浅金（卡片高亮）

  // --------------------------
  // 3. 中性色（文字、背景、边框）
  // --------------------------
  static const Color textPrimary = Color(0xFF1A1A1A); // 主要文字（标题、正文）
  static const Color textSecondary = Color(0xFF666666); // 次要文字（说明、辅助信息）
  static const Color textTertiary = Color(0xFF999999); // 三级文字（时间、灰色提示）
  static const Color textDisabled = Color(0xFFCCCCCC); // 禁用文字

  static const Color bgPrimary = Color(0xFFF5F7FA); // 页面主背景
  static const Color bgSecondary = Color(0xFFFFFFFF); // 卡片、弹窗背景
  static const Color bgTertiary = Color(0xFFF0F2F5); // 输入框、搜索框背景
  static const Color bgDisabled = Color(0xFFF5F5F5); // 禁用背景

  static const Color borderColor = Color(0xFFE5E7EB); // 普通边框
  static const Color borderLight = Color(0xFFF0F0F0); // 浅边框
  static const Color borderDark = Color(0xFFD1D5DB); // 深边框

  // --------------------------
  // 4. 功能色（状态提示）
  // --------------------------
  static const Color success = Color(0xFF52C41A); // 成功（交易完成、认证通过）
  static const Color successLight = Color(0xFFF6FFED); // 成功背景
  static const Color warning = Color(0xFFFAAD14); // 警告（待审核、待付款）
  static const Color warningLight = Color(0xFFFFFBE6); // 警告背景
  static const Color error = Color(0xFFFF4D4F); // 错误（交易失败、认证拒绝）
  static const Color errorLight = Color(0xFFFFF2F0); // 错误背景
  static const Color info = Color(0xFF1890FF); // 信息（通知、提示）
  static const Color infoLight = Color(0xFFE6F7FF); // 信息背景

  // --------------------------
  // Material Theme
  // --------------------------
  static ThemeData get theme {
    return ThemeData(
      // 主色调
      primaryColor: primaryBlue,
      primarySwatch: createMaterialColor(primaryBlue),
      colorScheme: ColorScheme.fromSwatch(
              primarySwatch: createMaterialColor(primaryBlue))
          .copyWith(secondary: accentGold),

      // 背景色
      scaffoldBackgroundColor: bgPrimary,

      // 卡片样式
      cardColor: bgSecondary,

      // 按钮样式
      buttonTheme: ButtonThemeData(
        buttonColor: primaryBlue,
        textTheme: ButtonTextTheme.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),

      // 输入框样式
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgTertiary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: primaryBlue, width: 2),
        ),
        hintStyle: TextStyle(color: textTertiary),
        labelStyle: TextStyle(color: textSecondary),
      ),

      // 文字样式
      textTheme: TextTheme(
        displayLarge: TextStyle(
            color: textPrimary, fontSize: 24, fontWeight: FontWeight.bold),
        displayMedium: TextStyle(
            color: textPrimary, fontSize: 20, fontWeight: FontWeight.bold),
        displaySmall: TextStyle(
            color: textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
        bodyLarge: TextStyle(color: textPrimary, fontSize: 16),
        bodyMedium: TextStyle(color: textSecondary, fontSize: 14),
        bodySmall: TextStyle(color: textTertiary, fontSize: 12),
      ),

      // AppBar样式
      appBarTheme: AppBarTheme(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),

      // BottomNavigationBar样式
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: bgSecondary,
        selectedItemColor: primaryBlue,
        unselectedItemColor: textSecondary,
        elevation: 0,
      ),
    );
  }

  // 创建MaterialColor
  static MaterialColor createMaterialColor(Color color) {
    List<double> strengths = [.05];
    Map<int, Color> swatch = {};
    final int r = (color.r * 255.0).round().clamp(0, 255),
        g = (color.g * 255.0).round().clamp(0, 255),
        b = (color.b * 255.0).round().clamp(0, 255);

    for (int i = 1; i < 10; i++) {
      strengths.add(0.1 * i);
    }
    for (var strength in strengths) {
      final double ds = 0.5 - strength;
      swatch[(strength * 1000).round()] = Color.fromRGBO(
        r + ((ds < 0 ? r : (255 - r)) * ds).round(),
        g + ((ds < 0 ? g : (255 - g)) * ds).round(),
        b + ((ds < 0 ? b : (255 - b)) * ds).round(),
        1,
      );
    }
    return MaterialColor(color.toARGB32(), swatch);
  }
}
