# Fiche 04 - Navigation dans Flutter

## Concepts de base

Flutter utilise un système de **routes** basé sur une pile (stack). Chaque écran est une route empilée.

```
Pile de navigation :
  ┌──────────────┐
  │ Screen Detail│  <- Écran visible (top)
  ├──────────────┤
  │ Screen Liste │
  ├──────────────┤
  │    Home      │  <- Premier écran (bottom)
  └──────────────┘
```

## Navigation simple avec Navigator

### Naviguer vers un écran

```dart
// Push : ajouter un écran sur la pile
Navigator.of(context).push(
  MaterialPageRoute(
    builder: (context) => DetailScreen(id: 42),
  ),
);
```

### Revenir en arrière

```dart
// Pop : retirer l'écran actuel de la pile
Navigator.of(context).pop();
```

### Naviguer et remplacer l'écran actuel

```dart
// Remplace l'écran actuel (utile après un login)
Navigator.of(context).pushReplacement(
  MaterialPageRoute(
    builder: (context) => HomeScreen(),
  ),
);
```

### Vider la pile et naviguer

```dart
// Supprime toute la pile et met le nouvel écran (utile pour logout)
Navigator.of(context).pushAndRemoveUntil(
  MaterialPageRoute(builder: (context) => LoginScreen()),
  (route) => false, // Supprime toutes les routes précédentes
);
```

## Navigation avec des routes nommées

### Définir les routes

```dart
MaterialApp(
  initialRoute: '/',
  routes: {
    '/': (context) => HomeScreen(),
    '/articles': (context) => ArticlesScreen(),
    '/login': (context) => LoginScreen(),
    '/settings': (context) => SettingsScreen(),
  },
);
```

### Naviguer avec les noms

```dart
Navigator.of(context).pushNamed('/articles');
Navigator.of(context).pushReplacementNamed('/');
Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
```

## Bottom Navigation Bar

Pour avoir une barre de navigation persistante en bas de l'écran, on utilise un `Scaffold` avec un `bottomNavigationBar` et on gère l'index de l'onglet actif.

```dart
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    ArticlesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.article),
            label: 'Articles',
          ),
        ],
      ),
    );
  }
}
```

## Protection de routes (redirection)

On peut vérifier l'authentification avant d'afficher un écran en utilisant un widget qui redirige si l'utilisateur n'est pas connecté.

```dart
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final bool isConnected = authService.isConnected;

    return MaterialApp(
      // Si connecté -> MainScreen, sinon -> LoginScreen
      home: isConnected ? const MainScreen() : const LoginScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/profile': (context) => const ProfileScreen(),
      },
    );
  }
}
```

### Rediriger après le login

```dart
// Dans le LoginScreen, après un login réussi :
Navigator.of(context).pushAndRemoveUntil(
  MaterialPageRoute(builder: (context) => const MainScreen()),
  (route) => false, // Vide toute la pile
);
```

### Rediriger au logout

```dart
// Dans le bouton logout :
Navigator.of(context).pushAndRemoveUntil(
  MaterialPageRoute(builder: (context) => const LoginScreen()),
  (route) => false, // Vide toute la pile
);
```

## Passer des données entre les écrans

### Via le constructeur (recommandé)

```dart
// Définition de l'écran
class ArticleDetailScreen extends StatelessWidget {
  final int id;

  const ArticleDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Article $id')),
      body: Center(child: Text('Détail de l\'article $id')),
    );
  }
}

// Navigation
Navigator.of(context).push(
  MaterialPageRoute(
    builder: (context) => ArticleDetailScreen(id: 42),
  ),
);
```

### Passer un objet complet

```dart
// Navigation avec un objet
Navigator.of(context).push(
  MaterialPageRoute(
    builder: (context) => ArticleDetailScreen(article: monArticle),
  ),
);
```


## Points clés à retenir

- La navigation Flutter est basée sur une pile d'écrans
- `Navigator.push()` empile, `Navigator.pop()` dépile
- `pushReplacement` remplace l'écran actuel (utile après login)
- `pushAndRemoveUntil` vide la pile (utile pour login/logout)
- `Navigator.pushNamed()` et `Navigator.pushReplacementNamed()` pour les routes nommées
- `NavigationBar` dans un `Scaffold` pour la bottom navigation
