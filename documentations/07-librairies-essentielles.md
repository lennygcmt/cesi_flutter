# Fiche 07 - Librairies essentielles Flutter

## Installer un package

Les packages Flutter sont disponibles sur [pub.dev](https://pub.dev).

```yaml
# pubspec.yaml
dependencies:
  nom_du_package: ^1.0.0
```

```bash
# Installer les dépendances
flutter pub get
```

### Versionning semver

```
^1.2.3
 │ │ │
 │ │ └── Patch : corrections de bugs
 │ └──── Minor : nouvelles fonctionnalités rétro-compatibles
 └────── Major : changements non rétro-compatibles

^1.2.3 signifie : >=1.2.3 et <2.0.0
```

## Vue d'ensemble des packages recommandés

| Catégorie | Package | Usage |
|-----------|---------|-------|
| État | `provider` | Gestion d'état |
| HTTP | `dio` | Client HTTP |
| Stockage local | `shared_preferences` | Clé-valeur simple |
| Stockage sécurisé | `flutter_secure_storage` | Stocker des tokens |
| UI | `google_fonts` | Polices Google |
| Icônes | `flutter_svg` | Afficher des SVG |
| Configuration | `flutter_dotenv` | Variables d'environnement |
| Dates/Nombres | `intl` | Formatage et internationalisation |

## provider

Gestion d'état avec `ChangeNotifier` et injection de dépendances.

```dart
// Voir fiche 05 pour les détails
ChangeNotifierProvider(
  create: (context) => CounterController(),
  child: const MyApp(),
);
```

## dio

Client HTTP avec interceptors, timeout, et gestion d'erreurs.

```dart
// Voir fiche 06 pour les détails
final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
```

## shared_preferences

Stockage local simple (clé-valeur) pour les préférences utilisateur.

```yaml
dependencies:
  shared_preferences: ^2.2.0
```

```dart
import 'package:shared_preferences/shared_preferences.dart';

// Sauvegarder
final prefs = await SharedPreferences.getInstance();
await prefs.setString('theme', 'dark');
await prefs.setBool('notifications', true);
await prefs.setInt('fontSize', 16);

// Lire
final theme = prefs.getString('theme') ?? 'light';
final notifs = prefs.getBool('notifications') ?? true;

// Supprimer
await prefs.remove('theme');
```

> `shared_preferences` n'est PAS sécurisé. Ne stockez jamais de tokens ou mots de passe dedans. Utilisez `flutter_secure_storage` pour les données sensibles.

## google_fonts

Utiliser les polices Google sans les télécharger manuellement.

```yaml
dependencies:
  google_fonts: ^6.1.0
```

```dart
import 'package:google_fonts/google_fonts.dart';

// Sur un texte
Text(
  'Hello',
  style: GoogleFonts.poppins(
    fontSize: 24,
    fontWeight: FontWeight.bold,
  ),
)

// Sur tout le thème
MaterialApp(
  theme: ThemeData(
    textTheme: GoogleFonts.poppinsTextTheme(),
  ),
)
```

## flutter_svg

Afficher des fichiers SVG.

```yaml
dependencies:
  flutter_svg: ^2.0.0
```

```dart
import 'package:flutter_svg/flutter_svg.dart';

SvgPicture.asset(
  'assets/icons/logo.svg',
  width: 48,
  height: 48,
)
```

## flutter_dotenv

Charger des variables d'environnement depuis un fichier `.env` (clés d'API, URL de serveur, etc.).

```yaml
dependencies:
  flutter_dotenv: ^5.2.1
```

```
# .env
API_BASE_URL=https://api.example.com
API_KEY=ma_cle_secrete
```

```yaml
# pubspec.yaml — déclarer le .env dans les assets
flutter:
  assets:
    - .env
```

```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

// Charger le .env au démarrage de l'app
Future<void> main() async {
  await dotenv.load(fileName: '.env');
  runApp(const MyApp());
}

// Lire une variable
final baseUrl = dotenv.env['API_BASE_URL']!;
final apiKey = dotenv.env['API_KEY']!;
```

> Ajoutez `.env` dans votre `.gitignore` pour ne pas commiter vos secrets.

## intl

Formatage de dates, nombres et internationalisation.

```yaml
dependencies:
  intl: ^0.19.0
```

```dart
import 'package:intl/intl.dart';

// Dates
final formatter = DateFormat('dd/MM/yyyy');
print(formatter.format(DateTime.now())); // 05/03/2026

final formatterComplet = DateFormat.yMMMMd('fr_FR');
print(formatterComplet.format(DateTime.now())); // 5 mars 2026

// Nombres
final prix = NumberFormat.currency(locale: 'fr_FR', symbol: 'EUR');
print(prix.format(1234.56)); // 1 234,56 EUR
```

## Points clés à retenir

- Toujours vérifier la popularité et la maintenance d'un package sur pub.dev
- `flutter pub get` après chaque modification du `pubspec.yaml`
- `shared_preferences` pour les préférences, `flutter_secure_storage` pour les secrets
