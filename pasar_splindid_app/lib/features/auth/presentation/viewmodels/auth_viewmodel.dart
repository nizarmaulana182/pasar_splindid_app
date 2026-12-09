import 'package:flutter/foundation.dart';

import '../../domain/usecases/register_account.dart';
import '../../domain/usecases/sign_in.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel({required this.signIn, required this.registerAccount});

  final SignIn signIn;
  final RegisterAccount registerAccount;
  String? errorMessage;
  String? registeredEmail;
  String? registeredName;

  bool login(String email, String password) {
    final success = signIn.execute(email, password);
    errorMessage = success ? null : 'Email atau kata sandi tidak sesuai.';
    notifyListeners();
    return success;
  }

  bool register({
    required String name,
    required String email,
    required String password,
  }) {
    try {
      registerAccount.execute(name: name, email: email, password: password);
      registeredName = name.trim();
      registeredEmail = email.trim();
      errorMessage = null;
      notifyListeners();
      return true;
    } on ArgumentError catch (error) {
      errorMessage =
          error.message?.toString() ?? 'Data pendaftaran belum valid.';
    } on StateError catch (error) {
      errorMessage = error.message;
    }
    notifyListeners();
    return false;
  }
}
