import '../repositories/auth_repository.dart';

class SignIn {
  const SignIn(this.repository);
  final AuthRepository repository;

  bool execute(String email, String password) {
    final account = repository.findByEmail(email.trim().toLowerCase());
    return account != null && account.password == password;
  }
}
