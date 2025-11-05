class AuthModel {
  final String email;
  final String password;

  const AuthModel({required this.email, required this.password});

  bool isMatch(String inputEmail, String inputPassword) {
    return email == inputEmail && password == inputPassword;
  }
}
