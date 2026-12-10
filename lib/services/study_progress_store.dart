import 'dart:convert';

// Progresso de estudo por disciplina: tópicos lidos e exercícios
// resolvidos. O conteúdo em si é fixo (veja study_content.dart); só o
// progresso é salvo, em uma chave versionada própria, para não se
// misturar com a checklist de materiais.

class StudyProgress {
  const StudyProgress({
    this.readTopics = const {},
    this.solvedExercises = const {},
  });

  final Set<String> readTopics;
  final Set<String> solvedExercises;

  bool get isEmpty => readTopics.isEmpty && solvedExercises.isEmpty;

  StudyProgress copyWith({Set<String>? readTopics, Set<String>? solvedExercises}) {
    return StudyProgress(
      readTopics: readTopics ?? this.readTopics,
      solvedExercises: solvedExercises ?? this.solvedExercises,
    );
  }

  StudyProgress toggleTopic(String topicId) {
    final next = Set<String>.of(readTopics);
    if (next.contains(topicId)) {
      next.remove(topicId);
    } else {
      next.add(topicId);
    }
    return copyWith(readTopics: next);
  }

  StudyProgress toggleExercise(String exerciseId) {
    final next = Set<String>.of(solvedExercises);
    if (next.contains(exerciseId)) {
      next.remove(exerciseId);
    } else {
      next.add(exerciseId);
    }
    return copyWith(solvedExercises: next);
  }

  Map<String, dynamic> toJson() => {
    'topics': readTopics.toList()..sort(),
    'exercises': solvedExercises.toList()..sort(),
  };

  factory StudyProgress.fromJson(Map<String, dynamic> json) {
    Set<String> readList(dynamic raw) {
      if (raw is! List) return {};
      return raw.map((item) => item.toString()).where((item) => item.isNotEmpty).toSet();
    }

    return StudyProgress(
      readTopics: readList(json['topics']),
      solvedExercises: readList(json['exercises']),
    );
  }
}

class StudyProgressStore {
  static const progressKey = 'study_progress_v1';

  static Map<String, StudyProgress> decode(String? raw) {
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      final result = <String, StudyProgress>{};
      decoded.forEach((key, value) {
        if (value is Map) {
          result[key.toString()] = StudyProgress.fromJson(Map<String, dynamic>.from(value));
        }
      });
      return result;
    } catch (_) {
      return {};
    }
  }

  static String encode(Map<String, StudyProgress> progress) {
    final cleaned = <String, Map<String, dynamic>>{};
    progress.forEach((key, value) {
      if (!value.isEmpty) cleaned[key] = value.toJson();
    });
    return jsonEncode(cleaned);
  }
}
