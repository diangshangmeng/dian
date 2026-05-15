import 'package:bot_toast/bot_toast.dart';

class ErrorCodeHandler {
  static void handle(int code, String message) {
    String displayMessage;
    
    switch (code) {
      case 1001:
        displayMessage = '该手机号已注册，请直接登录';
        break;
      case 1002:
        displayMessage = '用户不存在，请先注册';
        break;
      case 1003:
        displayMessage = '密码错误，请重试';
        break;
      case 1004:
        displayMessage = '账号已被禁用，请联系客服';
        break;
      case 1005:
        displayMessage = '请先完成实名认证';
        break;
      case 2001:
        displayMessage = '优惠券已存在';
        break;
      case 2002:
        displayMessage = '优惠券不存在';
        break;
      case 2003:
        displayMessage = '优惠券状态错误';
        break;
      case 3001:
        displayMessage = '商品不存在';
        break;
      case 3002:
        displayMessage = '商品状态错误';
        break;
      case 3003:
        displayMessage = '不能购买自己的商品';
        break;
      case 3004:
        displayMessage = '不在同一城市';
        break;
      case 4001:
        displayMessage = '订单不存在';
        break;
      case 4002:
        displayMessage = '订单状态错误';
        break;
      case 4003:
        displayMessage = '无权限操作';
        break;
      case 5001:
        displayMessage = '管理员认证失败';
        break;
      case 400:
        displayMessage = message.isNotEmpty ? message : '请求参数错误';
        break;
      case 401:
        displayMessage = '登录已过期，请重新登录';
        break;
      case 403:
        displayMessage = '禁止访问';
        break;
      case 404:
        displayMessage = '资源未找到';
        break;
      case 429:
        displayMessage = '请求过于频繁，请稍后再试';
        break;
      case 500:
        displayMessage = message.isNotEmpty ? message : '系统错误';
        break;
      default:
        displayMessage = message.isNotEmpty ? message : '请求失败';
    }
    
    BotToast.showText(text: displayMessage);
  }

  static String getMessage(int code) {
    switch (code) {
      case 1001:
        return '该手机号已注册，请直接登录';
      case 1002:
        return '用户不存在，请先注册';
      case 1003:
        return '密码错误，请重试';
      case 1004:
        return '账号已被禁用，请联系客服';
      case 1005:
        return '请先完成实名认证';
      case 2001:
        return '优惠券已存在';
      case 2002:
        return '优惠券不存在';
      case 2003:
        return '优惠券状态错误';
      case 3001:
        return '商品不存在';
      case 3002:
        return '商品状态错误';
      case 3003:
        return '不能购买自己的商品';
      case 3004:
        return '不在同一城市';
      case 4001:
        return '订单不存在';
      case 4002:
        return '订单状态错误';
      case 4003:
        return '无权限操作';
      case 5001:
        return '管理员认证失败';
      case 400:
        return '请求参数错误';
      case 401:
        return '登录已过期，请重新登录';
      case 403:
        return '禁止访问';
      case 404:
        return '资源未找到';
      case 429:
        return '请求过于频繁，请稍后再试';
      case 500:
        return '系统错误';
      default:
        return '请求失败';
    }
  }
}