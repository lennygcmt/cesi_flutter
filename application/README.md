# Mon App - Projet Flutter de démarrage

## Prérequis

### 1. Installer Flutter

#### macOS

```bash
# Avec Homebrew
brew install flutter
```

#### Windows

1. Télécharger le SDK Flutter sur [flutter.dev/docs/get-started/install/windows](https://docs.flutter.dev/get-started/install/windows)
2. Extraire le zip dans un dossier (ex: `C:\flutter`)
3. Ajouter `C:\flutter\bin` au PATH système :
   - Rechercher "Variables d'environnement" dans Windows
   - Modifier la variable `Path` → Ajouter `C:\flutter\bin`
4. Redémarrer le terminal

#### Vérifier l'installation

```bash
flutter --version
```

### 2. Installer un éditeur

Installer **VS Code** puis ajouter les extensions :
- **Flutter** (par Dart Code)
- **Dart** (par Dart Code)

### 3. Installer un émulateur ou utiliser un appareil

#### Android

1. Installer [Android Studio](https://developer.android.com/studio)
2. Ouvrir Android Studio → More Actions → Virtual Device Manager
3. Créer un appareil (ex: Pixel 7, API 34)

#### iOS (macOS uniquement)

```bash
# Installer Xcode depuis l'App Store, puis :
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -runFirstLaunch
```

#### Chrome (le plus simple pour démarrer)

Flutter peut tourner dans Chrome, pas besoin d'émulateur :

```bash
flutter run -d chrome
```

### 4. Vérifier que tout est prêt

```bash
flutter doctor
```

Cette commande liste tout ce qui est installé et ce qui manque. Tout doit être coché en vert (au minimum Flutter et Chrome ou un émulateur).

## Lancer le projet

```bash
# Installer les dépendances
flutter pub get

# Lancer l'app
flutter run
```

Flutter vous demandera de choisir un appareil si plusieurs sont disponibles.

### Raccourcis utiles pendant le développement

| Touche | Action |
|--------|--------|
| `r` | Hot Reload (applique les changements instantanément) |
| `R` | Hot Restart (redémarre l'app) |
| `q` | Quitter |

## Structure du projet

```
application/
├── lib/                  # Code source de l'app
│   └── main.dart         # Point d'entrée
├── android/              # Configuration Android
├── ios/                  # Configuration iOS
├── web/                  # Configuration Web
├── test/                 # Tests
└── pubspec.yaml          # Dépendances et configuration
```

## Commandes utiles

```bash
# Ajouter un package
flutter pub add nom_du_package

# Installer les dépendances après modification du pubspec.yaml
flutter pub get

# Lancer sur un appareil spécifique
flutter devices              # Lister les appareils disponibles
flutter run -d chrome        # Lancer sur Chrome
flutter run -d emulator-5554 # Lancer sur un émulateur Android

# Analyser le code
flutter analyze
```
