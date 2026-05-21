import 'package:flutter/material.dart';

class StatusMapper {
  static String getProductStatusText(int status) {
    switch (status) {
      case 0:
        return '未上架的商品';
      case 1:
        return '热卖中';
      case 2:
        return '等待支付';
      case 4:
        return '等待确认';
      default:
        return '';
    }
  }

  static Color getProductStatusColor(int status) {
    switch (status) {
      case 0:
        return Colors.grey;
      case 1:
        return Colors.green;
      case 2:
        return Colors.orange;
      case 4:
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  static String getMyProductStatusText(int status) {
    switch (status) {
      case 0:
        return '可售卖';
      case 1:
        return '已挂单';
      case 2:
        return '交易中';
      default:
        return '未知';
    }
  }

  static Color getMyProductStatusColor(int status) {
    switch (status) {
      case 0:
        return const Color(0xFF52C41A);
      case 1:
        return const Color(0xFFFAAD14);
      case 2:
        return const Color(0xFF1890FF);
      default:
        return const Color(0xFF999999);
    }
  }

  static String getAuthStatusText(int status) {
    switch (status) {
      case 0:
        return '未认证';
      case 1:
        return '审核中';
      case 2:
        return '已认证';
      case 3:
        return '已驳回';
      default:
        return '未知';
    }
  }

  static Color getAuthStatusColor(int status) {
    switch (status) {
      case 0:
        return const Color(0xFF999999);
      case 1:
        return const Color(0xFFFAAD14);
      case 2:
        return const Color(0xFF52C41A);
      case 3:
        return const Color(0xFFFF4D4F);
      default:
        return const Color(0xFF999999);
    }
  }

  static String getOrderStatusText(int status) {
    switch (status) {
      case 0:
        return '待支付';
      case 1:
        return '已支付';
      case 2:
        return '已发货';
      case 3:
        return '已确认';
      case 4:
        return '已取消';
      case 5:
        return '已完成';
      default:
        return '未知';
    }
  }

  static Color getOrderStatusColor(int status) {
    switch (status) {
      case 0:
        return const Color(0xFFFF9500);
      case 1:
        return const Color(0xFF007AFF);
      case 2:
        return const Color(0xFF34C759);
      case 3:
        return const Color(0xFF34C759);
      case 4:
        return const Color(0xFFFF3B30);
      case 5:
        return const Color(0xFF8E8E93);
      default:
        return const Color(0xFF8E8E93);
    }
  }
}