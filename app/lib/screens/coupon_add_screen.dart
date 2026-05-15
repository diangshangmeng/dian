import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:bot_toast/bot_toast.dart';

import '../services/api_provider.dart';

class CouponAddScreen extends StatefulWidget {
  const CouponAddScreen({super.key});

  @override
  State<CouponAddScreen> createState() => _CouponAddScreenState();
}

class _CouponAddScreenState extends State<CouponAddScreen> {
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  bool _isLoading = false;

  void _addCoupon() async {
    String code = _codeController.text.trim();
    String priceStr = _priceController.text.trim();

    if (code.isEmpty) {
      BotToast.showText(text: '请输入券码号');
      return;
    }

    double? price = double.tryParse(priceStr);
    if (price == null || price <= 0) {
      BotToast.showText(text: '请输入有效的原价');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await ApiProvider.addCoupon({
        'code': code,
        'originalPrice': price,
      });

      BotToast.showText(text: '添加成功');
      _codeController.clear();
      _priceController.clear();
    } catch (e) {
      BotToast.showText(text: '添加失败');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(title: const Text('添加券码')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
            ),
            padding: EdgeInsets.all(20.w),
            child: Column(
              children: [
                TextField(
                  controller: _codeController,
                  decoration: InputDecoration(
                    labelText: '券码号',
                    hintText: '请输入券码号',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4.r),
                      borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 15.w,
                      vertical: 12.h,
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
                TextField(
                  controller: _priceController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: '原价',
                    hintText: '请输入原价',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4.r),
                      borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 15.w,
                      vertical: 12.h,
                    ),
                  ),
                ),
                SizedBox(height: 30.h),
                SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _addCoupon,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF007AFF),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('添加', style: TextStyle(fontSize: 16, color: Colors.white)),
                  ),
                ),
                SizedBox(height: 20.h),
                const Center(
                  child: Text(
                    '添加成功后可继续添加或返回',
                    style: TextStyle(fontSize: 12, color: Color(0xFF999999)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}