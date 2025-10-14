import 'package:flutter/material.dart';

/// Widget pour sélectionner le score de Mallampati
class MallampatiSelector extends StatefulWidget {
  final int? selectedGrade;
  final Function(int) onGradeSelected;

  const MallampatiSelector({
    super.key,
    this.selectedGrade,
    required this.onGradeSelected,
  });

  @override
  State<MallampatiSelector> createState() => _MallampatiSelectorState();
}

class _MallampatiSelectorState extends State<MallampatiSelector> {
  int? _selectedGrade;

  @override
  void initState() {
    super.initState();
    _selectedGrade = widget.selectedGrade;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Score de Mallampati',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...List.generate(4, (index) {
          final grade = index + 1;
          final isSelected = _selectedGrade == grade;

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedGrade = grade;
                });
                widget.onGradeSelected(grade);
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isSelected ? Colors.blue : Colors.grey[300]!,
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  color:
                      isSelected ? Colors.blue.withOpacity(0.1) : Colors.white,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? Colors.blue : Colors.grey[300],
                      ),
                      child: Center(
                        child: Text(
                          grade.toString(),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Grade $grade',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.blue : Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _getMallampatiDescription(grade),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      const Icon(
                        Icons.check_circle,
                        color: Colors.blue,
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

  String _getMallampatiDescription(int grade) {
    switch (grade) {
      case 1:
        return 'Pilier du voile du palais, luette, piliers antérieurs et postérieurs visibles';
      case 2:
        return 'Pilier du voile du palais, luette, piliers antérieurs visibles';
      case 3:
        return 'Base de la luette visible, piliers postérieurs cachés';
      case 4:
        return 'Seul le palais dur visible';
      default:
        return '';
    }
  }
}
