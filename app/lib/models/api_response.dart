class ApiResponse<T> {
  final int code;
  final String message;
  final T? data;

  ApiResponse({
    required this.code,
    required this.message,
    this.data,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json, [T Function(dynamic)? fromJsonT]) {
    return ApiResponse<T>(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'],
    );
  }

  bool get isSuccess => code == 0;
}

class UserInfo {
  final int id;
  final String phone;
  final int status;
  final int cityId;
  final int authStatus;

  UserInfo({
    required this.id,
    required this.phone,
    required this.status,
    required this.cityId,
    required this.authStatus,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      id: json['id'] ?? 0,
      phone: json['phone'] ?? '',
      status: json['status'] ?? 1,
      cityId: json['city_id'] ?? 0,
      authStatus: json['authStatus'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone': phone,
      'status': status,
      'city_id': cityId,
      'authStatus': authStatus,
    };
  }
}

class LoginData {
  final String token;
  final UserInfo userInfo;

  LoginData({
    required this.token,
    required this.userInfo,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(
      token: json['token'] ?? '',
      userInfo: UserInfo.fromJson(json['userInfo'] ?? {}),
    );
  }
}