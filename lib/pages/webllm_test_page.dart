import 'dart:async';
import 'dart:js' as js;
import 'dart:js_util' as jsu;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class WebLlmTestPage extends StatefulWidget {
  const WebLlmTestPage({super.key});

  @override
  State<WebLlmTestPage> createState() => _WebLlmTestPageState();
}

class _WebLlmTestPageState extends State<WebLlmTestPage> {
  final TextEditingController _promptController = TextEditingController(
    text: 'Explique-moi brièvement ce qu\'est l\'anesthésie.',
  );
  final TextEditingController _outputController = TextEditingController();
  bool _initializing = false;
  bool _ready = false;
  String? _error;
  String _model = 'Mistral-7B-Instruct-v0.2-q4f16_1-MLC';

  final List<String> _availableModels = const [
    'Mistral-7B-Instruct-v0.2-q4f16_1-MLC',
    'Qwen2-0.5B-Instruct-q4f16_1-MLC',
    'Phi-2-q4f16_1-MLC',
  ];

  Future<void> _initWebLlm() async {
    if (!kIsWeb) {
      setState(() => _error = 'WebLLM est uniquement disponible sur Web.');
      return;
    }
    setState(() {
      _initializing = true;
      _error = null;
    });
    try {
      // Vérifier la disponibilité des fonctions JS
      if (!jsu.hasProperty(js.context, 'webllmInit')) {
        setState(
          () => _error = 'webllmInit non trouvé. Vérifiez web/index.html',
        );
        return;
      }
      final promise = jsu.callMethod(js.context, 'webllmInit', [_model]);
      final success = await jsu.promiseToFuture<bool>(promise);
      setState(() => _ready = success);
      if (!success) {
        setState(() => _error = 'Échec d\'initialisation WebLLM');
      }
    } catch (e) {
      setState(() => _error = 'Erreur init: $e');
    } finally {
      setState(() => _initializing = false);
    }
  }

  Future<void> _generate() async {
    if (!_ready) return;
    setState(() => _outputController.text = 'Génération en cours...');
    try {
      if (!jsu.hasProperty(js.context, 'webllmGenerate')) {
        setState(() => _outputController.text = 'webllmGenerate non trouvé');
        return;
      }
      final promise = jsu.callMethod(js.context, 'webllmGenerate', [
        _promptController.text,
      ]);
      final result = await jsu.promiseToFuture<String>(promise);
      setState(() => _outputController.text = result);
    } catch (e) {
      setState(() => _outputController.text = 'Erreur: $e');
    }
  }

  @override
  void dispose() {
    _promptController.dispose();
    _outputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test WebLLM (Web)'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _model,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: 'Modèle WebLLM',
                        ),
                        items:
                            _availableModels
                                .map(
                                  (m) => DropdownMenuItem(
                                    value: m,
                                    child: Text(m),
                                  ),
                                )
                                .toList(),
                        onChanged: (m) => setState(() => _model = m ?? _model),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _initializing ? null : _initWebLlm,
                      child: Text(
                        _ready
                            ? 'Réinitialiser'
                            : (_initializing ? 'Chargement...' : 'Initialiser'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_error != null)
                  Text(_error!, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _promptController,
                  minLines: 3,
                  maxLines: null,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Prompt',
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _ready ? _generate : null,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Générer'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _outputController,
                  minLines: 6,
                  maxLines: null,
                  readOnly: true,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Sortie',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
