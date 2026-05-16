import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:image_picker/image_picker.dart';

import '../services/api_provider.dart';

class ProductAddScreen extends StatefulWidget {
  const ProductAddScreen({super.key});

  @override
  State<ProductAddScreen> createState() => _ProductAddScreenState();
}

class _ProductAddScreenState extends State<ProductAddScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  String? _selectedImagePath;
  bool _isLoading = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImagePath = image.path;
      });
    }
  }

  void _addProduct() async {
    String title = _titleController.text.trim();
    String description = _descriptionController.text.trim();
    String priceStr = _priceController.text.trim();

    if (title.isEmpty) {
      BotToast.showText(text: '请输入商品标题');
      return;
    }

    if (description.isEmpty) {
      BotToast.showText(text: '请输入商品描述');
      return;
    }

    double? priceYuan = double.tryParse(priceStr);
    if (priceYuan == null || priceYuan <= 0) {
      BotToast.showText(text: '请输入有效的价格');
      return;
    }

    int priceFen = (priceYuan * 100).round();

    if (_selectedImagePath == null) {
      BotToast.showText(text: '请选择商品图片');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final uploadResponse = await ApiProvider.uploadImage(_selectedImagePath!);
      String imageUrl = uploadResponse.data['data']['url'];

      await ApiProvider.addProduct({
        'title': title,
        'description': description,
        'price': priceFen,
        'imageUrl': imageUrl,
      });

      BotToast.showText(text: '添加成功');
      _titleController.clear();
      _descriptionController.clear();
      _priceController.clear();
      setState(() {
        _selectedImagePath = null;
      });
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
      appBar: AppBar(title: const Text('添加商品')),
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
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: '商品标题',
                    hintText: '请输入商品标题',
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
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: '商品描述',
                    hintText: '请输入商品描述',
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
                    labelText: '价格（元）',
                    hintText: '请输入价格',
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
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: double.infinity,
                    height: 200.h,
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFDDDDDD)),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: _selectedImagePath == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_photo_alternate,
                                size: 50.sp,
                                color: const Color(0xFF999999),
                              ),
                              SizedBox(height: 10.h),
                              Text(
                                '点击选择商品图片',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: const Color(0xFF999999),
                                ),
                              ),
                            ],
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(4.r),
                            child: Image.file(
                              File(_selectedImagePath!),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Center(
                                  child: Text(
                                    '图片加载失败',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: const Color(0xFF999999),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                ),
                SizedBox(height: 30.h),
                SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _addProduct,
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
