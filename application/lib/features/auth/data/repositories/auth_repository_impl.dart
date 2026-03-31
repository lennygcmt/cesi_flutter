import 'package:mon_app/features/auth/data/datasources/auth_api_service.dart';
import 'package:mon_app/features/auth/domain/entities/user.dart';
import 'package:mon_app/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthApiService _apiService;

  AuthRepositoryImpl(this._apiService);

  @override
  Future<User> login({required String email, required String password}) async {
    final data = await _apiService.login(email: email, password: password);
    return User.fromJson(data);
  }

  @override
  Future<void> logout() async {
    await _apiService.logout();
  }
}
