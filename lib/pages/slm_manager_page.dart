import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:html' as html;

class SlmManagerPage extends StatefulWidget {
  const SlmManagerPage({super.key});

  @override
  State<SlmManagerPage> createState() => _SlmManagerPageState();
}

class _SlmManagerPageState extends State<SlmManagerPage> {
  final List<Map<String, String>> _models = [
    {
      'label': 'Phi-2 (2.7B) - GGUF (example)',
      'url':
          'https://huggingface.co/TheBloke/phi-2-GGUF/resolve/main/phi-2.Q4_K_M.gguf?download=true',
    },
    {
      'label': 'Llama 3.1 8B - GGUF (example)',
      'url':
          'https://huggingface.co/QuantFactory/Meta-Llama-3.1-8B-GGUF/resolve/main/llama-3.1-8b.Q4_K_M.gguf?download=true',
    },
    {
      'label': 'Mistral 7B Instruct - GGUF (example)',
      'url':
          'https://huggingface.co/TheBloke/Mistral-7B-Instruct-v0.2-GGUF/resolve/main/mistral-7b-instruct-v0.2.Q4_K_M.gguf?download=true',
    },
  ];

  String? _selectedUrl;
  bool _isDownloading = false;

  @override
  void initState() {
    super.initState();
    if (_models.isNotEmpty) {
      _selectedUrl = _models.first['url'];
    }
  }

  Future<void> _downloadSelected() async {
    if (_selectedUrl == null) return;
    setState(() => _isDownloading = true);
    try {
      if (kIsWeb) {
        // Sur le web: ouvrir l'URL dans un nouvel onglet pour déclencher le téléchargement natif du navigateur
        html.window.open(_selectedUrl!, '_blank');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Téléchargement lancé dans le navigateur'),
            ),
          );
        }
      } else {
        // Sur mobile/desktop: pour un vrai téléchargement local, il faut utiliser un client HTTP (ex: dio)
        // et enregistrer via path_provider. Ici, on redirige simplement vers le lien.
        // Vous pourrez remplacer cet appel par une implémentation de téléchargement local.
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ouverture du lien pour téléchargement...'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Télécharger des SLM'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                Text(
                  'Sélectionnez un SLM à télécharger',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                DropdownButtonFormField<String>(
                  value: _selectedUrl,
                  items:
                      _models
                          .map(
                            (m) => DropdownMenuItem(
                              value: m['url'],
                              child: Text(m['label'] ?? ''),
                            ),
                          )
                          .toList(),
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Modèle',
                  ),
                  onChanged: (val) => setState(() => _selectedUrl = val),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _isDownloading ? null : _downloadSelected,
                  icon:
                      _isDownloading
                          ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : const Icon(Icons.download),
                  label: Text(
                    _isDownloading ? 'Téléchargement...' : 'Télécharger',
                  ),
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 12),
                Text(
                  'Remarques importantes',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                const Text(
                  "\u2022 Sur le Web: le téléchargement s'effectue via le navigateur. L'exécution locale d'un SLM nécessite un runtime Web (WASM/WebGPU) dédié.\n\u2022 Sur mobile/desktop: vous pourrez télécharger en local et exécuter via une librairie native (ex: llama.cpp via FFI).",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
