import 'dart:convert';

import '../subject_details.dart';

// Persistência dos detalhes por disciplina.
//
// Regra de migração: quando a chave ainda não existe, o aplicativo usa os
// dados-semente (locais habituais, materiais e notas simuladas parciais).
// Quando a chave existe — mesmo que seja uma lista vazia — vale o que o
// estudante salvou: apagar as notas simuladas as remove de verdade, e o
// botão "Restaurar notas simuladas" as traz de volta.

class SubjectDetailsStore {
  static const locationsKey = 'subject_locations_v1';
  static const gradesKey = 'simulated_grades_v1';
  static const materialsKey = 'study_materials_v1';

  static Map<String, SubjectLocation> decodeLocations(String? raw) {
    if (raw == null) return seedLocations();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return seedLocations();
      final result = Map<String, SubjectLocation>.from(seedLocations());
      decoded.forEach((key, value) {
        if (value is Map) {
          result[key.toString()] = SubjectLocation.fromJson(Map<String, dynamic>.from(value));
        }
      });
      return result;
    } catch (_) {
      return seedLocations();
    }
  }

  static String encodeLocations(Map<String, SubjectLocation> locations) {
    return jsonEncode(locations.map((key, value) => MapEntry(key, value.toJson())));
  }

  static List<SimulatedGrades> decodeGrades(String? raw) {
    if (raw == null) return seedSimulatedGrades();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return seedSimulatedGrades();
      return decoded
          .whereType<Map>()
          .map((entry) => SimulatedGrades.fromJson(Map<String, dynamic>.from(entry)))
          .where((item) => item.courseCode.isNotEmpty)
          .toList();
    } catch (_) {
      return seedSimulatedGrades();
    }
  }

  static String encodeGrades(List<SimulatedGrades> grades) {
    return jsonEncode(grades.map((item) => item.toJson()).toList());
  }

  static Map<String, List<StudyMaterial>> decodeMaterials(String? raw) {
    if (raw == null) return seedMaterials();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return seedMaterials();
      final result = Map<String, List<StudyMaterial>>.from(seedMaterials());
      decoded.forEach((key, value) {
        if (value is List) {
          result[key.toString()] = value
              .whereType<Map>()
              .map((entry) => StudyMaterial.fromJson(Map<String, dynamic>.from(entry)))
              .where((item) => item.title.trim().isNotEmpty)
              .toList();
        }
      });
      return result;
    } catch (_) {
      return seedMaterials();
    }
  }

  static String encodeMaterials(Map<String, List<StudyMaterial>> materials) {
    return jsonEncode(materials.map((key, value) => MapEntry(key, value.map((item) => item.toJson()).toList())));
  }
}
