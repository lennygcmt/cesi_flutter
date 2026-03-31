# Fiche 09 - Formulaires et validation

## Le widget Form

Flutter fournit un système de formulaires avec validation intégrée.

### Structure de base

```dart
class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  // Clé pour identifier le formulaire
  final _formKey = GlobalKey<FormState>();

  // Contrôleurs pour lire les valeurs
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    // Toujours libérer les contrôleurs
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    // Valide tous les champs du formulaire
    if (_formKey.currentState!.validate()) {
      final email = _emailController.text;
      final password = _passwordController.text;
      // Envoyer les données...
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email),
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'L\'email est requis';
              }
              if (!value.contains('@')) {
                return 'Email invalide';
              }
              return null; // null = valide
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            decoration: const InputDecoration(
              labelText: 'Mot de passe',
              prefixIcon: Icon(Icons.lock),
              border: OutlineInputBorder(),
            ),
            obscureText: true,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Le mot de passe est requis';
              }
              if (value.length < 6) {
                return 'Minimum 6 caractères';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submit,
              child: const Text('Se connecter'),
            ),
          ),
        ],
      ),
    );
  }
}
```

## Validation

### Fonctions de validation courantes

```dart
String? validateEmail(String? value) {
  if (value == null || value.isEmpty) {
    return 'L\'email est requis';
  }
  final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  if (!regex.hasMatch(value)) {
    return 'Format d\'email invalide';
  }
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) {
    return 'Le mot de passe est requis';
  }
  if (value.length < 8) {
    return 'Minimum 8 caractères';
  }
  return null;
}

String? validateRequired(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Ce champ est requis';
  }
  return null;
}
```

### Validation en temps réel

```dart
Form(
  key: _formKey,
  autovalidateMode: AutovalidateMode.onUserInteraction,
  // Les erreurs s'affichent dès que l'utilisateur interagit
  child: Column(/* ... */),
)
```

## Gérer l'état du formulaire (chargement, erreurs)

### Avec un Controller (Provider)

```dart
// Le contrôleur gère l'état du login
class LoginController extends ChangeNotifier {
  final LoginWithEmailUseCase _loginUseCase;

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  LoginController(this._loginUseCase);

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _loginUseCase(email, password);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
```

### Dans le formulaire avec Consumer

```dart
class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LoginController>(
      builder: (context, controller, _) => Form(
        key: _formKey,
        child: Column(
          children: [
            if (controller.error != null)
              Text(
                controller.error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            // ... champs ...
            ElevatedButton(
              onPressed: controller.isLoading
                  ? null
                  : () async {
                      if (!_formKey.currentState!.validate()) return;
                      final success = await controller.login(
                        _emailController.text,
                        _passwordController.text,
                      );
                      if (success && context.mounted) {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const MainScreen()),
                          (route) => false,
                        );
                      }
                    },
              child: controller.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Se connecter'),
            ),
          ],
        ),
      ),
    );
  }
}
```

## Types de champs

### DropdownButtonFormField

```dart
DropdownButtonFormField<String>(
  decoration: const InputDecoration(
    labelText: 'Catégorie',
    border: OutlineInputBorder(),
  ),
  items: const [
    DropdownMenuItem(value: 'tech', child: Text('Technologie')),
    DropdownMenuItem(value: 'science', child: Text('Science')),
    DropdownMenuItem(value: 'sport', child: Text('Sport')),
  ],
  onChanged: (value) => setState(() => _category = value),
  validator: (value) => value == null ? 'Sélectionnez une catégorie' : null,
)
```

### Checkbox et Switch

```dart
CheckboxListTile(
  title: const Text('Accepter les conditions'),
  value: _accepted,
  onChanged: (value) => setState(() => _accepted = value ?? false),
)

SwitchListTile(
  title: const Text('Notifications'),
  value: _notifications,
  onChanged: (value) => setState(() => _notifications = value),
)
```

## Points clés à retenir

- `Form` + `GlobalKey<FormState>` pour la validation
- `TextFormField` avec `validator` pour chaque champ
- `_formKey.currentState!.validate()` déclenche la validation
- Toujours `dispose()` les `TextEditingController`
- `Consumer` pour wrapper le formulaire et réagir à l'état du controller
- Gérer le chargement (désactiver le bouton, afficher un spinner)
- Afficher les erreurs serveur dans l'UI
