// lib/features/auth/models/register_response_model.dart

class RegisterResponseModel {
  final int code;
  final UserDataModel result;

  RegisterResponseModel({
    required this.code,
    required this.result,
  });

  factory RegisterResponseModel.fromJson(Map<String, dynamic> json) {
    return RegisterResponseModel(
      code: json['code'] as int,
      result: UserDataModel.fromJson(json['result'] as Map<String, dynamic>),
    );
  }
}

class UserDataModel {
  final String id;
  final String username;
  final String name;
  final String email;
  final String dob;
  // final String? joinDate; // 'join' field was null in your example, making it nullable

  UserDataModel({
    required this.id,
    required this.username,
    required this.name,
    required this.email,
    required this.dob,
    // this.joinDate,
  });

  factory UserDataModel.fromJson(Map<String, dynamic> json) {
    return UserDataModel(
      id: json['id'] as String,
      username: json['username'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      dob: json['dob'] as String,
      // joinDate: json['join'] as String?, // Handle null
    );
  }
}