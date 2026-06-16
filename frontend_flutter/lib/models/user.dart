class UserModel {
  final int id;
  final String name;
  final String email;
  final String role;
  final int? fornecedorId;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.fornecedorId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as int,
        name: json['name'] as String,
        email: json['email'] as String,
        role: json['role'] as String,
        fornecedorId: json['fornecedor_id'] as int?,
      );

  bool get isAdmin => role == 'ADMIN';
  bool get isBuyer => role == 'BUYER';
  bool get isSupplier => role == 'SUPPLIER';
}

class LoginResponse {
  final String accessToken;
  final UserModel user;

  const LoginResponse({required this.accessToken, required this.user});

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
        accessToken: json['access_token'] as String,
        user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      );
}
