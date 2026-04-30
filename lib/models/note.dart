import 'dart:convert';

class Note {
  final String id;
  String titre;
  String contenu;
  String couleur;
  final DateTime dateCreation;
  DateTime? dateModification;

  Note({
    required this.id,
    required this.titre,
    required this.contenu,
    required this.couleur,
    required this.dateCreation,
    this.dateModification,
  });

  // Sérialisation → JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'titre': titre,
    'contenu': contenu,
    'couleur': couleur,
    'dateCreation': dateCreation.toIso8601String(),
    'dateModification': dateModification?.toIso8601String(), // nullable
  };

  // Désérialisation ← JSON
  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json['id'] as String,
    titre: json['titre'] as String,
    contenu: json['contenu'] as String,
    couleur: json['couleur'] as String,
    dateCreation: DateTime.parse(json['dateCreation'] as String),
    dateModification: json['dateModification'] != null
        ? DateTime.parse(json['dateModification'] as String)
        : null, // nullable géré
  );

  // Pour SharedPreferences
  String toJsonString() => jsonEncode(toJson());

  factory Note.fromJsonString(String jsonString) =>
      Note.fromJson(jsonDecode(jsonString));
}
