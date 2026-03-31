import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mon_app/core/di.dart';
import 'package:mon_app/core/theme/app_theme.dart';
import 'package:mon_app/features/auth/presentation/screens/login_screen.dart';
import 'package:mon_app/features/auth/presentation/screens/register_screen.dart';
import 'package:mon_app/features/home/presentation/screens/home_screen.dart';
import 'package:mon_app/features/Joke/presentation/screens/test_api_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [...DependencyInjection.allProviders],
      child: MaterialApp(
        title: 'Mon App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: '/login',
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/home': (context) => const HomeScreen(),
          '/test-api': (context) => const TestApiScreen(),
        },
      ),
    );
  }
}
