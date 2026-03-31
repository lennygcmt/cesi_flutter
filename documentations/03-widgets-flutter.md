# Fiche 03 - Les Widgets Flutter

## Tout est Widget

En Flutter, **tout est un widget**. Un bouton, un texte, un padding, une colonne, un écran entier : ce sont tous des widgets. L'UI est un arbre de widgets imbriqués.

```
MaterialApp
  └── Scaffold
       ├── AppBar
       │    └── Text('Mon App')
       └── Body
            └── Column
                 ├── Text('Bonjour')
                 ├── SizedBox(height: 16)
                 └── ElevatedButton
                      └── Text('Cliquer')
```

## StatelessWidget vs StatefulWidget

### StatelessWidget

Widget **sans état interne**. Son affichage dépend uniquement des paramètres reçus.

```dart
class Greeting extends StatelessWidget {
  final String name;

  const Greeting({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Text('Bonjour $name');
  }
}
```

### StatefulWidget

Widget **avec un état interne** qui peut changer. Quand l'état change, le widget se reconstruit.

```dart
class Counter extends StatefulWidget {
  const Counter({super.key});

  @override
  State<Counter> createState() => _CounterState();
}

class _CounterState extends State<Counter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('Compteur : $_count'),
        ElevatedButton(
          onPressed: () {
            setState(() {
              _count++;
            });
          },
          child: const Text('Incrémenter'),
        ),
      ],
    );
  }
}
```

`setState()` notifie Flutter que l'état a changé et qu'il faut reconstruire le widget.

## Widgets de mise en page (Layout)

### Column et Row

```dart
// Disposition verticale
Column(
  mainAxisAlignment: MainAxisAlignment.center,     // Axe principal (vertical)
  crossAxisAlignment: CrossAxisAlignment.start,    // Axe secondaire (horizontal)
  children: [
    Text('Ligne 1'),
    Text('Ligne 2'),
    Text('Ligne 3'),
  ],
)

// Disposition horizontale
Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    Icon(Icons.home),
    Icon(Icons.search),
    Icon(Icons.person),
  ],
)
```

### Expanded et Flexible

```dart
Row(
  children: [
    Expanded(
      flex: 2, // Prend 2/3 de l'espace
      child: Container(color: Colors.red),
    ),
    Expanded(
      flex: 1, // Prend 1/3 de l'espace
      child: Container(color: Colors.blue),
    ),
  ],
)
```

### Stack (superposition)

```dart
Stack(
  children: [
    Image.network('https://example.com/image.jpg'),
    Positioned(
      bottom: 16,
      left: 16,
      child: Text('Titre sur l\'image'),
    ),
  ],
)
```

## Widgets de contenu

### Text

```dart
Text(
  'Hello Flutter',
  style: TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: Colors.blue,
  ),
  textAlign: TextAlign.center,
  maxLines: 2,
  overflow: TextOverflow.ellipsis,
)
```

### Image

```dart
// Depuis le réseau
Image.network(
  'https://example.com/image.jpg',
  width: 200,
  height: 200,
  fit: BoxFit.cover,
)

// Depuis les assets locaux (déclarer dans pubspec.yaml)
Image.asset('assets/images/logo.png')
```

### Icon

```dart
Icon(
  Icons.favorite,
  color: Colors.red,
  size: 32,
)
```

## Widgets d'espacement et de décoration

### SizedBox

```dart
// Espacement fixe
SizedBox(height: 16) // Espace vertical
SizedBox(width: 8)   // Espace horizontal
```

### Padding

```dart
Padding(
  padding: EdgeInsets.all(16),           // Tous les côtés
  // padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  // padding: EdgeInsets.only(left: 16, top: 8),
  child: Text('Avec du padding'),
)
```

### Container

Widget polyvalent : taille, couleur, padding, margin, décoration.

```dart
Container(
  width: 200,
  height: 100,
  padding: EdgeInsets.all(16),
  margin: EdgeInsets.all(8),
  decoration: BoxDecoration(
    color: Colors.blue,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: Colors.black26,
        blurRadius: 4,
        offset: Offset(0, 2),
      ),
    ],
  ),
  child: Text('Container décoré'),
)
```

### Card

```dart
Card(
  elevation: 4,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  ),
  child: Padding(
    padding: EdgeInsets.all(16),
    child: Text('Contenu de la carte'),
  ),
)
```

## Widgets interactifs

### Boutons

```dart
// Bouton plein
ElevatedButton(
  onPressed: () => print('Clique'),
  child: Text('Valider'),
)

// Bouton texte
TextButton(
  onPressed: () => print('Clique'),
  child: Text('Annuler'),
)

// Bouton contour
OutlinedButton(
  onPressed: () => print('Clique'),
  child: Text('Détails'),
)

// Bouton icône
IconButton(
  onPressed: () => print('Clique'),
  icon: Icon(Icons.favorite),
)
```

### Champs de saisie

```dart
// Champ texte simple
TextField(
  decoration: InputDecoration(
    labelText: 'Email',
    hintText: 'votre@email.com',
    prefixIcon: Icon(Icons.email),
    border: OutlineInputBorder(),
  ),
  onChanged: (value) => print(value),
)

// Avec un contrôleur (pour lire/modifier la valeur)
final controller = TextEditingController();

TextField(
  controller: controller,
  obscureText: true, // Pour les mots de passe
  decoration: InputDecoration(
    labelText: 'Mot de passe',
  ),
)

// Lire la valeur
print(controller.text);
```

### GestureDetector

```dart
GestureDetector(
  onTap: () => print('Tap'),
  onLongPress: () => print('Long press'),
  child: Container(
    padding: EdgeInsets.all(16),
    color: Colors.grey[200],
    child: Text('Zone cliquable'),
  ),
)
```

## Widgets de liste

### ListView

```dart
// Liste statique
ListView(
  children: [
    ListTile(title: Text('Élément 1')),
    ListTile(title: Text('Élément 2')),
    ListTile(title: Text('Élément 3')),
  ],
)

// Liste dynamique avec builder (performant pour les grandes listes)
ListView.builder(
  itemCount: articles.length,
  itemBuilder: (context, index) {
    final article = articles[index];
    return ListTile(
      leading: Icon(Icons.article),
      title: Text(article.title),
      subtitle: Text(article.description),
      trailing: Icon(Icons.chevron_right),
      onTap: () => print('Article: ${article.title}'),
    );
  },
)
```

### ListView.separated

```dart
ListView.separated(
  itemCount: articles.length,
  separatorBuilder: (context, index) => Divider(),
  itemBuilder: (context, index) {
    return ListTile(title: Text(articles[index].title));
  },
)
```

## Scaffold : la structure d'un écran

```dart
Scaffold(
  appBar: AppBar(
    title: Text('Mon Écran'),
    actions: [
      IconButton(
        icon: Icon(Icons.settings),
        onPressed: () {},
      ),
    ],
  ),
  body: Center(
    child: Text('Contenu de l\'écran'),
  ),
  floatingActionButton: FloatingActionButton(
    onPressed: () {},
    child: Icon(Icons.add),
  ),
  bottomNavigationBar: BottomNavigationBar(
    items: [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
      BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Articles'),
    ],
  ),
)
```

## SingleChildScrollView

Rend un contenu scrollable quand il dépasse l'écran.

```dart
SingleChildScrollView(
  padding: EdgeInsets.all(16),
  child: Column(
    children: [
      // Beaucoup de contenu...
    ],
  ),
)
```

## Points clés à retenir

- Tout est widget : l'UI est un arbre de widgets imbriqués
- `StatelessWidget` = pas d'état, `StatefulWidget` = état mutable avec `setState()`
- `Column` = vertical, `Row` = horizontal, `Stack` = superposition
- `ListView.builder` pour les listes dynamiques (performant)
- `Scaffold` structure un écran (AppBar, body, FAB, bottom nav)
- `Container` est le widget polyvalent pour décoration et dimensionnement
