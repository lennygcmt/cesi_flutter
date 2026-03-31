# Fiche 01 - Introduction au développement mobile

## Les approches du développement mobile

### Application native

Chaque plateforme a son propre langage et SDK.

| Plateforme | Langage        | IDE             |
|------------|----------------|-----------------|
| Android    | Kotlin / Java  | Android Studio  |
| iOS        | Swift / Obj-C  | Xcode           |

**Avantages** : performances optimales, accès complet aux APIs natives.
**Inconvénients** : deux codebases à maintenir, coût très élevé.

### Application hybride / WebView

Une application web encapsulée dans une coquille native (ex : Ionic, Cordova).

**Avantages** : un seul code (HTML/CSS/JS).
**Inconvénients** : performances limitées, UX non native.

### Application cross-platform

Un seul code source compilé vers chaque plateforme.

| Framework      | Langage    | Éditeur   |
|----------------|------------|-----------|
| **Flutter**    | Dart       | Google    |
| React Native   | JavaScript | Meta      |

**Avantages** : un seul code, performances proches du natif, UX native.
**Inconvénients** : dépendance au framework, certaines APIs natives nécessitent des plugins.

## Pourquoi Flutter ?

- **Un seul code** pour Android, iOS, Web, Desktop (Windows, macOS, Linux)
- **Hot Reload** : modifications visibles en temps réel sans perdre l'état de l'app
- **Écosystème riche** : +60 000 packages sur pub.dev
- **Grande communauté** et documentation excellente


## Installation

### Prérequis

- Git
- Un éditeur : **VS Code** (recommandé) ou Android Studio
- Extensions VS Code : `Flutter` et `Dart`

### Installer Flutter

```bash
# macOS (avec Homebrew)
brew install --cask flutter

# Ou manuellement : télécharger depuis https://flutter.dev/docs/get-started/install
# Extraire et ajouter au PATH

# Vérifier l'installation
flutter doctor
```

`flutter doctor` vérifie que tout est correctement installé et vous indique ce qui manque.

### Créer un premier projet

```bash
flutter create mon_premier_projet
cd mon_premier_projet
flutter run
```

## Structure d'un projet Flutter

```
mon_projet/
├── android/          # Code natif Android
├── ios/              # Code natif iOS
├── lib/              # Code Dart de l'application
│   └── main.dart     # Point d'entrée
├── test/             # Tests
├── pubspec.yaml      # Dépendances et configuration
└── pubspec.lock      # Versions verrouillées des dépendances
```

Le fichier `pubspec.yaml` est l'équivalent du `package.json` (Node.js) ou `composer.json` (PHP). C'est ici qu'on déclare les dépendances, les assets, et les métadonnées du projet.

## Points clés à retenir

- Flutter = framework cross-platform de Google, basé sur Dart
- Un seul code pour toutes les plateformes
- Hot Reload = itération rapide
- `flutter doctor` pour vérifier son environnement
- `pubspec.yaml` pour gérer les dépendances
