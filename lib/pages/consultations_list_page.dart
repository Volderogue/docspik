import 'package:flutter/material.dart';
import '../models/consultation_model.dart';
import '../services/web_storage_service.dart';

class ConsultationsListPage extends StatefulWidget {
  const ConsultationsListPage({super.key});

  @override
  State<ConsultationsListPage> createState() => _ConsultationsListPageState();
}

class _ConsultationsListPageState extends State<ConsultationsListPage> {
  List<ConsultationModel> _consultations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConsultations();
  }

  Future<void> _loadConsultations() async {
    setState(() => _isLoading = true);
    try {
      final storageService = WebStorageService();
      final consultations = await storageService.getAllConsultations();
      setState(() {
        _consultations = consultations;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du chargement: $e')),
        );
      }
    }
  }

  Future<void> _deleteConsultation(String id) async {
    try {
      final storageService = WebStorageService();
      await storageService.deleteConsultation(id);
      await _loadConsultations();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Consultation supprimée')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la suppression: $e')),
        );
      }
    }
  }

  void _showConsultationDetails(ConsultationModel consultation) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Consultation - ${consultation.nomPrenom}'),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildDetailRow('Âge', consultation.age),
                  _buildDetailRow('Sexe', consultation.sexe),
                  _buildDetailRow(
                    'Date de naissance',
                    consultation.dateNaissance,
                  ),
                  _buildDetailRow('Poids', '${consultation.poids} kg'),
                  _buildDetailRow('Taille', '${consultation.taille} cm'),
                  _buildDetailRow('Motif', consultation.motif),
                  if (consultation.antecedents?.isNotEmpty == true)
                    _buildDetailRow('Antécédents', consultation.antecedents!),
                  if (consultation.traitements?.isNotEmpty == true)
                    _buildDetailRow('Traitements', consultation.traitements!),
                  if (consultation.allergies?.isNotEmpty == true)
                    _buildDetailRow('Allergies', consultation.allergies!),
                  _buildDetailRow(
                    'Date de création',
                    '${consultation.dateCreation.day}/${consultation.dateCreation.month}/${consultation.dateCreation.year}',
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Fermer'),
              ),
            ],
          ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _getInitials(String nomPrenom) {
    final parts = nomPrenom.split(' ');
    if (parts.isEmpty) return '?';

    String initials = '';
    for (int i = 0; i < 2 && i < parts.length; i++) {
      if (parts[i].isNotEmpty) {
        initials += parts[i][0].toUpperCase();
      }
    }
    return initials;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consultations'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadConsultations,
          ),
        ],
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _consultations.isEmpty
              ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.assignment_outlined,
                      size: 80,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Aucune consultation enregistrée',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  ],
                ),
              )
              : RefreshIndicator(
                onRefresh: _loadConsultations,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _consultations.length,
                  itemBuilder: (context, index) {
                    final consultation = _consultations[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              Theme.of(context).colorScheme.primary,
                          child: Text(
                            _getInitials(consultation.nomPrenom),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          consultation.nomPrenom,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${consultation.age} ans - ${consultation.sexe}',
                            ),
                            Text('Motif: ${consultation.motif}'),
                            Text(
                              'Créé le ${consultation.dateCreation.day}/${consultation.dateCreation.month}/${consultation.dateCreation.year}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        trailing: PopupMenuButton(
                          itemBuilder:
                              (context) => [
                                const PopupMenuItem(
                                  value: 'view',
                                  child: Row(
                                    children: [
                                      Icon(Icons.visibility),
                                      SizedBox(width: 8),
                                      Text('Voir détails'),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete, color: Colors.red),
                                      SizedBox(width: 8),
                                      Text(
                                        'Supprimer',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                          onSelected: (value) {
                            if (value == 'view') {
                              _showConsultationDetails(consultation);
                            } else if (value == 'delete') {
                              showDialog(
                                context: context,
                                builder:
                                    (context) => AlertDialog(
                                      title: const Text(
                                        'Confirmer la suppression',
                                      ),
                                      content: Text(
                                        'Êtes-vous sûr de vouloir supprimer la consultation de ${consultation.nomPrenom} ?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed:
                                              () => Navigator.of(context).pop(),
                                          child: const Text('Annuler'),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                            _deleteConsultation(
                                              consultation.id!,
                                            );
                                          },
                                          style: TextButton.styleFrom(
                                            foregroundColor: Colors.red,
                                          ),
                                          child: const Text('Supprimer'),
                                        ),
                                      ],
                                    ),
                              );
                            }
                          },
                        ),
                        onTap: () => _showConsultationDetails(consultation),
                      ),
                    );
                  },
                ),
              ),
    );
  }
}
