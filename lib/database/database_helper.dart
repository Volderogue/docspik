import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/consultation_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'consultations.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE consultations(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prenom TEXT NOT NULL,
        date_naissance TEXT,
        sexe TEXT,
        poids TEXT,
        taille TEXT,
        allergies TEXT,
        antecedents_cardiaques TEXT,
        antecedents_respiratoires TEXT,
        antecedents_chirurgicaux TEXT,
        autres_antecedents TEXT,
        traitements TEXT,
        tension_arterielle TEXT,
        frequence_cardiaque TEXT,
        observations_cliniques TEXT,
        hemoglobine TEXT,
        plaquettes TEXT,
        autres_bilan TEXT,
        indication TEXT,
        risques TEXT,
        consignes TEXT,
        choix_anesthesie TEXT,
        consentement TEXT,
        date_creation TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertConsultation(ConsultationModel consultation) async {
    final db = await database;
    return await db.insert('consultations', consultation.toMap());
  }

  Future<List<ConsultationModel>> getAllConsultations() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'consultations',
      orderBy: 'date_creation DESC',
    );

    return List.generate(maps.length, (i) {
      return ConsultationModel.fromMap(maps[i]);
    });
  }

  Future<ConsultationModel?> getConsultation(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'consultations',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return ConsultationModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateConsultation(ConsultationModel consultation) async {
    final db = await database;
    return await db.update(
      'consultations',
      consultation.toMap(),
      where: 'id = ?',
      whereArgs: [consultation.id],
    );
  }

  Future<int> deleteConsultation(int id) async {
    final db = await database;
    return await db.delete('consultations', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}
