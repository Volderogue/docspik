import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:flutter_animate/flutter_animate.dart';
import '../models/field_bubble_model.dart';

/// Page BATH - Système de carte mentale avec bulles interactives
class BathPage extends StatefulWidget {
  const BathPage({super.key});

  @override
  State<BathPage> createState() => _BathPageState();
}

class _BathPageState extends State<BathPage> with TickerProviderStateMixin {
  late List<FieldBubble> _bubbles;
  FieldBubble? _selectedBubble;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _initializeBubbles();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _initializeBubbles() {
    _bubbles = [
      FieldBubble(
        id: 'patient_info',
        title: 'Patient',
        description: 'Informations personnelles du patient',
        icon: Icons.person,
        color: Colors.blue,
        data: {},
        fields: [
          FieldItem(key: 'nom', label: 'Nom'),
          FieldItem(key: 'prenom', label: 'Prénom'),
          FieldItem(key: 'date_naissance', label: 'Date de naissance'),
          FieldItem(key: 'sexe', label: 'Sexe'),
          FieldItem(
            key: 'poids',
            label: 'Poids (kg)',
            inputType: TextInputType.number,
          ),
          FieldItem(
            key: 'taille',
            label: 'Taille (cm)',
            inputType: TextInputType.number,
          ),
        ],
      ),
      FieldBubble(
        id: 'antecedents',
        title: 'Antécédents',
        description: 'Historique médical',
        icon: Icons.medical_services,
        color: Colors.red,
        data: {},
        fields: [
          FieldItem(key: 'allergies', label: 'Allergies', maxLines: 3),
          FieldItem(
            key: 'ant_cardiaques',
            label: 'Antécédents cardiaques',
            maxLines: 3,
          ),
          FieldItem(
            key: 'ant_respiratoires',
            label: 'Antécédents respiratoires',
            maxLines: 3,
          ),
          FieldItem(
            key: 'ant_chirurgicaux',
            label: 'Antécédents chirurgicaux',
            maxLines: 3,
          ),
          FieldItem(key: 'autres', label: 'Autres antécédents', maxLines: 3),
        ],
      ),
      FieldBubble(
        id: 'traitements',
        title: 'Traitements',
        description: 'Médicaments en cours',
        icon: Icons.medication,
        color: Colors.green,
        data: {},
        fields: [
          FieldItem(
            key: 'traitements',
            label: 'Médicaments et posologies',
            maxLines: 6,
          ),
        ],
      ),
      FieldBubble(
        id: 'examen_clinique',
        title: 'Examen',
        description: 'Examen clinique',
        icon: Icons.monitor_heart,
        color: Colors.purple,
        data: {},
        fields: [
          FieldItem(key: 'ta', label: 'Tension artérielle'),
          FieldItem(
            key: 'fc',
            label: 'Fréquence cardiaque',
            inputType: TextInputType.number,
          ),
          FieldItem(key: 'obs_clinique', label: 'Observations', maxLines: 4),
        ],
      ),
      FieldBubble(
        id: 'bilan',
        title: 'Bilan',
        description: 'Bilan biologique',
        icon: Icons.science,
        color: Colors.orange,
        data: {},
        fields: [
          FieldItem(key: 'hb', label: 'Hémoglobine'),
          FieldItem(key: 'plaquettes', label: 'Plaquettes'),
          FieldItem(
            key: 'autres_bilan',
            label: 'Autres résultats',
            maxLines: 4,
          ),
        ],
      ),
      FieldBubble(
        id: 'conclusion',
        title: 'Conclusion',
        description: 'Plan anesthésique',
        icon: Icons.assignment_turned_in,
        color: Colors.teal,
        data: {},
        fields: [
          FieldItem(key: 'indication', label: 'Indication', maxLines: 3),
          FieldItem(key: 'risques', label: 'Risques', maxLines: 4),
          FieldItem(key: 'consignes', label: 'Consignes', maxLines: 2),
          FieldItem(
            key: 'choix_anesthesie',
            label: 'Choix anesthésie',
            maxLines: 2,
          ),
          FieldItem(key: 'consentement', label: 'Consentement', maxLines: 2),
        ],
      ),
    ];
  }

  // Calculer les positions des bulles sur les extrémités de l'écran
  Offset _getBubblePosition(int index, Size screenSize) {
    final centerX = screenSize.width / 2;
    final centerY = screenSize.height / 2;
    final radius = math.min(screenSize.width, screenSize.height) * 0.35;

    // Placer les bulles en cercle autour du centre
    final angle = (2 * math.pi * index) / _bubbles.length;
    final x = centerX + radius * math.cos(angle);
    final y = centerY + radius * math.sin(angle);

    return Offset(x, y);
  }

  void _showBubbleDetails(FieldBubble bubble) {
    setState(() {
      _selectedBubble = bubble;
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => _BubbleDetailsSheet(
            bubble: bubble,
            onSave: (updatedBubble) {
              setState(() {
                final index = _bubbles.indexWhere(
                  (b) => b.id == updatedBubble.id,
                );
                if (index != -1) {
                  _bubbles[index] = updatedBubble;
                }
                _selectedBubble = null;
              });
              Navigator.pop(context);
            },
            onCancel: () {
              setState(() {
                _selectedBubble = null;
              });
              Navigator.pop(context);
            },
          ),
    ).then((_) {
      setState(() {
        _selectedBubble = null;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final centerPosition = Offset(screenSize.width / 2, screenSize.height / 2);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('BATH - Carte Mentale'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.swipe, size: 18),
                    SizedBox(width: 6),
                    Text(
                      'Glissez vers le centre',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Lignes de connexion vers le centre
          CustomPaint(
            size: screenSize,
            painter: _ConnectionLinesPainter(
              bubbles: _bubbles,
              screenSize: screenSize,
              getBubblePosition: _getBubblePosition,
            ),
          ),
          // Zone centrale interactive (indicateur visuel)
          Center(
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                  width: 2,
                  style: BorderStyle.solid,
                ),
              ),
            ),
          ),
          // Centre de la carte mentale
          Center(
            child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.2),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 3,
                    ),
                  ),
                  child: Icon(
                    Icons.hub,
                    size: 40,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                )
                .animate(onPlay: (controller) => controller.repeat())
                .scale(
                  duration: 2000.ms,
                  begin: const Offset(1.0, 1.0),
                  end: const Offset(1.1, 1.1),
                  curve: Curves.easeInOut,
                )
                .then()
                .scale(
                  duration: 2000.ms,
                  begin: const Offset(1.1, 1.1),
                  end: const Offset(1.0, 1.0),
                  curve: Curves.easeInOut,
                ),
          ),
          // Bulles interactives
          ...List.generate(_bubbles.length, (index) {
            final bubble = _bubbles[index];
            final position = _getBubblePosition(index, screenSize);

            return Positioned(
              left: position.dx - 50,
              top: position.dy - 50,
              child: _BubbleWidget(
                bubble: bubble,
                onSwipeToCenter: () => _showBubbleDetails(bubble),
                isSelected: _selectedBubble?.id == bubble.id,
                delay: index * 100,
                initialPosition: position,
                centerPosition: centerPosition,
              ),
            );
          }),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Sauvegarder toutes les données
          _saveAllData();
        },
        icon: const Icon(Icons.save),
        label: const Text('Enregistrer tout'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  void _saveAllData() {
    // Collecter toutes les données des bulles
    final Map<String, dynamic> allData = {};
    for (final bubble in _bubbles) {
      allData.addAll(bubble.data);
    }

    // Afficher un message de confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Données sauvegardées avec succès !'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Voir',
          textColor: Colors.white,
          onPressed: () {
            // Afficher les données
            showDialog(
              context: context,
              builder:
                  (context) => AlertDialog(
                    title: const Text('Données collectées'),
                    content: SingleChildScrollView(
                      child: Text(allData.toString()),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Fermer'),
                      ),
                    ],
                  ),
            );
          },
        ),
      ),
    );
  }
}

/// Widget représentant une bulle individuelle
class _BubbleWidget extends StatefulWidget {
  final FieldBubble bubble;
  final VoidCallback onSwipeToCenter;
  final bool isSelected;
  final int delay;
  final Offset initialPosition;
  final Offset centerPosition;

  const _BubbleWidget({
    required this.bubble,
    required this.onSwipeToCenter,
    required this.isSelected,
    required this.delay,
    required this.initialPosition,
    required this.centerPosition,
  });

  @override
  State<_BubbleWidget> createState() => _BubbleWidgetState();
}

class _BubbleWidgetState extends State<_BubbleWidget> {
  Offset? _dragOffset;
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    final hasData =
        widget.bubble.data.isNotEmpty &&
        widget.bubble.data.values.any(
          (v) => v != null && v.toString().isNotEmpty,
        );

    return GestureDetector(
          onPanStart: (_) {
            setState(() {
              _isDragging = true;
              _dragOffset = Offset.zero;
            });
          },
          onPanUpdate: (details) {
            setState(() {
              _dragOffset = (_dragOffset ?? Offset.zero) + details.delta;
            });
          },
          onPanEnd: (details) {
            // Calculer la distance entre la position actuelle et le centre
            final currentPosition =
                widget.initialPosition + (_dragOffset ?? Offset.zero);
            final distanceToCenter =
                (currentPosition - widget.centerPosition).distance;

            // Si la bulle est suffisamment proche du centre (rayon de 100 pixels)
            if (distanceToCenter < 100) {
              widget.onSwipeToCenter();
            }

            // Réinitialiser la position
            setState(() {
              _isDragging = false;
              _dragOffset = null;
            });
          },
          onPanCancel: () {
            setState(() {
              _isDragging = false;
              _dragOffset = null;
            });
          },
          child: Transform.translate(
            offset: _dragOffset ?? Offset.zero,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.bubble.color.withOpacity(_isDragging ? 1.0 : 0.9),
                boxShadow: [
                  BoxShadow(
                    color: widget.bubble.color.withOpacity(0.5),
                    blurRadius: widget.isSelected || _isDragging ? 20 : 10,
                    spreadRadius: widget.isSelected || _isDragging ? 5 : 2,
                  ),
                ],
                border: Border.all(
                  color: Colors.white,
                  width: widget.isSelected || _isDragging ? 4 : 3,
                ),
              ),
              child: Stack(
                children: [
                  // Contenu centré
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.bubble.icon,
                            size: 36,
                            color: Colors.white,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.bubble.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Indicateur de données remplies
                  if (hasData)
                    Positioned(
                      top: 5,
                      right: 5,
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.greenAccent,
                        ),
                        child: const Icon(
                          Icons.check,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        )
        .animate(delay: Duration(milliseconds: widget.delay))
        .fadeIn(duration: 600.ms)
        .scale(
          begin: const Offset(0.0, 0.0),
          end: const Offset(1.0, 1.0),
          duration: 600.ms,
          curve: Curves.elasticOut,
        );
  }
}

/// Painter pour dessiner les lignes de connexion
class _ConnectionLinesPainter extends CustomPainter {
  final List<FieldBubble> bubbles;
  final Size screenSize;
  final Offset Function(int, Size) getBubblePosition;

  _ConnectionLinesPainter({
    required this.bubbles,
    required this.screenSize,
    required this.getBubblePosition,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.grey.withOpacity(0.3)
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);

    for (int i = 0; i < bubbles.length; i++) {
      final bubblePosition = getBubblePosition(i, size);
      canvas.drawLine(center, bubblePosition, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Sheet modal pour afficher et éditer les détails d'une bulle
class _BubbleDetailsSheet extends StatefulWidget {
  final FieldBubble bubble;
  final Function(FieldBubble) onSave;
  final VoidCallback onCancel;

  const _BubbleDetailsSheet({
    required this.bubble,
    required this.onSave,
    required this.onCancel,
  });

  @override
  State<_BubbleDetailsSheet> createState() => _BubbleDetailsSheetState();
}

class _BubbleDetailsSheetState extends State<_BubbleDetailsSheet> {
  late Map<String, TextEditingController> _controllers;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _controllers = {};
    for (final field in widget.bubble.fields) {
      _controllers[field.key] = TextEditingController(
        text: widget.bubble.data[field.key]?.toString() ?? field.value ?? '',
      );
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      final newData = <String, dynamic>{};
      for (final entry in _controllers.entries) {
        newData[entry.key] = entry.value.text;
      }
      widget.onSave(widget.bubble.copyWith(data: newData));
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Poignée de drag
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // En-tête
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: widget.bubble.color.withOpacity(0.1),
                  border: Border(
                    bottom: BorderSide(
                      color: widget.bubble.color.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: widget.bubble.color,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        widget.bubble.icon,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.bubble.title,
                            style: Theme.of(
                              context,
                            ).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: widget.bubble.color,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.bubble.description,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Formulaire
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(20),
                    children: [
                      ...widget.bubble.fields.map((field) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: TextFormField(
                            controller: _controllers[field.key],
                            decoration: InputDecoration(
                              labelText: field.label,
                              border: const OutlineInputBorder(),
                              filled: true,
                              fillColor: Colors.grey[50],
                            ),
                            keyboardType: field.inputType,
                            maxLines: field.maxLines,
                            style: const TextStyle(fontSize: 16),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),
              // Boutons d'action
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      spreadRadius: 1,
                      blurRadius: 5,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: widget.onCancel,
                        icon: const Icon(Icons.cancel),
                        label: const Text('Annuler'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: _save,
                        icon: const Icon(Icons.save),
                        label: const Text('Enregistrer'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: widget.bubble.color,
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
      },
    );
  }
}
