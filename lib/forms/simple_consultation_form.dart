import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../models/consultation_model.dart';
import '../services/web_storage_service.dart';

class SimpleConsultationForm extends StatefulWidget {
  const SimpleConsultationForm({super.key});

  @override
  State<SimpleConsultationForm> createState() => _SimpleConsultationFormState();
}

class _SimpleConsultationFormState extends State<SimpleConsultationForm> {
  final PageController _pageController = PageController();
  final TextEditingController _textController = TextEditingController();
  final SpeechToText _speech = SpeechToText();

  int _currentStep = 0;
  bool _isListening = false;
  String _recognizedText = '';
  Map<String, dynamic> _formData = {};

  final List<Map<String, dynamic>> _steps = [
    {
      'title': 'Nom et prénom du patient',
      'field': 'nom_prenom',
      'icon': Icons.person,
      'hint': 'Dictez le nom et prénom du patient',
      'required': true,
      'isDropdown': false,
      'keyboardType': TextInputType.text,
      'maxLines': 1,
    },
    {
      'title': 'Âge',
      'field': 'age',
      'icon': Icons.cake,
      'hint': 'Dictez l\'âge du patient',
      'required': true,
      'isDropdown': false,
      'keyboardType': TextInputType.number,
      'maxLines': 1,
    },
    {
      'title': 'Sexe',
      'field': 'sexe',
      'icon': Icons.person_outline,
      'hint': 'Sélectionnez le sexe',
      'required': true,
      'isDropdown': true,
      'options': ['Homme', 'Femme'],
    },
    {
      'title': 'Date de naissance',
      'field': 'date_naissance',
      'icon': Icons.calendar_today,
      'hint': 'Dictez la date de naissance (ex: 15 10 1986)',
      'required': true,
      'isDropdown': false,
      'keyboardType': TextInputType.datetime,
      'maxLines': 1,
    },
    {
      'title': 'Poids',
      'field': 'poids',
      'icon': Icons.monitor_weight,
      'hint': 'Dictez le poids en kg',
      'required': true,
      'isDropdown': false,
      'keyboardType': TextInputType.number,
      'maxLines': 1,
    },
    {
      'title': 'Taille',
      'field': 'taille',
      'icon': Icons.height,
      'hint': 'Dictez la taille en cm',
      'required': true,
      'isDropdown': false,
      'keyboardType': TextInputType.number,
      'maxLines': 1,
    },
    {
      'title': 'Motif de consultation',
      'field': 'motif',
      'icon': Icons.medical_services,
      'hint': 'Dictez le motif de consultation',
      'required': true,
      'isDropdown': false,
      'keyboardType': TextInputType.text,
      'maxLines': 3,
    },
    {
      'title': 'Antécédents médicaux',
      'field': 'antecedents',
      'icon': Icons.history,
      'hint': 'Dictez les antécédents médicaux',
      'required': false,
      'isDropdown': false,
      'keyboardType': TextInputType.text,
      'maxLines': 5,
    },
    {
      'title': 'Traitements en cours',
      'field': 'traitements',
      'icon': Icons.medication,
      'hint': 'Dictez les traitements en cours',
      'required': false,
      'isDropdown': false,
      'keyboardType': TextInputType.text,
      'maxLines': 3,
    },
    {
      'title': 'Allergies',
      'field': 'allergies',
      'icon': Icons.warning,
      'hint': 'Dictez les allergies connues',
      'required': false,
      'isDropdown': false,
      'keyboardType': TextInputType.text,
      'maxLines': 3,
    },
  ];

  @override
  void initState() {
    super.initState();
    _initializeSpeech();
  }

  @override
  void dispose() {
    _textController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _initializeSpeech() async {
    bool available = await _speech.initialize();
    if (available && mounted) {
      // Démarrer la dictée automatiquement seulement si le premier champ n'est pas un dropdown
      if (_steps.isNotEmpty && _steps[0]['isDropdown'] != true) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            _startListening();
          }
        });
      }
    }
  }

  String _formatDate(String input) {
    // Nettoyer l'entrée (enlever les espaces et caractères non numériques sauf /)
    String cleaned = input.replaceAll(RegExp(r'[^\d/]'), '');

    // Si c'est déjà au format JJ/MM/AAAA, le retourner
    if (RegExp(r'^\d{2}/\d{2}/\d{4}$').hasMatch(cleaned)) {
      return cleaned;
    }

    // Extraire les chiffres
    String digits = cleaned.replaceAll('/', '');

    if (digits.length >= 8) {
      // Format: JJMMAAAA
      return '${digits.substring(0, 2)}/${digits.substring(2, 4)}/${digits.substring(4)}';
    } else if (digits.length >= 6) {
      // Format: JJMMAA
      String currentYear = DateTime.now().year.toString();
      return '${digits.substring(0, 2)}/${digits.substring(2, 4)}/$currentYear';
    } else if (digits.length >= 4) {
      // Format: JJMM
      String currentYear = DateTime.now().year.toString();
      return '${digits.substring(0, 2)}/${digits.substring(2)}/$currentYear';
    }

    return input; // Retourner l'original si on ne peut pas formater
  }

  void _nextStep() {
    // Arrêter la dictée en cours si elle est active
    _stopListening();

    if (_currentStep < _steps.length - 1) {
      setState(() => _currentStep++);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );

      // Réinitialiser complètement le contrôleur de texte
      _textController.clear();
      _recognizedText = '';

      // Démarrer la dictée seulement si ce n'est pas un dropdown
      final nextStep = _steps[_currentStep];
      if (nextStep['isDropdown'] != true) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            _startListening();
          }
        });
      }
    } else {
      _submit();
    }
  }

  void _prevStep() {
    // Arrêter la dictée en cours si elle est active
    _stopListening();

    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );

      // Restaurer la valeur précédente
      final previousValue = _formData[_steps[_currentStep]['field']] ?? '';
      _textController.text = previousValue;
      _recognizedText = previousValue;

      // Démarrer la dictée seulement si ce n'est pas un dropdown
      final currentStep = _steps[_currentStep];
      if (currentStep['isDropdown'] != true) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            _startListening();
          }
        });
      }
    }
  }

  Future<void> _startListening() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        // Capturer l'étape active au démarrage pour éviter d'écrire dans le mauvais champ
        final int capturedStepIndex = _currentStep;
        final String capturedField = _steps[capturedStepIndex]['field'];
        _speech.listen(
          onResult: (result) {
            // Ignorer les résultats arrivés en retard si on a changé d'étape
            if (_currentStep != capturedStepIndex ||
                _steps[_currentStep]['field'] != capturedField) {
              return;
            }
            setState(() {
              _recognizedText = result.recognizedWords;
              String processedText = _recognizedText;

              // Formater la date si c'est le champ date de naissance
              if (capturedField == 'date_naissance') {
                processedText = _formatDate(_recognizedText);
              }

              _formData[capturedField] = processedText;
              _textController.text = processedText;
            });
          },
          onSoundLevelChange: (level) {
            // Optionnel : pour des effets visuels
          },
        );
      }
    } else {
      _stopListening();
    }
  }

  void _stopListening() {
    if (_isListening) {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  Future<void> _submit() async {
    // Arrêter la dictée avant la soumission
    _stopListening();

    try {
      final consultation = ConsultationModel.fromFormData(_formData);
      final storageService = WebStorageService();
      await storageService.insertConsultation(consultation);

      if (mounted) {
        showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text('Succès'),
                content: const Text('Consultation enregistrée avec succès !'),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pop();
                    },
                    child: const Text('OK'),
                  ),
                ],
              ),
        );
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text('Erreur'),
                content: Text('Erreur lors de l\'enregistrement: $e'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('OK'),
                  ),
                ],
              ),
        );
      }
    }
  }

  Widget _buildCurrentStep() {
    final step = _steps[_currentStep];
    final currentValue = _formData[step['field']] ?? '';

    if (step['isDropdown'] == true) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            step['icon'],
            size: 80,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 30),
          Text(
            step['title'],
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: 300,
            child: DropdownButtonFormField<String>(
              value:
                  currentValue.isNotEmpty &&
                          (step['options'] as List<String>).contains(
                            currentValue,
                          )
                      ? currentValue
                      : null,
              decoration: InputDecoration(
                labelText: step['title'],
                hintText: step['hint'],
                border: const OutlineInputBorder(),
                prefixIcon: Icon(step['icon']),
              ),
              items:
                  (step['options'] as List<String>)
                      .map(
                        (option) => DropdownMenuItem(
                          value: option,
                          child: Text(option),
                        ),
                      )
                      .toList(),
              onChanged: (value) {
                setState(() {
                  _formData[step['field']] = value;
                });
              },
              validator: (value) {
                if (step['required'] == true &&
                    (value == null || value.isEmpty)) {
                  return 'Ce champ est obligatoire';
                }
                return null;
              },
            ),
          ),
        ],
      );
    } else {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            step['icon'],
            size: 80,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 30),
          Text(
            step['title'],
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: 300,
            child: TextFormField(
              controller: _textController,
              keyboardType: step['keyboardType'],
              // Champs longs autosize
              minLines:
                  (step['field'] == 'motif' ||
                          step['field'] == 'antecedents' ||
                          step['field'] == 'traitements' ||
                          step['field'] == 'allergies')
                      ? 3
                      : 1,
              maxLines:
                  (step['field'] == 'motif' ||
                          step['field'] == 'antecedents' ||
                          step['field'] == 'traitements' ||
                          step['field'] == 'allergies')
                      ? null
                      : 1,
              decoration: InputDecoration(
                labelText: step['title'],
                hintText: step['hint'],
                border: const OutlineInputBorder(),
                prefixIcon: Icon(step['icon']),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isListening ? Icons.mic : Icons.mic_none,
                    color: _isListening ? Colors.red : Colors.grey,
                  ),
                  onPressed: _startListening,
                ),
              ),
              onChanged: (value) {
                _formData[step['field']] = value;
              },
              validator: (value) {
                if (step['required'] == true &&
                    (value == null || value.isEmpty)) {
                  return 'Ce champ est obligatoire';
                }
                return null;
              },
            ),
          ),
        ],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consultation Anesthésiste'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          // Indicateur de progression
          Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: (_currentStep + 1) / _steps.length,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  '${_currentStep + 1}/${_steps.length}',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),

          // Contenu de l'étape
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _steps.length,
              itemBuilder: (context, index) {
                return Container(
                  padding: const EdgeInsets.all(20),
                  child: _buildCurrentStep(),
                );
              },
            ),
          ),

          // Boutons de navigation
          Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton.icon(
                  onPressed: _currentStep > 0 ? _prevStep : null,
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Précédent'),
                ),
                ElevatedButton.icon(
                  onPressed: _nextStep,
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(
                    _currentStep == _steps.length - 1 ? 'Terminer' : 'Suivant',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
