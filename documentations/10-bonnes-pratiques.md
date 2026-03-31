# Fiche 10 - Bonnes pratiques Flutter

## Organisation du code

### Nommage

| Élément | Convention | Exemple |
|---------|-----------|---------|
| Fichiers | snake_case | `article_card.dart` |
| Classes | PascalCase | `ArticleCard` |
| Variables, fonctions | camelCase | `articleCount`, `getArticles()` |
| Constantes | camelCase | `defaultPadding` |
| Éléments privés | préfixe `_` | `_buildHeader()` |

### Un widget par fichier

Chaque widget réutilisable doit être dans son propre fichier. Éviter les fichiers avec 500+ lignes.

```
# Bien
widgets/
  article_card.dart
  article_list.dart
  loading_indicator.dart

# À éviter
widgets.dart  # Un seul fichier avec tout dedans
```

### Décomposer les gros widgets

Si une méthode `build()` dépasse ~80 lignes, extraire des sous-widgets.

```dart
// Plutôt que tout mettre dans un seul build()
class ArticleScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Article')),
      body: Column(
        children: [
          _ArticleHeader(article: article),  // Widget séparé
          _ArticleBody(article: article),    // Widget séparé
          _ArticleActions(article: article), // Widget séparé
        ],
      ),
    );
  }
}
```

## Performance

### Utiliser `const` partout où c'est possible

```dart
// Bien : le widget ne sera pas reconstruit inutilement
const SizedBox(height: 16)
const Text('Titre')
const Icon(Icons.home)
const EdgeInsets.all(16)

// Le constructeur const sur vos widgets
class MonWidget extends StatelessWidget {
  const MonWidget({super.key}); // const constructor
  // ...
}
```

### ListView.builder pour les listes

```dart
// Bien : ne construit que les éléments visibles
ListView.builder(
  itemCount: articles.length,
  itemBuilder: (context, index) => ArticleCard(article: articles[index]),
)

// À éviter pour les grandes listes : construit TOUS les éléments
ListView(
  children: articles.map((a) => ArticleCard(article: a)).toList(),
)
```

### Éviter les rebuilds inutiles

```dart
// Problème : tout le widget se reconstruit quand le compteur change
class MonEcran extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final counter = context.watch<CounterController>().count;
    return Column(
      children: [
        const HeaderWidget(),    // Reconstruit inutilement
        Text('$counter'),       // Seul élément qui change
        const FooterWidget(),    // Reconstruit inutilement
      ],
    );
  }
}

// Solution : isoler la partie qui change avec Consumer
class MonEcran extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const HeaderWidget(),    // Pas reconstruit
        Consumer<CounterController>(
          builder: (context, controller, _) => Text('${controller.count}'),
        ),
        const FooterWidget(),    // Pas reconstruit
      ],
    );
  }
}
```

## Gestion des erreurs

### Toujours catcher les erreurs async

```dart
Future<void> loadData() async {
  _isLoading = true;
  _error = null;
  notifyListeners();

  try {
    _articles = await _repository.getArticles();
  } catch (e) {
    _error = e.toString();
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}
```

### Afficher les erreurs à l'utilisateur

```dart
// Avec un SnackBar
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text('Erreur : $message'),
    action: SnackBarAction(
      label: 'Réessayer',
      onPressed: () => context.read<ArticlesController>().loadArticles(),
    ),
  ),
);
```

## Thème et style

### Utiliser le thème plutôt que des valeurs en dur

```dart
// À éviter
Text(
  'Titre',
  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
)

// Bien : utiliser le thème
Text(
  'Titre',
  style: Theme.of(context).textTheme.headlineSmall,
)

// Couleurs du thème
Container(
  color: Theme.of(context).colorScheme.primary,
)
```

### Définir un thème centralisé

```dart
final appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
  useMaterial3: true,
  inputDecorationTheme: const InputDecorationTheme(
    border: OutlineInputBorder(),
    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      minimumSize: const Size(double.infinity, 48),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),
  ),
);
```

## Sécurité

### Ne jamais stocker de secrets en dur

```dart
// INTERDIT
const apiKey = 'sk-1234567890';

// Bien : utiliser flutter_dotenv
final apiUrl = dotenv.env['API_URL']!;
```

### Valider les entrées utilisateur

Toujours valider côté client ET côté serveur. La validation côté client est pour l'UX, la validation côté serveur est pour la sécurité.

## Conventions Provider

### context.watch dans build, context.read dans les callbacks

```dart
@override
Widget build(BuildContext context) {
  // WATCH pour les données réactives (dans build)
  final controller = context.watch<ArticlesController>();

  return ElevatedButton(
    // READ pour les actions (dans les callbacks)
    onPressed: () => context.read<ArticlesController>().loadArticles(),
    child: Text('Rafraîchir'),
  );
}
```

## Checklist avant de livrer

- [ ] Pas de `print()` en production (utiliser un logger)
- [ ] Gestion des erreurs sur tous les appels async
- [ ] Pas de secrets dans le code source
- [ ] `const` constructors utilisés partout où possible
- [ ] Pas de widget de 500+ lignes
- [ ] Thème utilisé au lieu de styles en dur
- [ ] `ListView.builder` pour les listes dynamiques
- [ ] Controllers disposés dans `dispose()`
- [ ] Validation des formulaires
- [ ] États de chargement et d'erreur gérés dans l'UI

## Points clés à retenir

- Nommage cohérent : snake_case pour les fichiers, PascalCase pour les classes
- `const` partout pour optimiser les performances
- Décomposer les gros widgets en sous-widgets
- Utiliser le thème de l'app, pas de valeurs en dur
- Toujours gérer loading + erreur + data
- Un widget = un fichier
- `context.watch` dans build, `context.read` dans les callbacks
