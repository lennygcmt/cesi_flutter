# Fiche 06 - Connexion à une API REST

## Concepts HTTP

### Les méthodes HTTP

| Méthode  | Usage                | Exemple               |
|----------|----------------------|-----------------------|
| `GET`    | Lire des données     | Récupérer des articles |
| `POST`   | Créer une ressource  | Créer un compte       |
| `PUT`    | Remplacer            | Modifier un article   |
| `PATCH`  | Modifier partiellement | Changer le titre    |
| `DELETE` | Supprimer            | Supprimer un article  |

### Les codes de réponse

| Code | Signification        |
|------|----------------------|
| 200  | OK                   |
| 201  | Créé                 |
| 400  | Requête invalide     |
| 401  | Non authentifié      |
| 403  | Interdit             |
| 404  | Non trouvé           |
| 500  | Erreur serveur       |

## Le package dio

`dio` est le client HTTP le plus populaire pour Flutter. Il offre des interceptors, la gestion des tokens, le timeout, etc.

### Installation

```yaml
# pubspec.yaml
dependencies:
  dio: ^5.4.0
```

### Requêtes de base

```dart
import 'package:dio/dio.dart';

final dio = Dio(BaseOptions(
  baseUrl: 'https://api.example.com',
  connectTimeout: const Duration(seconds: 10),
  receiveTimeout: const Duration(seconds: 10),
  headers: {
    'Content-Type': 'application/json',
  },
));

// GET
Future<List<Article>> getArticles() async {
  final response = await dio.get('/articles');
  // response.data contient le JSON déjà décodé
  final List<dynamic> data = response.data;
  return data.map((json) => Article.fromJson(json)).toList();
}

// GET avec paramètre
Future<Article> getArticle(String id) async {
  final response = await dio.get('/articles/$id');
  return Article.fromJson(response.data);
}

// POST
Future<Article> createArticle(String title, String content) async {
  final response = await dio.post('/articles', data: {
    'title': title,
    'content': content,
  });
  return Article.fromJson(response.data);
}

// PUT
Future<Article> updateArticle(String id, String title) async {
  final response = await dio.put('/articles/$id', data: {
    'title': title,
  });
  return Article.fromJson(response.data);
}

// DELETE
Future<void> deleteArticle(String id) async {
  await dio.delete('/articles/$id');
}
```

### Gestion des erreurs

```dart
Future<List<Article>> getArticles() async {
  try {
    final response = await dio.get('/articles');
    final List<dynamic> data = response.data;
    return data.map((json) => Article.fromJson(json)).toList();
  } on DioException catch (e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        throw Exception('Timeout : le serveur ne répond pas');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        if (statusCode == 401) {
          throw Exception('Non authentifié');
        } else if (statusCode == 404) {
          throw Exception('Ressource non trouvée');
        }
        throw Exception('Erreur serveur : $statusCode');
      case DioExceptionType.connectionError:
        throw Exception('Pas de connexion internet');
      default:
        throw Exception('Erreur inconnue');
    }
  }
}
```

## Sérialisation JSON

### Modèle de données

```dart
class Article {
  final String id;
  final String title;
  final String content;
  final DateTime createdAt;

  const Article({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
  });

  // Désérialisation : JSON -> Objet Dart
  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  // Sérialisation : Objet Dart -> JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
```

## Authentification par token

### Principe du flux d'authentification

```
1. Login (email + password) ──POST──> /auth/login
2. Le serveur retourne un token (JWT)
3. Stocker le token en local
4. Envoyer le token dans le header de chaque requête
   Authorization: Bearer <token>
5. Si le token expire (401) -> rediriger vers login
```

### Interceptor Dio pour le token

Un interceptor permet d'ajouter automatiquement le token à chaque requête et de gérer l'expiration.

```dart
class AuthInterceptor extends Interceptor {
  final TokenStorage tokenStorage;

  AuthInterceptor(this.tokenStorage);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await tokenStorage.getToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // Token expiré -> supprimer et rediriger
      await tokenStorage.deleteToken();
      // Gérer la redirection vers login via un callback ou un provider
    }
    handler.next(err);
  }
}

// Ajout de l'interceptor
dio.interceptors.add(AuthInterceptor(tokenStorage));
```

### Stockage sécurisé du token

```yaml
# pubspec.yaml
dependencies:
  flutter_secure_storage: ^9.0.0
```

```dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  final _storage = const FlutterSecureStorage();
  static const _tokenKey = 'auth_token';

  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<String?> getToken() async {
    return _storage.read(key: _tokenKey);
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }
}
```

### Service d'authentification complet

```dart
class AuthRepository {
  final Dio dio;
  final TokenStorage tokenStorage;

  AuthRepository({required this.dio, required this.tokenStorage});

  Future<String> login(String email, String password) async {
    try {
      final response = await dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      final token = response.data['token'] as String;
      await tokenStorage.saveToken(token);
      return token;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Email ou mot de passe incorrect');
      }
      throw Exception('Erreur de connexion');
    }
  }

  Future<void> logout() async {
    await tokenStorage.deleteToken();
  }

  Future<bool> isLoggedIn() async {
    final token = await tokenStorage.getToken();
    return token != null;
  }
}
```

## Intégration avec Provider

```dart
// Provider pour le stockage de token
Provider<TokenStorage>(
  create: (_) => TokenStorage(),
),

// Provider pour Dio
Provider<Dio>(
  create: (context) {
    final dio = Dio(BaseOptions(
      baseUrl: 'https://api.example.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));

    final tokenStorage = context.read<TokenStorage>();
    dio.interceptors.add(AuthInterceptor(tokenStorage));

    return dio;
  },
),

// Provider pour le repository d'authentification
Provider<AuthRepository>(
  create: (context) => AuthRepository(
    dio: context.read<Dio>(),
    tokenStorage: context.read<TokenStorage>(),
  ),
),

// Provider pour le repository d'articles
Provider<ArticleRepository>(
  create: (context) => ArticleRepository(dio: context.read<Dio>()),
),
```

## Points clés à retenir

- `dio` pour les requêtes HTTP (plus complet que le package `http`)
- Toujours gérer les erreurs (`DioException`)
- `fromJson` / `toJson` pour la sérialisation JSON
- Token stocké avec `flutter_secure_storage` (pas en clair !)
- Interceptor Dio pour ajouter le token automatiquement
- Gérer le 401 pour rediriger vers login quand le token expire
