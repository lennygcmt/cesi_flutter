# Fiche 02 - Les bases de Dart

Dart est le langage utilisé par Flutter. C'est un langage typé, orienté objet, développé par Google.

## Variables et types

### Déclaration

```dart
// Type explicite
String name = 'Alice';
int age = 22;
double height = 1.75;
bool isStudent = true;

// Inférence de type avec var
var city = 'Paris'; // Dart infère le type String

// Constantes
final birthDate = DateTime.now(); // Valeur assignée une seule fois (runtime)
const pi = 3.14159;              // Valeur connue à la compilation
```

### Différence entre `final` et `const`

- `final` : la variable ne peut être réassignée, mais sa valeur peut être calculée à l'exécution
- `const` : la valeur doit être connue à la compilation

```dart
final now = DateTime.now(); // OK
// const now = DateTime.now(); // ERREUR : pas connu à la compilation
```

## Null Safety

Dart est **null safe** par défaut. Une variable ne peut pas être `null` sauf si vous le déclarez explicitement.

```dart
String name = 'Alice';    // Ne peut PAS être null
String? firstName;         // Peut être null (nullable)

// Accès sécurisé
print(firstName?.length);   // Affiche null si firstName est null
print(firstName!.length);   // Force l'accès (crash si null !)

// Valeur par défaut
String display = firstName ?? 'Inconnu';
```

## Collections

### List (tableau)

```dart
List<String> fruits = ['pomme', 'banane', 'orange'];
var numbers = [1, 2, 3]; // List<int> inféré

fruits.add('kiwi');
fruits.remove('banane');
print(fruits.length);    // 3
print(fruits[0]);        // pomme
```

### Map (dictionnaire)

```dart
Map<String, int> ages = {
  'Alice': 22,
  'Bob': 25,
};

ages['Charlie'] = 30;
print(ages['Alice']);    // 22
```

## Fonctions

```dart
// Fonction typée
int addition(int a, int b) {
  return a + b;
}

// Fonction fléchée (une seule expression)
int multiplication(int a, int b) => a * b;

// Paramètres nommés (optionnels par défaut)
void greet({required String name, int? age}) {
  print('Bonjour $name');
  if (age != null) {
    print('Vous avez $age ans');
  }
}

greet(name: 'Alice', age: 22);
greet(name: 'Bob');

// Paramètres avec valeur par défaut
void configure({String theme = 'clair', bool notifications = true}) {
  print('Theme: $theme, Notifications: $notifications');
}
```

## Structures de contrôle

```dart
// Conditions
if (age >= 18) {
  print('Majeur');
} else if (age >= 16) {
  print('Presque majeur');
} else {
  print('Mineur');
}

// Switch
switch (role) {
  case 'admin':
    print('Administrateur');
    break;
  case 'user':
    print('Utilisateur');
    break;
  default:
    print('Rôle inconnu');
}

// Boucles
for (var i = 0; i < 5; i++) {
  print(i);
}

for (var fruit in fruits) {
  print(fruit);
}

fruits.forEach((fruit) => print(fruit));
```

## Classes et objets

```dart
class User {
  final String name;
  final String email;
  int age;

  // Constructeur classique
  User({
    required this.name,
    required this.email,
    this.age = 0,
  });

  // Constructeur nommé
  User.fromJson(Map<String, dynamic> json)
      : name = json['name'],
        email = json['email'],
        age = json['age'] ?? 0;

  // Méthode
  String introduce() {
    return 'Je suis $name, $age ans ($email)';
  }

  @override
  String toString() => 'User($name, $email)';
}

// Utilisation
final alice = User(name: 'Alice', email: 'alice@mail.com', age: 22);
print(alice.introduce());

final bob = User.fromJson({'name': 'Bob', 'email': 'bob@mail.com', 'age': 30});
```

## Héritage et classes abstraites

```dart
// Classe abstraite (ne peut pas être instanciée)
abstract class Animal {
  String name;

  Animal(this.name);

  void crier(); // Méthode abstraite : doit être implémentée
}

class Chien extends Animal {
  Chien(String name) : super(name);

  @override
  void crier() => print('$name fait : Wouf !');
}

class Chat extends Animal {
  Chat(String name) : super(name);

  @override
  void crier() => print('$name fait : Miaou !');
}
```

## Enums

```dart
enum Status { pending, inProgress, completed, error }

Status status = Status.inProgress;

// Enum enrichi (Dart 3+)
enum Couleur {
  rouge('Rouge', '#FF0000'),
  vert('Vert', '#00FF00'),
  bleu('Bleu', '#0000FF');

  final String label;
  final String hex;

  const Couleur(this.label, this.hex);
}

print(Couleur.rouge.label); // Rouge
```

## Programmation asynchrone

Les opérations réseau, fichier ou base de données sont asynchrones en Dart.

```dart
// Future = une valeur qui sera disponible plus tard
Future<String> fetchData() async {
  // Simule un appel réseau de 2 secondes
  await Future.delayed(Duration(seconds: 2));
  return 'Données reçues';
}

// Utilisation
void main() async {
  print('Chargement...');
  final data = await fetchData();
  print(data); // Affiche après 2 secondes

  // Gestion d'erreurs
  try {
    final result = await fetchData();
    print(result);
  } catch (e) {
    print('Erreur : $e');
  }
}
```

## String interpolation

```dart
String name = 'Alice';
int age = 22;

print('Bonjour $name');           // Variable simple
print('Age: ${age + 1}');         // Expression
print('Nom en majuscules: ${name.toUpperCase()}');
```

## Extensions

```dart
extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}

print('flutter'.capitalize()); // Flutter
```

## Points clés à retenir

- Dart est typé et null safe (`String?` pour les types nullables)
- `final` = assignée une fois, `const` = connu à la compilation
- Paramètres nommés avec `{}`, obligatoires avec `required`
- `async` / `await` pour la programmation asynchrone
- Les classes utilisent des constructeurs nommés et la syntaxe `this.param`
