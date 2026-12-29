import 'package:flutter/material.dart';

class Ingredient {
  final String id;
  final String name;
  final double base;
  final String unit;
  final double spoonG;
  final String? customUnit;
  final double? customG;
  final int stepIndex;
  final Color color;

  const Ingredient({
    required this.id,
    required this.name,
    required this.base,
    required this.unit,
    this.spoonG = 15,
    this.customUnit,
    this.customG,
    required this.stepIndex,
    required this.color,
  });
}

class CookingStep {
  final String title;
  final String desc;
  final int timerSeconds;

  const CookingStep({
    required this.title,
    required this.desc,
    this.timerSeconds = 0,
  });
}

class Recipe {
  final String id;
  final String category;
  final String title;
  final String subtitle;
  final String time;
  final String difficulty;
  final String unitLabel;
  final IconData icon;
  final List<Ingredient> ingredients;
  final List<CookingStep> steps;

  const Recipe({
    required this.id,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.difficulty,
    required this.unitLabel,
    required this.icon,
    required this.ingredients,
    required this.steps,
  });
}

class KitchenNote {
  final String id;
  final String recipeId;
  final String title;
  final double multiplier;
  final String unitLabel;
  final String note;
  final String date;

  const KitchenNote({
    required this.id,
    required this.recipeId,
    required this.title,
    required this.multiplier,
    required this.unitLabel,
    required this.note,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'recipeId': recipeId,
        'title': title,
        'multiplier': multiplier,
        'unitLabel': unitLabel,
        'note': note,
        'date': date,
      };

  factory KitchenNote.fromJson(Map<String, dynamic> json) => KitchenNote(
        id: json['id'] as String,
        recipeId: json['recipeId'] as String,
        title: json['title'] as String,
        multiplier: (json['multiplier'] as num).toDouble(),
        unitLabel: json['unitLabel'] as String,
        note: json['note'] as String,
        date: json['date'] as String,
      );
}
