import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:mon_app/features/auth/data/datasources/auth_api_service.dart';
import 'package:mon_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mon_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:mon_app/features/auth/domain/usecases/login.dart';
import 'package:mon_app/features/auth/domain/usecases/logout.dart';
import 'package:mon_app/features/auth/presentation/controllers/auth_controller.dart';

class AuthDependencyInjection {
  static List<SingleChildWidget> get allProviders => [
        ...serviceProviders,
        ...repositoryProviders,
        ...useCaseProviders,
        ...controllerProviders,
      ];

  static List<SingleChildWidget> get serviceProviders => [
        Provider<AuthApiService>(
          create: (_) => AuthApiService(),
        ),
      ];

  static List<SingleChildWidget> get repositoryProviders => [
        Provider<AuthRepository>(
          create: (context) => AuthRepositoryImpl(
            context.read<AuthApiService>(),
          ),
        ),
      ];

  static List<SingleChildWidget> get useCaseProviders => [
        Provider<LoginUseCase>(
          create: (context) => LoginUseCase(context.read<AuthRepository>()),
        ),
        Provider<LogoutUseCase>(
          create: (context) => LogoutUseCase(context.read<AuthRepository>()),
        ),
      ];

  static List<SingleChildWidget> get controllerProviders => [
        ChangeNotifierProvider<AuthController>(
          create: (context) => AuthController(
            context.read<LoginUseCase>(),
            context.read<LogoutUseCase>(),
          ),
        ),
      ];
}
