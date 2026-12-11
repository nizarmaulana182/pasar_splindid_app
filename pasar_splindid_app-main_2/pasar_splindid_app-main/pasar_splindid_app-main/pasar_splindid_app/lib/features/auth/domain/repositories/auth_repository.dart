import '../entities/account.dart';

abstract interface class AuthRepository {
  Account? findByEmail(String email);
  void save(Account account);
}
