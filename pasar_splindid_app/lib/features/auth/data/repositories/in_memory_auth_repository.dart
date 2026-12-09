import '../../domain/entities/account.dart';
import '../../domain/repositories/auth_repository.dart';

class InMemoryAuthRepository implements AuthRepository {
  final Map<String, Account> _accounts = {
    'demo@pasarsplendid.id': const Account(
      name: 'Aulia Putri',
      email: 'demo@pasarsplendid.id',
      password: 'splendid123',
    ),
  };

  @override
  Account? findByEmail(String email) => _accounts[email.toLowerCase()];

  @override
  void save(Account account) =>
      _accounts[account.email.toLowerCase()] = account;
}
