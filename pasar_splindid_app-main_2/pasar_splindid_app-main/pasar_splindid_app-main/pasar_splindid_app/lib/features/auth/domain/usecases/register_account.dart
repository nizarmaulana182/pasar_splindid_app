import '../entities/account.dart';
import '../repositories/auth_repository.dart';

class RegisterAccount {
  const RegisterAccount(this.repository);
  final AuthRepository repository;

  void execute({
    required String name,
    required String email,
    required String password,
  }) {
    final cleanName = name.trim();
    final cleanEmail = email.trim();
    if (cleanName.isEmpty || !cleanEmail.contains('@') || password.length < 8) {
      throw ArgumentError('Data pendaftaran belum valid.');
    }
    if (repository.findByEmail(cleanEmail.toLowerCase()) != null) {
      throw StateError('Email sudah terdaftar.');
    }
    repository.save(
      Account(name: cleanName, email: cleanEmail, password: password),
    );
  }
}
