import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../utils/theme.dart';

class AppBottomNavigationBar extends StatelessWidget {
  final int currentIndex;

  const AppBottomNavigationBar({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home, size: 24),
          label: '首页',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.card_giftcard, size: 24),
          label: '商品',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_cart, size: 24),
          label: '订单',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person, size: 24),
          label: '我的',
        ),
      ],
      selectedItemColor: AppTheme.primaryBlue,
      unselectedItemColor: AppTheme.textSecondary,
      selectedFontSize: 12,
      unselectedFontSize: 12,
      onTap: (index) {
        switch (index) {
          case 0:
            context.go('/home');
            break;
          case 1:
            context.go('/product/list');
            break;
          case 2:
            context.go('/orders');
            break;
          case 3:
            context.go('/user/profile');
            break;
        }
      },
    );
  }
}