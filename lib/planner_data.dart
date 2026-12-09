import 'dart:convert';

class PlannerTask {
  const PlannerTask({
    required this.id,
    required this.title,
    required this.category,
    required this.dueAt,
    this.courseCode,
    this.notes = '',
    this.isDone = false,
  });

  final String id;
  final String title;
  final String category;
  final String? courseCode;
  final DateTime dueAt;
  final String notes;
  final bool isDone;

  factory PlannerTask.fromJson(Map<String, dynamic> json) {
    final dueValue = json['dueAt'] as String?;
    return PlannerTask(
      id: json['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? 'Atividade',
      courseCode: json['courseCode'] as String?,
      dueAt: DateTime.tryParse(dueValue ?? '') ?? DateTime.now(),
      notes: json['notes'] as String? ?? '',
      isDone: json['isDone'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'courseCode': courseCode,
    'dueAt': dueAt.toIso8601String(),
    'notes': notes,
    'isDone': isDone,
  };

  PlannerTask copyWith({String? title, String? category, String? courseCode, DateTime? dueAt, String? notes, bool? isDone}) {
    return PlannerTask(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      courseCode: courseCode ?? this.courseCode,
      dueAt: dueAt ?? this.dueAt,
      notes: notes ?? this.notes,
      isDone: isDone ?? this.isDone,
    );
  }
}

List<PlannerTask> decodePlannerTasks(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded.whereType<Map>()
        .map((entry) => PlannerTask.fromJson(Map<String, dynamic>.from(entry)))
        .where((task) => task.title.trim().isNotEmpty)
        .toList();
  } catch (_) {
    return [];
  }
}
