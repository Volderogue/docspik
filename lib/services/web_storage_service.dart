import 'dart:html' as html;
import 'dart:convert';
import '../models/consultation_model.dart';

class WebStorageService {
  static const String _storageKey = 'consultations';

  Future<List<ConsultationModel>> getAllConsultations() async {
    try {
      final storage = html.window.localStorage;
      final data = storage[_storageKey];

      if (data == null || data.isEmpty) {
        return [];
      }

      final List<dynamic> jsonList = jsonDecode(data);
      return jsonList.map((json) => ConsultationModel.fromMap(json)).toList();
    } catch (e) {
      print('Erreur lors de la récupération des consultations: $e');
      return [];
    }
  }

  Future<String> insertConsultation(ConsultationModel consultation) async {
    try {
      final consultations = await getAllConsultations();
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      final consultationWithId = ConsultationModel(
        id: id,
        nomPrenom: consultation.nomPrenom,
        age: consultation.age,
        sexe: consultation.sexe,
        dateNaissance: consultation.dateNaissance,
        poids: consultation.poids,
        taille: consultation.taille,
        motif: consultation.motif,
        antecedents: consultation.antecedents,
        traitements: consultation.traitements,
        allergies: consultation.allergies,
        dateCreation: consultation.dateCreation,
      );

      consultations.add(consultationWithId);
      await _saveConsultations(consultations);
      return id;
    } catch (e) {
      print('Erreur lors de l\'insertion de la consultation: $e');
      rethrow;
    }
  }

  Future<ConsultationModel?> getConsultation(String id) async {
    try {
      final consultations = await getAllConsultations();
      return consultations.firstWhere(
        (consultation) => consultation.id == id,
        orElse: () => throw Exception('Consultation non trouvée'),
      );
    } catch (e) {
      print('Erreur lors de la récupération de la consultation: $e');
      return null;
    }
  }

  Future<bool> updateConsultation(ConsultationModel consultation) async {
    try {
      final consultations = await getAllConsultations();
      final index = consultations.indexWhere((c) => c.id == consultation.id);

      if (index != -1) {
        consultations[index] = consultation;
        await _saveConsultations(consultations);
        return true;
      }
      return false;
    } catch (e) {
      print('Erreur lors de la mise à jour de la consultation: $e');
      return false;
    }
  }

  Future<bool> deleteConsultation(String id) async {
    try {
      final consultations = await getAllConsultations();
      consultations.removeWhere((consultation) => consultation.id == id);
      await _saveConsultations(consultations);
      return true;
    } catch (e) {
      print('Erreur lors de la suppression de la consultation: $e');
      return false;
    }
  }

  Future<void> clearAllConsultations() async {
    try {
      final storage = html.window.localStorage;
      storage.remove(_storageKey);
    } catch (e) {
      print('Erreur lors de la suppression de toutes les consultations: $e');
    }
  }

  Future<void> _saveConsultations(List<ConsultationModel> consultations) async {
    try {
      final storage = html.window.localStorage;
      final jsonList = consultations.map((c) => c.toMap()).toList();
      storage[_storageKey] = jsonEncode(jsonList);
    } catch (e) {
      print('Erreur lors de la sauvegarde des consultations: $e');
      rethrow;
    }
  }
}
