import 'package:flutter/foundation.dart';
import 'package:mon_app/features/auth/domain/entities/user.dart';
import 'package:mon_app/features/auth/domain/usecases/login.dart';
import 'package:mon_app/features/auth/domain/usecases/logout.dart';

class AuthController extends ChangeNotifier {
  final LoginUseCase _loginUseCase;
  final LogoutUseCase _logoutUseCase;

  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;

  AuthController(this._loginUseCase, this._logoutUseCase);

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _loginUseCase(email: email, password: password);
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _logoutUseCase();
    _user = null;
    notifyListeners();
  }
}
