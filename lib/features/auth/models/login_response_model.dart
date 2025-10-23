// lib/features/auth/models/login_response_model.dart

class LoginResponseModel {
  final int code;
  final LoginResultModel result;

  LoginResponseModel({
    required this.code,
    required this.result,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
      code: json['code'] as int,
      result: LoginResultModel.fromJson(json['result'] as Map<String, dynamic>),
    );
  }
}

class LoginResultModel {
  final String token;
  final bool authenticated;

  LoginResultModel({
    required this.token,
    required this.authenticated,
  });

  factory LoginResultModel.fromJson(Map<String, dynamic> json) {
    return LoginResultModel(
      token: json['token'] as String,
      authenticated: json['authenticated'] as bool,
    );
  }
}