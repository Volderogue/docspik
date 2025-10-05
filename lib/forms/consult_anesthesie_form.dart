import 'package:flutter/material.dart';
import '../models/consultation_model.dart';
import '../services/web_storage_service.dart';

class ConsultAnesthesieForm extends StatefulWidget {
  const ConsultAnesthesieForm({Key? key}) : super(key: key);

  @override
  State<ConsultAnesthesieForm> createState() => _ConsultAnesthesieFormState();
}

class _ConsultAnesthesieFormState extends State<ConsultAnesthesieForm> {
  final PageController _pageController = PageController();
  int _currentStep = 0;

  // Stockage simple des données (à améliorer selon besoins)
  final Map<String, dynamic> _formData = {};

  final _formKeys = List<GlobalKey<FormState>>.generate(
    6,
    (_) => GlobalKey<FormState>(),
  );

  // Pour chaque étape, on sauvegarde et on transmet data
  void _nextStep() {
    final form = _formKeys[_currentStep].currentState;
    if (form?.validate() ?? false) {
      form?.save();
      setState(() {
        if (_currentStep < 5) _currentStep++;
      });
      _pageController.nextPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.previousPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    }
  }

  Future<void> _submit() async {
    final form = _formKeys[_currentStep].currentState;
    if (form?.validate() ?? false) {
      form?.save();

      try {
        final consultation = ConsultationModel.fromFormData(_formData);
        final storageService = WebStorageService();
        await storageService.insertConsultation(consultation);

        if (mounted) {
          showDialog(
            context: context,
            builder:
                (_) => AlertDialog(
                  title: const Text('Succès'),
                  content: const Text(
                    'La consultation a été enregistrée avec succès !',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Fermer la dialog
                        Navigator.of(
                          context,
                        ).pop(); // Retourner à la page d'accueil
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
                (_) => AlertDialog(
                  title: const Text('Erreur'),
                  content: Text('Erreur lors de l\'enregistrement : $e'),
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
  }

  List<Widget> _buildSteps() {
    return [
      _EtapeInformationsPatient(
        formKey: _formKeys[0],
        onSaved: (data) => _formData.addAll(data),
      ),
      _EtapeAntecedentsMedicaux(
        formKey: _formKeys[1],
        onSaved: (data) => _formData.addAll(data),
      ),
      _EtapeTraitementsEnCours(
        formKey: _formKeys[2],
        onSaved: (data) => _formData.addAll(data),
      ),
      _EtapeExamenClinique(
        formKey: _formKeys[3],
        onSaved: (data) => _formData.addAll(data),
      ),
      _EtapeBilanBiologique(
        formKey: _formKeys[4],
        onSaved: (data) => _formData.addAll(data),
      ),
      _EtapeConclusionPlan(
        formKey: _formKeys[5],
        onSaved: (data) => _formData.addAll(data),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final steps = _buildSteps();
    final stepNames = [
      'Informations Patient',
      'Antécédents',
      'Traitements',
      'Examen Clinique',
      'Bilan Biologique',
      'Conclusion',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Consultation Anesthésiste'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Indicateur de progression amélioré
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Étape ${_currentStep + 1} sur ${steps.length}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${((_currentStep + 1) / steps.length * 100).round()}%',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: (_currentStep + 1) / steps.length,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).primaryColor,
                  ),
                  minHeight: 8,
                ),
                const SizedBox(height: 8),
                Text(
                  stepNames[_currentStep],
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          // Contenu du formulaire
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: steps,
              onPageChanged: (index) => setState(() => _currentStep = index),
            ),
          ),
          // Boutons de navigation améliorés
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                if (_currentStep > 0)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _prevStep,
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Précédent'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                if (_currentStep > 0) const SizedBox(width: 16),
                Expanded(
                  flex: _currentStep == 0 ? 1 : 1,
                  child: ElevatedButton.icon(
                    onPressed:
                        _currentStep < steps.length - 1 ? _nextStep : _submit,
                    icon: Icon(
                      _currentStep < steps.length - 1
                          ? Icons.arrow_forward
                          : Icons.save,
                    ),
                    label: Text(
                      _currentStep < steps.length - 1
                          ? 'Suivant'
                          : 'Enregistrer',
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                    ),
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

// Etape 1 : Informations Patient
class _EtapeInformationsPatient extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final Function(Map<String, dynamic>) onSaved;
  const _EtapeInformationsPatient({
    required this.formKey,
    required this.onSaved,
  });

  @override
  State<_EtapeInformationsPatient> createState() =>
      _EtapeInformationsPatientState();
}

class _EtapeInformationsPatientState extends State<_EtapeInformationsPatient> {
  final Map<String, dynamic> _tempData = {};
  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.person,
                        size: 28,
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Informations Patient',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Nom *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.badge),
                    ),
                    style: const TextStyle(fontSize: 16),
                    onSaved: (v) => _tempData['nom'] = v,
                    validator:
                        (v) => (v == null || v.isEmpty) ? 'Champ requis' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Prénom',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    style: const TextStyle(fontSize: 16),
                    onSaved: (v) => _tempData['prenom'] = v,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Date de naissance',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_today),
                      hintText: 'JJ/MM/AAAA',
                    ),
                    style: const TextStyle(fontSize: 16),
                    onSaved: (v) => _tempData['date_naissance'] = v,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Sexe',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.wc),
                    ),
                    style: const TextStyle(fontSize: 16),
                    items: const [
                      DropdownMenuItem(value: 'Homme', child: Text('Homme')),
                      DropdownMenuItem(value: 'Femme', child: Text('Femme')),
                    ],
                    onChanged: (value) => _tempData['sexe'] = value,
                    onSaved: (v) => _tempData['sexe'] = v,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Poids (kg)',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.monitor_weight),
                          ),
                          style: const TextStyle(fontSize: 16),
                          keyboardType: TextInputType.number,
                          onSaved: (v) => _tempData['poids'] = v,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Taille (cm)',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.height),
                          ),
                          style: const TextStyle(fontSize: 16),
                          keyboardType: TextInputType.number,
                          onSaved: (v) => _tempData['taille'] = v,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
      onWillPop: () async => false,
    );
  }
}

// Etape 2 : Antécédents médicaux
class _EtapeAntecedentsMedicaux extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final Function(Map<String, dynamic>) onSaved;
  const _EtapeAntecedentsMedicaux({
    required this.formKey,
    required this.onSaved,
  });

  @override
  State<_EtapeAntecedentsMedicaux> createState() =>
      _EtapeAntecedentsMedicauxState();
}

class _EtapeAntecedentsMedicauxState extends State<_EtapeAntecedentsMedicaux> {
  final Map<String, dynamic> _tempData = {};
  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.medical_services,
                        size: 28,
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Antécédents médicaux',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Allergies',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.warning),
                      hintText: 'Décrivez les allergies connues...',
                    ),
                    style: const TextStyle(fontSize: 16),
                    maxLines: 3,
                    onSaved: (v) => _tempData['allergies'] = v,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Antécédents cardiaques',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.favorite),
                      hintText:
                          'Infarctus, hypertension, troubles du rythme...',
                    ),
                    style: const TextStyle(fontSize: 16),
                    maxLines: 3,
                    onSaved: (v) => _tempData['ant_cardiaques'] = v,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Antécédents respiratoires',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.air),
                      hintText: 'Asthme, BPCO, apnée du sommeil...',
                    ),
                    style: const TextStyle(fontSize: 16),
                    maxLines: 3,
                    onSaved: (v) => _tempData['ant_respiratoires'] = v,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Antécédents chirurgicaux',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.healing),
                      hintText: 'Interventions chirurgicales antérieures...',
                    ),
                    style: const TextStyle(fontSize: 16),
                    maxLines: 3,
                    onSaved: (v) => _tempData['ant_chirurgicaux'] = v,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Autres antécédents',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.info),
                      hintText: 'Diabète, troubles neurologiques, autres...',
                    ),
                    style: const TextStyle(fontSize: 16),
                    maxLines: 3,
                    onSaved: (v) => _tempData['autres'] = v,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
      onWillPop: () async => false,
    );
  }
}

// Etape 3 : Traitements en cours
class _EtapeTraitementsEnCours extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final Function(Map<String, dynamic>) onSaved;
  const _EtapeTraitementsEnCours({
    required this.formKey,
    required this.onSaved,
  });

  @override
  State<_EtapeTraitementsEnCours> createState() =>
      _EtapeTraitementsEnCoursState();
}

class _EtapeTraitementsEnCoursState extends State<_EtapeTraitementsEnCours> {
  final Map<String, dynamic> _tempData = {};
  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.medication,
                        size: 28,
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Traitements en cours',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Médicaments et posologies',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.medication_liquid),
                      hintText:
                          'Ex: Paracétamol 1g x3/jour ; Ibuprofène 400mg x2/jour',
                      helperText:
                          'Séparez chaque médicament par un point-virgule (;)',
                    ),
                    style: const TextStyle(fontSize: 16),
                    maxLines: 6,
                    onSaved: (v) => _tempData['traitements'] = v,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
      onWillPop: () async => false,
    );
  }
}

// Etape 4 : Examen clinique
class _EtapeExamenClinique extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final Function(Map<String, dynamic>) onSaved;
  const _EtapeExamenClinique({required this.formKey, required this.onSaved});

  @override
  State<_EtapeExamenClinique> createState() => _EtapeExamenCliniqueState();
}

class _EtapeExamenCliniqueState extends State<_EtapeExamenClinique> {
  final Map<String, dynamic> _tempData = {};
  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.monitor_heart,
                        size: 28,
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Examen clinique',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Tension artérielle',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.speed),
                            hintText: 'Ex: 120/80',
                          ),
                          style: const TextStyle(fontSize: 16),
                          onSaved: (v) => _tempData['ta'] = v,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Fréquence cardiaque',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.favorite),
                            hintText: 'Ex: 72 bpm',
                          ),
                          style: const TextStyle(fontSize: 16),
                          keyboardType: TextInputType.number,
                          onSaved: (v) => _tempData['fc'] = v,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Observations particulières',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.visibility),
                      hintText:
                          'Décrivez toute observation clinique importante...',
                    ),
                    style: const TextStyle(fontSize: 16),
                    maxLines: 4,
                    onSaved: (v) => _tempData['obs_clinique'] = v,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
      onWillPop: () async => false,
    );
  }
}

// Etape 5 : Bilan biologique
class _EtapeBilanBiologique extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final Function(Map<String, dynamic>) onSaved;
  const _EtapeBilanBiologique({required this.formKey, required this.onSaved});

  @override
  State<_EtapeBilanBiologique> createState() => _EtapeBilanBiologiqueState();
}

class _EtapeBilanBiologiqueState extends State<_EtapeBilanBiologique> {
  final Map<String, dynamic> _tempData = {};
  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.science,
                        size: 28,
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Bilan biologique',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Hémoglobine',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.bloodtype),
                            hintText: 'Ex: 14.5 g/dL',
                          ),
                          style: const TextStyle(fontSize: 16),
                          onSaved: (v) => _tempData['hb'] = v,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Plaquettes',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.analytics),
                            hintText: 'Ex: 250 000/μL',
                          ),
                          style: const TextStyle(fontSize: 16),
                          onSaved: (v) => _tempData['plaquettes'] = v,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Autres résultats et analyses',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.assignment),
                      hintText: 'Créatinine, glycémie, INR, autres examens...',
                    ),
                    style: const TextStyle(fontSize: 16),
                    maxLines: 4,
                    onSaved: (v) => _tempData['autres_bilan'] = v,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
      onWillPop: () async => false,
    );
  }
}

// Etape 6 : Conclusion et plan anesthésique
class _EtapeConclusionPlan extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final Function(Map<String, dynamic>) onSaved;
  const _EtapeConclusionPlan({required this.formKey, required this.onSaved});

  @override
  State<_EtapeConclusionPlan> createState() => _EtapeConclusionPlanState();
}

class _EtapeConclusionPlanState extends State<_EtapeConclusionPlan> {
  final Map<String, dynamic> _tempData = {};
  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.assignment_turned_in,
                        size: 28,
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Conclusion et plan anesthésique',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Indication de l\'intervention',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.medical_information),
                      hintText: 'Décrivez l\'intervention prévue...',
                    ),
                    style: const TextStyle(fontSize: 16),
                    maxLines: 3,
                    onSaved: (v) => _tempData['indication'] = v,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Risques à expliquer au patient',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.warning_amber),
                      hintText: 'Listez les risques anesthésiques...',
                    ),
                    style: const TextStyle(fontSize: 16),
                    maxLines: 4,
                    onSaved: (v) => _tempData['risques'] = v,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Consignes de jeûne',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.no_food),
                      hintText: 'Ex: Jeûne 6h avant l\'intervention...',
                    ),
                    style: const TextStyle(fontSize: 16),
                    maxLines: 2,
                    onSaved: (v) => _tempData['consignes'] = v,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Choix de l\'anesthésie',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.psychology),
                      hintText: 'Générale, locorégionale, ou autre...',
                    ),
                    style: const TextStyle(fontSize: 16),
                    maxLines: 2,
                    onSaved: (v) => _tempData['choix_anesthesie'] = v,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Consentement du patient',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.handshake),
                      hintText: 'Consentement éclairé obtenu...',
                    ),
                    style: const TextStyle(fontSize: 16),
                    maxLines: 2,
                    onSaved: (v) => _tempData['consentement'] = v,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
      onWillPop: () async => false,
    );
  }
}
