class AuthModel {
  final String email;
  final String password;
  final String name;

  AuthModel({required this.email, required this.password, required this.name});
  Map<String, dynamic> toJson() => {
    'email': email,
    'password': password,
    'name': name,
  };
}
