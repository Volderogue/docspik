import 'package:flutter/material.dart';

/// Widget pour sélectionner le score ASA
class AsaScoreSelector extends StatefulWidget {
  final int? selectedScore;
  final Function(int) onScoreSelected;

  const AsaScoreSelector({
    super.key,
    this.selectedScore,
    required this.onScoreSelected,
  });

  @override
  State<AsaScoreSelector> createState() => _AsaScoreSelectorState();
}

class _AsaScoreSelectorState extends State<AsaScoreSelector> {
  int? _selectedScore;

  @override
  void initState() {
    super.initState();
    _selectedScore = widget.selectedScore;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Score ASA',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...List.generate(5, (index) {
          final score = index + 1;
          final isSelected = _selectedScore == score;

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedScore = score;
                });
                widget.onScoreSelected(score);
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isSelected ? Colors.red : Colors.grey[300]!,
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  color:
                      isSelected ? Colors.red.withOpacity(0.1) : Colors.white,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? Colors.red : Colors.grey[300],
                      ),
                      child: Center(
                        child: Text(
                          score.toString(),
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey[600],
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _getAsaDescription(score),
                        style: TextStyle(
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? Colors.red : Colors.black87,
                        ),
                      ),
                    ),
                    if (isSelected)
                      const Icon(
                        Icons.check_circle,
                        color: Colors.red,
                        size: 20,
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  String _getAsaDescription(int score) {
    switch (score) {
      case 1:
        return 'Patient normal et en bonne santé';
      case 2:
        return 'Maladie systémique légère sans limitation fonctionnelle';
      case 3:
        return 'Maladie systémique sévère avec limitation fonctionnelle';
      case 4:
        return 'Maladie systémique sévère constituant une menace vitale';
      case 5:
        return 'Patient moribond, survie improbable sans intervention';
      default:
        return '';
    }
  }
}

/// Widget pour sélectionner le score Apfel
class ApfelScoreSelector extends StatefulWidget {
  final int? selectedScore;
  final Function(int) onScoreSelected;

  const ApfelScoreSelector({
    super.key,
    this.selectedScore,
    required this.onScoreSelected,
  });

  @override
  State<ApfelScoreSelector> createState() => _ApfelScoreSelectorState();
}

class _ApfelScoreSelectorState extends State<ApfelScoreSelector> {
  int? _selectedScore;

  @override
  void initState() {
    super.initState();
    _selectedScore = widget.selectedScore;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Score Apfel',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...List.generate(4, (index) {
          final score = index;
          final isSelected = _selectedScore == score;

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedScore = score;
                });
                widget.onScoreSelected(score);
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isSelected ? Colors.orange : Colors.grey[300]!,
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  color:
                      isSelected
                          ? Colors.orange.withOpacity(0.1)
                          : Colors.white,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? Colors.orange : Colors.grey[300],
                      ),
                      child: Center(
                        child: Text(
                          score.toString(),
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey[600],
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _getApfelDescription(score),
                        style: TextStyle(
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? Colors.orange : Colors.black87,
                        ),
                      ),
                    ),
                    if (isSelected)
                      const Icon(
                        Icons.check_circle,
                        color: Colors.orange,
                        size: 20,
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  String _getApfelDescription(int score) {
    switch (score) {
      case 0:
        return '0 point - Risque très faible de nausées/vomissements';
      case 1:
        return '1 point - Risque faible';
      case 2:
        return '2 points - Risque modéré';
      case 3:
        return '3 points - Risque élevé';
      default:
        return '';
    }
  }
}

/// Widget pour sélectionner le score Cormac
class CormacScoreSelector extends StatefulWidget {
  final int? selectedScore;
  final Function(int) onScoreSelected;

  const CormacScoreSelector({
    super.key,
    this.selectedScore,
    required this.onScoreSelected,
  });

  @override
  State<CormacScoreSelector> createState() => _CormacScoreSelectorState();
}

class _CormacScoreSelectorState extends State<CormacScoreSelector> {
  int? _selectedScore;

  @override
  void initState() {
    super.initState();
    _selectedScore = widget.selectedScore;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Score Cormac',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...List.generate(4, (index) {
          final score = index + 1;
          final isSelected = _selectedScore == score;

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedScore = score;
                });
                widget.onScoreSelected(score);
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isSelected ? Colors.purple : Colors.grey[300]!,
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  color:
                      isSelected
                          ? Colors.purple.withOpacity(0.1)
                          : Colors.white,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? Colors.purple : Colors.grey[300],
                      ),
                      child: Center(
                        child: Text(
                          score.toString(),
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey[600],
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _getCormacDescription(score),
                        style: TextStyle(
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? Colors.purple : Colors.black87,
                        ),
                      ),
                    ),
                    if (isSelected)
                      const Icon(
                        Icons.check_circle,
                        color: Colors.purple,
                        size: 20,
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  String _getCormacDescription(int score) {
    switch (score) {
      case 1:
        return 'Classe 1 - Facile à intuber';
      case 2:
        return 'Classe 2 - Intubation possible avec laryngoscope';
      case 3:
        return 'Classe 3 - Intubation difficile, matériel spécialisé nécessaire';
      case 4:
        return 'Classe 4 - Intubation impossible par voie orale';
      default:
        return '';
    }
  }
}
