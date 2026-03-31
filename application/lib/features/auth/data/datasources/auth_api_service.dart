/// Service simulé (fake) pour l'authentification.
/// Remplacer par de vrais appels HTTP (Dio) pour une vraie API.
class AuthApiService {
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    // Simule un délai réseau
    await Future.delayed(const Duration(seconds: 1));

    // Simule une vérification des identifiants
    if (email == 'test@test.com' && password == 'password') {
      return {
        'id': '1',
        'email': email,
        'first_name': 'Jean',
        'last_name': 'Dupont',
        'token': 'fake-jwt-token-123',
      };
    }

    throw Exception('Email ou mot de passe incorrect');
  }

  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 300));
  }
}
