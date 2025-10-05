import 'package:flutter/material.dart';

/// Modèle représentant une bulle de champ du formulaire
class FieldBubble {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final Map<String, dynamic> data;
  final List<FieldItem> fields;

  FieldBubble({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.data,
    required this.fields,
  });

  // Créer une copie avec de nouvelles données
  FieldBubble copyWith({Map<String, dynamic>? data}) {
    return FieldBubble(
      id: id,
      title: title,
      description: description,
      icon: icon,
      color: color,
      data: data ?? this.data,
      fields: fields,
    );
  }
}

/// Représente un champ individuel dans un groupe
class FieldItem {
  final String key;
  final String label;
  final String? value;
  final TextInputType inputType;
  final int maxLines;

  FieldItem({
    required this.key,
    required this.label,
    this.value,
    this.inputType = TextInputType.text,
    this.maxLines = 1,
  });

  FieldItem copyWith({String? value}) {
    return FieldItem(
      key: key,
      label: label,
      value: value ?? this.value,
      inputType: inputType,
      maxLines: maxLines,
    );
  }
}
