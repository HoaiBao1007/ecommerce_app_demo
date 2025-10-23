// lib/features/auth/models/register_request_model.dart

class RegisterRequestModel {
  final String username;
  final String password;
  final String name;
  final String email;
  final String dob; // Date of birth, format "YYYY-MM-DD"

  RegisterRequestModel({
    required this.username,
    required this.password,
    required this.name,
    required this.email,
    required this.dob,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
      'name': name,
      'email': email,
      'dob': dob,
    };
  }
}