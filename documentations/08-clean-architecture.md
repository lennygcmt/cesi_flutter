# Fiche 08 - Clean Architecture par features

## Pourquoi une architecture ?

Sans architecture, un projet grandit en "spaghetti code" :
- Logique métier mêlée à l'UI
- Impossible de tester
- Modifications dans un fichier qui cassent un autre
- Difficile à maintenir en équipe

L'architecture sépare les responsabilités pour rendre le code **maintenable, testable et évolutif**.

## Clean Architecture : les couches

```
┌──────────────────────────────────────────────┐
│              Presentation                    │
│   (Screens, Widgets, Controllers)            │
├──────────────────────────────────────────────┤
│               Domain (métier)                │
│      (Entities, Repositories abstraits,      │
│       Use Cases)                             │
├──────────────────────────────────────────────┤
│                  Data                        │
│   (Repositories impl, Data Sources)          │
└──────────────────────────────────────────────┘
```

### Presentation

- **Ce qu'on voit** : écrans, widgets, formulaires
- **Controllers** (`ChangeNotifier`) pour l'état de l'UI
- Dépend de Domain, jamais de Data

### Domain

- **Le cœur métier** de l'application
- **Entities** : les objets métier purs (pas de JSON, pas de Flutter)
- **Repositories abstraits** : des interfaces que Data implémentera
- **Use Cases** : les actions métier (login, récupérer des articles, etc.)
- Ne dépend de rien

### Data

- **L'accès aux données** : API, base de données, stockage local
- **Repositories concrets** : implémentent les interfaces de Domain
- **Data Sources** : classes qui font les appels HTTP ou BDD
- Dépend de Domain (pour implémenter les interfaces)

## Organisation par features

Plutôt qu'organiser par type de fichier (tous les modèles ensemble, tous les écrans ensemble), on organise **par feature** (fonctionnalité).

### Structure recommandée

```
lib/
├── main.dart
├── core/                            # Code partagé entre features
│   ├── bootstrap/
│   │   └── app.dart                 # MaterialApp, thème, MultiProvider
│   ├── di.dart                      # Injection de dépendances globale
│   ├── network/
│   │   ├── dio_client.dart          # Configuration Dio
│   │   └── auth_interceptor.dart    # Interceptor d'authentification
│   ├── storage/
│   │   └── token_storage.dart       # Stockage du token
│   ├── theme/
│   │   └── app_theme.dart           # Thème de l'app
│   └── widgets/
│       ├── app_error_widget.dart    # Widget d'erreur réutilisable
│       └── loading_widget.dart      # Widget de chargement
│
├── features/
│   ├── auth/
│   │   ├── auth_di.dart             # Injection de dépendances de la feature
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   └── auth_api_service.dart
│   │   │   └── repositories/
│   │   │       └── auth_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── user.dart
│   │   │   ├── repositories/
│   │   │   │   └── auth_repository.dart
│   │   │   └── usecases/
│   │   │       └── login_with_email.dart
│   │   └── presentation/
│   │       ├── controllers/
│   │       │   └── login_controller.dart
│   │       ├── screens/
│   │       │   └── login_screen.dart
│   │       └── widgets/
│   │           └── login_form.dart
│   │
│   ├── articles/
│   │   ├── articles_di.dart
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   └── article_api_service.dart
│   │   │   └── repositories/
│   │   │       └── article_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── article.dart
│   │   │   ├── repositories/
│   │   │   │   └── article_repository.dart
│   │   │   └── usecases/
│   │   │       └── get_articles.dart
│   │   └── presentation/
│   │       ├── controllers/
│   │       │   └── articles_controller.dart
│   │       ├── screens/
│   │       │   ├── articles_screen.dart
│   │       │   └── article_detail_screen.dart
│   │       └── widgets/
│   │           └── article_card.dart
│   │
│   ├── home/
│   │   └── presentation/
│   │       └── screens/
│   │           └── home_screen.dart
│   │
│   ├── profile/
│   │   └── ...
│   │
│   └── settings/
│       └── ...
```

## Exemple concret : feature Articles

### 1. Domain - Entity

```dart
// lib/features/articles/domain/entities/article.dart

class Article {
  final String id;
  final String title;
  final String content;
  final String author;
  final DateTime createdAt;

  const Article({
    required this.id,
    required this.title,
    required this.content,
    required this.author,
    required this.createdAt,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      author: json['author'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
```

### 2. Domain - Repository abstrait

```dart
// lib/features/articles/domain/repositories/article_repository.dart

abstract class ArticleRepository {
  Future<List<Article>> getArticles();
  Future<Article> getArticle(String id);
  Future<Article> createArticle({
    required String title,
    required String content,
  });
  Future<void> deleteArticle(String id);
}
```

### 3. Domain - Use Case

```dart
// lib/features/articles/domain/usecases/get_articles.dart

class GetArticlesUseCase {
  final ArticleRepository _repository;

  GetArticlesUseCase(this._repository);

  Future<List<Article>> call() async {
    return _repository.getArticles();
  }
}
```

### 4. Data - DataSource

```dart
// lib/features/articles/data/datasources/article_api_service.dart

class ArticleApiService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://api.example.com',
  ));

  Future<List<Article>> getArticles() async {
    final response = await _dio.get('/articles');
    final List<dynamic> data = response.data;
    return data.map((json) => Article.fromJson(json)).toList();
  }

  Future<Article> getArticle(String id) async {
    final response = await _dio.get('/articles/$id');
    return Article.fromJson(response.data);
  }

  Future<Article> createArticle(Map<String, dynamic> data) async {
    final response = await _dio.post('/articles', data: data);
    return Article.fromJson(response.data);
  }

  Future<void> deleteArticle(String id) async {
    await _dio.delete('/articles/$id');
  }
}
```

### 5. Data - Repository implémentation

```dart
// lib/features/articles/data/repositories/article_repository_impl.dart

class ArticleRepositoryImpl implements ArticleRepository {
  final ArticleApiService apiService;

  ArticleRepositoryImpl(this.apiService);

  @override
  Future<List<Article>> getArticles() async {
    return apiService.getArticles();
  }

  @override
  Future<Article> getArticle(String id) async {
    return apiService.getArticle(id);
  }

  @override
  Future<Article> createArticle({
    required String title,
    required String content,
  }) async {
    return apiService.createArticle({
      'title': title,
      'content': content,
    });
  }

  @override
  Future<void> deleteArticle(String id) async {
    await apiService.deleteArticle(id);
  }
}
```

### 6. Injection de dépendances de la feature

```dart
// lib/features/articles/articles_di.dart

class ArticlesDependencyInjection {
  static List<SingleChildWidget> get allProviders => [
    ...serviceProviders,
    ...repositoryProviders,
    ...useCaseProviders,
    ...controllerProviders,
  ];

  static get serviceProviders => [
    Provider<ArticleApiService>(
      create: (_) => ArticleApiService(),
    ),
  ];

  static get repositoryProviders => [
    Provider<ArticleRepository>(
      create: (context) => ArticleRepositoryImpl(context.read<ArticleApiService>()),
    ),
  ];

  static get useCaseProviders => [
    Provider<GetArticlesUseCase>(
      create: (context) => GetArticlesUseCase(context.read<ArticleRepository>()),
    ),
  ];

  static get controllerProviders => [
    ChangeNotifierProvider(
      create: (context) => ArticlesController(context.read<GetArticlesUseCase>()),
    ),
  ];
}
```

### 7. Presentation - Controller

```dart
// lib/features/articles/presentation/controllers/articles_controller.dart

class ArticlesController extends ChangeNotifier {
  final GetArticlesUseCase _getArticles;

  List<Article> _articles = [];
  bool _isLoading = false;
  String? _error;

  List<Article> get articles => _articles;
  bool get isLoading => _isLoading;
  String? get error => _error;

  ArticlesController(this._getArticles);

  Future<void> loadArticles() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _articles = await _getArticles();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
```

### 8. Presentation - Screen

```dart
// lib/features/articles/presentation/screens/articles_screen.dart

class ArticlesScreen extends StatelessWidget {
  const ArticlesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Articles')),
      body: Consumer<ArticlesController>(
        builder: (context, controller, child) {
          if (controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.error != null) {
            return Center(child: Text('Erreur : ${controller.error}'));
          }

          return ListView.builder(
            itemCount: controller.articles.length,
            itemBuilder: (context, index) {
              final article = controller.articles[index];
              return ArticleCard(
                article: article,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ArticleDetailScreen(id: article.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
```

## Flux des données

```
┌──────────────────── Presentation ────────────────────┐
│                                                      │
│   Screen ──Consumer──> Controller                    │
│                                                      │
└───────────────────────────┼──────────────────────────┘
                            │ appelle
┌──────────────────────── Domain ──────────────────────┐
│                           │                          │
│                       Use Case                       │
│                           │                          │
│                    Repository (abstrait)             │
│                                                      │
└───────────────────────────┼──────────────────────────┘
                            │ implémenté par
┌──────────────────────── Data ────────────────────────┐
│                           │                          │
│                   Repository (impl)                  │
│                           │                          │
│                      DataSource                      │
│                           │                          │
│                     HTTP → API                       │
│                           │                          │
│                  JSON → Entity (fromJson)            │
│                                                      │
└──────────────────────────────────────────────────────┘
```

## Points clés à retenir

- Organiser par **feature**, pas par type de fichier
- 3 couches : **Presentation** → **Domain** → **Data**
- **Domain** ne dépend de rien (pas de Flutter, pas de Dio, pas de JSON)
- Repository abstrait dans Domain, implémentation dans Data
- `fromJson` directement dans l'Entity
- Fichier `_di.dart` par feature pour l'injection de dépendances
- Les controllers appellent les use cases, jamais les datasources directement
