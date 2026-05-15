import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:image_picker/image_picker.dart';

import '../services/api_provider.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final ImagePicker _picker = ImagePicker();
  static const String baseUrl = 'http://192.168.1.15:8080';

  int _authStatus = 0;
  String _rejectReason = '';
  String _province = '云南省';
  int? _selectedCityId;
  String _idCardFront = '';
  String _idCardBack = '';
  String _businessLicense = '';
  String _paymentCode = '';
  bool _isLoading = false;

  final List<Map<String, dynamic>> _cities = [
    {'id': 1, 'name': '昆明市'},
    {'id': 2, 'name': '大理市'},
    {'id': 3, 'name': '曲靖市'},
    {'id': 4, 'name': '玉溪市'},
    {'id': 5, 'name': '保山市'},
    {'id': 6, 'name': '昭通市'},
    {'id': 7, 'name': '丽江市'},
    {'id': 8, 'name': '普洱市'},
    {'id': 9, 'name': '临沧市'},
  ];

  @override
  void initState() {
    super.initState();
    _loadAuthStatus();
  }

  void _loadAuthStatus() async {
    try {
      var response = await ApiProvider.getAuthStatus();
      debugPrint('认证状态响应: ${response.data}');

      var responseData = response.data as Map<String, dynamic>;
      var data = responseData['data'] as Map<String, dynamic>? ?? {};

      setState(() {
        _authStatus = data['authStatus'] ?? 0;
        _rejectReason = data['auditRemark'] ?? '';
      });
    } catch (e) {
      debugPrint('获取认证状态失败: $e');
      BotToast.showText(text: '获取认证状态失败');
    }
  }

  Future<void> _pickImage(String type) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      _uploadImage(image.path, type);
    }
  }

  void _uploadImage(String filePath, String type) async {
    BotToast.showLoading();
    try {
      // 转换图片类型名称
      String imageType = '';
      switch (type) {
        case 'idCardFront':
          imageType = 'id_card_front';
          break;
        case 'idCardBack':
          imageType = 'id_card_back';
          break;
        case 'businessLicense':
          imageType = 'business_license';
          break;
        case 'paymentCode':
          imageType = 'payment_code';
          break;
      }

      var response = await ApiProvider.uploadAuthImage(filePath, imageType);
      debugPrint('上传图片响应: ${response.data}');

      var responseData = response.data as Map<String, dynamic>;
      var data = responseData['data'] as Map<String, dynamic>? ?? {};
      String url = data['url']?.toString() ?? '';

      debugPrint('图片相对路径: $url');

      setState(() {
        switch (type) {
          case 'idCardFront':
            _idCardFront = url;
            break;
          case 'idCardBack':
            _idCardBack = url;
            break;
          case 'businessLicense':
            _businessLicense = url;
            break;
          case 'paymentCode':
            _paymentCode = url;
            break;
        }
      });
      await Future.delayed(const Duration(seconds: 1));
      BotToast.showText(text: '上传成功');
    } catch (e) {
      debugPrint('上传图片失败: $e');
      BotToast.showText(text: '上传失败');
    } finally {
      BotToast.closeAllLoading();
    }
  }

  void _submitAuth() async {
    if (_selectedCityId == null) {
      BotToast.showText(text: '请选择城市');
      return;
    }
    if (_idCardFront.isEmpty) {
      BotToast.showText(text: '请上传身份证正面');
      return;
    }
    if (_idCardBack.isEmpty) {
      BotToast.showText(text: '请上传身份证反面');
      return;
    }
    if (_businessLicense.isEmpty) {
      BotToast.showText(text: '请上传营业执照');
      return;
    }
    if (_paymentCode.isEmpty) {
      BotToast.showText(text: '请上传收款码');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      Map<String, dynamic> requestData = {
        'city_id': _selectedCityId,
        'id_card_front': _idCardFront,
        'id_card_back': _idCardBack,
        'business_license': _businessLicense,
        'payment_code': _paymentCode,
      };

      debugPrint('提交认证请求: $requestData');

      var response = await ApiProvider.submitAuth(requestData);
      debugPrint('提交认证响应: ${response.data}');

      BotToast.showText(text: '提交成功，等待审核');
      setState(() {
        _authStatus = 1;
      });
    } catch (e) {
      debugPrint('提交认证失败: $e');
      BotToast.showText(text: '提交失败');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildUploadArea(String url, String label, String type) {
    String displayUrl = url;
    if (url.isNotEmpty && !url.startsWith('http')) {
      displayUrl = '$baseUrl$url';
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        SizedBox(height: 10.h),
        GestureDetector(
          onTap: () => _pickImage(type),
          child: Container(
            width: 100.w,
            height: 100.h,
            decoration: BoxDecoration(
              border: Border.all(
                  color: const Color(0xFFDDDDDD),
                  width: 1,
                  strokeAlign: BorderSide.strokeAlignOutside),
              borderRadius: BorderRadius.circular(4.r),
            ),
            child: url.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('+',
                            style: TextStyle(
                                fontSize: 28, color: Color(0xFF999999))),
                        Text('点击上传',
                            style: TextStyle(
                                fontSize: 12, color: Color(0xFF999999))),
                      ],
                    ),
                  )
                : Image.network(displayUrl, fit: BoxFit.cover),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusView() {
    switch (_authStatus) {
      case 0:
        return _buildAuthForm();
      case 3:
        return Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1F0),
                border: Border.all(color: const Color(0xFFFFCCC7)),
                borderRadius: BorderRadius.circular(8.r),
              ),
              padding: EdgeInsets.all(12.w),
              margin: EdgeInsets.only(bottom: 20.h),
              child: Text('认证已驳回：$_rejectReason',
                  style: const TextStyle(color: Color(0xFFFF4D4F))),
            ),
            _buildAuthForm(),
          ],
        );
      default:
        return Center(
          child: _buildStatusCard('已认证', '恭喜您已完成商家认证',
              Icons.check_circle, Colors.green, showButton: true),
        );
    }
  }

  Widget _buildStatusCard(String title, String desc, IconData icon, Color color,
      {bool showButton = false}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      padding: EdgeInsets.all(40.w),
      child: Column(
        children: [
          Icon(icon, size: 60.w, color: color),
          SizedBox(height: 20.h),
          Text(title,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(height: 10.h),
          Text(desc,
              style: const TextStyle(fontSize: 14, color: Color(0xFF666666))),
          if (showButton)
            SizedBox(
              width: 200.w,
              height: 48.h,
              child: ElevatedButton(
                onPressed: () => context.go('/home'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF007AFF),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r)),
                ),
                child:
                    const Text('前往首页', style: TextStyle(color: Colors.white)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAuthForm() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      padding: EdgeInsets.all(20.w),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(4.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('所属省份',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                Text(_province,
                    style: const TextStyle(
                        fontSize: 14, color: Color(0xFF666666))),
              ],
            ),
          ),
          SizedBox(height: 20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('选择城市',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              DropdownButton<int?>(
                value: _selectedCityId,
                hint: const Text('请选择'),
                items: _cities.map((city) {
                  return DropdownMenuItem<int?>(
                    value: city['id'] as int,
                    child: Text(city['name']),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCityId = value;
                  });
                },
              ),
            ],
          ),
          SizedBox(height: 20.h),
          _buildUploadArea(_idCardFront, '身份证正面', 'idCardFront'),
          SizedBox(height: 20.h),
          _buildUploadArea(_idCardBack, '身份证反面', 'idCardBack'),
          SizedBox(height: 20.h),
          _buildUploadArea(_businessLicense, '营业执照', 'businessLicense'),
          SizedBox(height: 20.h),
          _buildUploadArea(_paymentCode, '收款码', 'paymentCode'),
          SizedBox(height: 30.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submitAuth,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF007AFF),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r)),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('提交认证',
                      style: TextStyle(fontSize: 16, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('商家认证'),
        leading: Container(),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: _buildStatusView(),
        ),
      ),
    );
  }
}
