import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/consultation_model.dart';

class StorageService {
  static const String _consultationsKey = 'consultations';
  static StorageService? _instance;

  factory StorageService() {
    _instance ??= StorageService._internal();
    return _instance!;
  }

  StorageService._internal();

  // Méthodes pour le stockage web
  String? _getFromWebStorage(String key) {
    if (kIsWeb) {
      try {
        // Utiliser l'API localStorage du navigateur
        return _webLocalStorageGet(key);
      } catch (e) {
        if (kDebugMode) {
          print('Erreur lors de la récupération du localStorage: $e');
        }
        return null;
      }
    }
    return null;
  }

  void _saveToWebStorage(String key, String value) {
    if (kIsWeb) {
      try {
        _webLocalStorageSet(key, value);
      } catch (e) {
        if (kDebugMode) {
          print('Erreur lors de la sauvegarde dans localStorage: $e');
        }
      }
    }
  }

  void _removeFromWebStorage(String key) {
    if (kIsWeb) {
      try {
        _webLocalStorageRemove(key);
      } catch (e) {
        if (kDebugMode) {
          print('Erreur lors de la suppression du localStorage: $e');
        }
      }
    }
  }

  // Méthodes web natives (seront remplacées par des appels JavaScript)
  String? _webLocalStorageGet(String key) {
    // Cette méthode sera remplacée par un appel JavaScript
    return null;
  }

  void _webLocalStorageSet(String key, String value) {
    // Cette méthode sera remplacée par un appel JavaScript
  }

  void _webLocalStorageRemove(String key) {
    // Cette méthode sera remplacée par un appel JavaScript
  }

  // Pour le web et les plateformes mobiles
  Future<List<ConsultationModel>> getAllConsultations() async {
    try {
      String? consultationsJson;

      if (kIsWeb) {
        // Pour le web, utiliser directement l'API du navigateur
        consultationsJson = _getFromWebStorage(_consultationsKey);
      } else {
        // Pour les autres plateformes, utiliser SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        consultationsJson = prefs.getString(_consultationsKey);
      }

      if (consultationsJson == null || consultationsJson.isEmpty) {
        return [];
      }

      final List<dynamic> consultationsList = json.decode(consultationsJson);
      return consultationsList
          .map((json) => ConsultationModel.fromMap(json))
          .toList();
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lors de la récupération des consultations: $e');
      }
      return [];
    }
  }

  Future<String> insertConsultation(ConsultationModel consultation) async {
    try {
      final consultations = await getAllConsultations();

      // Générer un ID unique basé sur le timestamp
      final consultationWithId = ConsultationModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        /* TODO : interface implementation
        nom: consultation.nom,
        prenom: consultation.prenom,*/
        dateNaissance: consultation.dateNaissance,
        sexe: consultation.sexe,
        poids: consultation.poids,
        taille: consultation.taille,
        allergies: consultation.allergies,
        /*
        TODO : interface implementation
        antecedentsCardiaques: consultation.antecedentsCardiaques,
        antecedentsRespiratoires: consultation.antecedentsRespiratoires,
        antecedentsChirurgicaux: consultation.antecedentsChirurgicaux,
        autresAntecedents: consultation.autresAntecedents,*/
        traitements: consultation.traitements, nomPrenom: '', age: '', motif: '', dateCreation: new DateTime.now(),
        /*
        TODO : interface implementation
        tensionArterielle: consultation.tensionArterielle,
        frequenceCardiaque: consultation.frequenceCardiaque,
        observationsCliniques: consultation.observationsCliniques,
        hemoglobine: consultation.hemoglobine,
        plaquettes: consultation.plaquettes,
        autresBilan: consultation.autresBilan,
        indication: consultation.indication,
        risques: consultation.risques,
        consignes: consultation.consignes,
        choixAnesthesie: consultation.choixAnesthesie,
        consentement: consultation.consentement,
        dateCreation: consultation.dateCreation,*/
      );

      consultations.add(consultationWithId);

      final String consultationsJson = json.encode(
        consultations.map((c) => c.toMap()).toList(),
      );

      if (kIsWeb) {
        _saveToWebStorage(_consultationsKey, consultationsJson);
      } else {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_consultationsKey, consultationsJson);
      }

      return consultationWithId.id!;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lors de l\'insertion de la consultation: $e');
      }
      rethrow;
    }
  }

  Future<ConsultationModel?> getConsultation(int id) async {
    try {
      final consultations = await getAllConsultations();
      return consultations.where((c) => c.id == id).firstOrNull;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lors de la récupération de la consultation: $e');
      }
      return null;
    }
  }

  Future<int> updateConsultation(ConsultationModel consultation) async {
    try {
      final consultations = await getAllConsultations();
      final index = consultations.indexWhere((c) => c.id == consultation.id);

      if (index != -1) {
        consultations[index] = consultation;

        final String consultationsJson = json.encode(
          consultations.map((c) => c.toMap()).toList(),
        );

        if (kIsWeb) {
          _saveToWebStorage(_consultationsKey, consultationsJson);
        } else {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_consultationsKey, consultationsJson);
        }
        return 1;
      }
      return 0;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lors de la mise à jour de la consultation: $e');
      }
      rethrow;
    }
  }

  Future<int> deleteConsultation(int id) async {
    try {
      final consultations = await getAllConsultations();
      consultations.removeWhere((c) => c.id == id);

      final String consultationsJson = json.encode(
        consultations.map((c) => c.toMap()).toList(),
      );

      if (kIsWeb) {
        _saveToWebStorage(_consultationsKey, consultationsJson);
      } else {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_consultationsKey, consultationsJson);
      }
      return 1;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lors de la suppression de la consultation: $e');
      }
      rethrow;
    }
  }

  Future<void> clearAllConsultations() async {
    try {
      if (kIsWeb) {
        _removeFromWebStorage(_consultationsKey);
      } else {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(_consultationsKey);
      }
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lors du nettoyage des consultations: $e');
      }
    }
  }
}
