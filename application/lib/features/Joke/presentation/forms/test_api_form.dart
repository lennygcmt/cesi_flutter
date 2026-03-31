import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:mon_app/core/config.dart';

class TestApiForm extends StatefulWidget {
  const TestApiForm({super.key});

  @override
  State<TestApiForm> createState() => _TestApiFormState();
}

class _TestApiFormState extends State<TestApiForm> {
  final _dio = Dio();
  String? _joke;
  bool _isLoading = false;
  String? _error;

  Future<void> _fetchJoke() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await _dio.get(
        'https://api.api-ninjas.com/v1/jokes',
        options: Options(headers: {'X-Api-Key': AppConfig.apiNinjaKey}),
      );
      setState(() {
        _joke = response.data[0]['joke'];
      });
    } on DioException catch (e) {
      setState(() {
        _error = 'Erreur : ${e.message}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_joke != null)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _joke!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),

        if (_error != null)
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),

        const SizedBox(height: 32),

        ElevatedButton.icon(
          onPressed: _isLoading ? null : _fetchJoke,
          icon: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh),
          label: Text(_joke == null ? 'Charger une blague' : 'Nouvelle blague'),
        ),
      ],
    );
  }
}
