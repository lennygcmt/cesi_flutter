# Fiche 05 - Gestion de l'état

## Qu'est-ce que l'état ?

L'**état** d'une application, c'est l'ensemble des données qui peuvent changer au fil du temps et qui influencent l'affichage : l'utilisateur connecté, la liste d'articles chargée, le thème sélectionné, etc.

### Deux types d'état

| Type | Description | Exemple |
|------|-------------|---------|
| **État local** | Propre à un seul widget | Le texte d'un champ, un onglet sélectionné |
| **État global** | Partagé entre plusieurs widgets/écrans | L'utilisateur connecté, le panier d'achat |

## État local : setState

Pour un état simple, local à un widget, `setState` suffit.

```dart
class ToggleButton extends StatefulWidget {
  const ToggleButton({super.key});

  @override
  State<ToggleButton> createState() => _ToggleButtonState();
}

class _ToggleButtonState extends State<ToggleButton> {
  bool _active = false;

  @override
  Widget build(BuildContext context) {
    return Switch(
      value: _active,
      onChanged: (value) {
        setState(() {
          _active = value;
        });
      },
    );
  }
}
```

**Limites de setState** : quand l'état doit être partagé entre plusieurs widgets éloignés dans l'arbre, `setState` devient insuffisant.

## Provider : partager l'état entre les widgets

`Provider` est un package simple et efficace pour partager l'état dans l'arbre de widgets. Il s'appuie sur `ChangeNotifier` pour notifier les widgets quand l'état change.

### Installation

```yaml
# pubspec.yaml
dependencies:
  provider: ^6.1.5
```

### ChangeNotifier : la base

Un `ChangeNotifier` est une classe qui contient l'état et la logique. Elle appelle `notifyListeners()` pour prévenir les widgets qu'ils doivent se reconstruire.

```dart
class CounterController extends ChangeNotifier {
  int _count = 0;

  int get count => _count;

  void increment() {
    _count++;
    notifyListeners(); // Prévient les widgets abonnés
  }

  void decrement() {
    _count--;
    notifyListeners();
  }

  void reset() {
    _count = 0;
    notifyListeners();
  }
}
```

### Fournir un ChangeNotifier à l'arbre de widgets

On enveloppe l'application (ou une partie) avec un `ChangeNotifierProvider` :

```dart
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => CounterController(),
      child: const MyApp(),
    ),
  );
}
```

### Plusieurs providers : MultiProvider

```dart
void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => ArticlesController()),
      ],
      child: const MyApp(),
    ),
  );
}
```

### Consommer un provider dans un widget

#### Avec Consumer (recommandé)

`Consumer` reconstruit uniquement la portion de l'arbre concernée quand l'état change.

```dart
class CounterScreen extends StatelessWidget {
  const CounterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Consumer<CounterController>(
          builder: (context, controller, child) {
            return Text('Compteur : ${controller.count}');
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // read : lecture ponctuelle, pas de reconstruction
          context.read<CounterController>().increment();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

#### Avec context.watch et context.read

```dart
@override
Widget build(BuildContext context) {
  // watch : le widget se reconstruit quand la valeur change
  final controller = context.watch<CounterController>();

  return ElevatedButton(
    onPressed: () {
      // read : lecture ponctuelle (dans les callbacks)
      context.read<CounterController>().increment();
    },
    child: Text('${controller.count}'),
  );
}
```

### context.watch vs context.read

| Méthode | Usage | Reconstruction ? |
|---------|-------|------------------|
| `context.watch<T>()` | Dans `build()`, lecture réactive | Oui |
| `context.read<T>()` | Dans les callbacks, lecture ponctuelle | Non |
| `Consumer<T>` | Dans `build()`, reconstruction ciblée | Oui (partielle) |

> **Règle simple** : `watch` dans `build()`, `read` dans les callbacks (`onPressed`, `onTap`, etc.).

## Exemple concret : authentification

```dart
// Le contrôleur d'authentification
class AuthController extends ChangeNotifier {
  String? _token;
  String? _email;

  String? get token => _token;
  String? get email => _email;
  bool get isLoggedIn => _token != null;

  final AuthRepository _authRepository;

  AuthController(this._authRepository);

  Future<void> login(String email, String password) async {
    _token = await _authRepository.login(email, password);
    _email = email;
    notifyListeners();
  }

  void logout() {
    _token = null;
    _email = null;
    notifyListeners();
  }
}
```

### Utilisation dans un widget

```dart
class LoginForm extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<AuthController>(
      builder: (context, auth, child) {
        if (auth.isLoggedIn) {
          return Text('Connecté en tant que ${auth.email}');
        }

        return ElevatedButton(
          onPressed: () async {
            await context.read<AuthController>().login(email, password);
          },
          child: const Text('Se connecter'),
        );
      },
    );
  }
}
```

## Gérer les états de chargement

Un pattern courant est d'ajouter un booléen `isLoading` dans le contrôleur :

```dart
class ArticlesController extends ChangeNotifier {
  final ArticleRepository _repository;
  List<Article> _articles = [];
  bool _isLoading = false;
  String? _error;

  List<Article> get articles => _articles;
  bool get isLoading => _isLoading;
  String? get error => _error;

  ArticlesController(this._repository);

  Future<void> loadArticles() async {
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
}
```

### Dans le widget

```dart
class ArticlesScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<ArticlesController>(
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
            return ListTile(title: Text(controller.articles[index].title));
          },
        );
      },
    );
  }
}
```

## Points clés à retenir

- `setState` pour l'état local simple
- `Provider` + `ChangeNotifier` pour l'état partagé et la logique métier
- `MultiProvider` à la racine de l'app pour fournir plusieurs contrôleurs
- `Consumer<T>` pour reconstruire uniquement la portion concernée
- `context.watch` dans `build()`, `context.read` dans les callbacks
- `notifyListeners()` pour déclencher la reconstruction des widgets abonnés
