class ConsultationModel {
  final String? id;
  final String nomPrenom;
  final String age;
  final String sexe;
  final String dateNaissance;
  final String poids;
  final String taille;
  final String motif;
  final String? antecedents;
  final String? traitements;
  final String? allergies;
  final DateTime dateCreation;

  ConsultationModel({
    this.id,
    required this.nomPrenom,
    required this.age,
    required this.sexe,
    required this.dateNaissance,
    required this.poids,
    required this.taille,
    required this.motif,
    this.antecedents,
    this.traitements,
    this.allergies,
    required this.dateCreation,
  });

  // Séparer nom et prénom pour l'affichage
  String get nom {
    final parts = nomPrenom.split(' ');
    return parts.length > 1 ? parts.sublist(1).join(' ') : '';
  }

  String get prenom {
    final parts = nomPrenom.split(' ');
    return parts.isNotEmpty ? parts[0] : '';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom_prenom': nomPrenom,
      'age': age,
      'sexe': sexe,
      'date_naissance': dateNaissance,
      'poids': poids,
      'taille': taille,
      'motif': motif,
      'antecedents': antecedents,
      'traitements': traitements,
      'allergies': allergies,
      'date_creation': dateCreation.toIso8601String(),
    };
  }

  factory ConsultationModel.fromMap(Map<String, dynamic> map) {
    return ConsultationModel(
      id: map['id'],
      nomPrenom: map['nom_prenom'] ?? '',
      age: map['age'] ?? '',
      sexe: map['sexe'] ?? '',
      dateNaissance: map['date_naissance'] ?? '',
      poids: map['poids'] ?? '',
      taille: map['taille'] ?? '',
      motif: map['motif'] ?? '',
      antecedents: map['antecedents'],
      traitements: map['traitements'],
      allergies: map['allergies'],
      dateCreation: DateTime.parse(map['date_creation']),
    );
  }

  factory ConsultationModel.fromFormData(Map<String, dynamic> formData) {
    return ConsultationModel(
      nomPrenom: formData['nom_prenom'] ?? '',
      age: formData['age'] ?? '',
      sexe: formData['sexe'] ?? '',
      dateNaissance: formData['date_naissance'] ?? '',
      poids: formData['poids'] ?? '',
      taille: formData['taille'] ?? '',
      motif: formData['motif'] ?? '',
      antecedents: formData['antecedents'],
      traitements: formData['traitements'],
      allergies: formData['allergies'],
      dateCreation: DateTime.now(),
    );
  }
}
