import 'dart:convert';

// Entradas pessoais da grade semanal e das avaliações, com serialização em
// JSON. As chaves de persistência no aplicativo usam estes mesmos campos;
// não as altere sem uma migração de dados.

class PersonalScheduleEntry {
  const PersonalScheduleEntry({
    required this.id,
    required this.courseCode,
    required this.day,
    required this.startMinute,
    required this.endMinute,
    this.room = '',
  });

  final String id;
  final String courseCode;
  final String day;
  final int startMinute;
  final int endMinute;
  final String room;

  Map<String, dynamic> toJson() => {
    'id': id,
    'courseCode': courseCode,
    'day': day,
    'startMinute': startMinute,
    'endMinute': endMinute,
    'room': room,
  };

  factory PersonalScheduleEntry.fromJson(Map<String, dynamic> json) => PersonalScheduleEntry(
    id: json['id']?.toString() ?? DateTime.now().microsecondsSinceEpoch.toString(),
    courseCode: json['courseCode']?.toString() ?? '',
    day: json['day']?.toString() ?? 'Segunda-feira',
    startMinute: (json['startMinute'] as num?)?.toInt() ?? 480,
    endMinute: (json['endMinute'] as num?)?.toInt() ?? 600,
    room: json['room']?.toString() ?? '',
  );
}

List<PersonalScheduleEntry> decodeScheduleEntries(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded.whereType<Map>()
        .map((entry) => PersonalScheduleEntry.fromJson(Map<String, dynamic>.from(entry)))
        .where((entry) => entry.courseCode.isNotEmpty && entry.endMinute > entry.startMinute)
        .toList();
  } catch (_) {
    return [];
  }
}

class PersonalGradeEntry {
  const PersonalGradeEntry({
    required this.id,
    required this.courseCode,
    required this.title,
    required this.score,
  });

  final String id;
  final String courseCode;
  final String title;
  final double score;

  Map<String, dynamic> toJson() => {
    'id': id,
    'courseCode': courseCode,
    'title': title,
    'score': score,
  };

  factory PersonalGradeEntry.fromJson(Map<String, dynamic> json) => PersonalGradeEntry(
    id: json['id']?.toString() ?? DateTime.now().microsecondsSinceEpoch.toString(),
    courseCode: json['courseCode']?.toString() ?? '',
    title: json['title']?.toString() ?? '',
    score: (json['score'] as num?)?.toDouble() ?? 0,
  );
}

List<PersonalGradeEntry> decodeGradeEntries(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded.whereType<Map>()
        .map((entry) => PersonalGradeEntry.fromJson(Map<String, dynamic>.from(entry)))
        .where((entry) => entry.courseCode.isNotEmpty && entry.title.trim().isNotEmpty && entry.score >= 0 && entry.score <= 10)
        .toList();
  } catch (_) {
    return [];
  }
}
