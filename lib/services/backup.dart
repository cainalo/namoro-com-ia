import 'dart:convert';

import '../planner_data.dart';
import '../planner_entries.dart';

// Backup dos dados pessoais do aplicativo em JSON.
//
// O backup é um arquivo de texto que fica só com o usuário: o aplicativo
// não envia esses dados para nenhum servidor. O formato tem versão, para
// que uma versão futura do aplicativo possa migrar backups antigos.

class PlannerBackupData {
  const PlannerBackupData({
    this.studentName = '',
    this.studentRa = '',
    this.tasks = const [],
    this.schedule = const [],
    this.grades = const [],
  });

  final String studentName;
  final String studentRa;
  final List<PlannerTask> tasks;
  final List<PersonalScheduleEntry> schedule;
  final List<PersonalGradeEntry> grades;
}

class PlannerBackup {
  static const int currentVersion = 1;

  static String exportToJson({
    required String studentName,
    required String studentRa,
    required List<PlannerTask> tasks,
    required List<PersonalScheduleEntry> schedule,
    required List<PersonalGradeEntry> grades,
  }) {
    final data = <String, dynamic>{
      'app': 'ufscar-planner',
      'version': currentVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'profile': {'name': studentName, 'ra': studentRa},
      'tasks': tasks.map((task) => task.toJson()).toList(),
      'schedule': schedule.map((entry) => entry.toJson()).toList(),
      'grades': grades.map((entry) => entry.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  static PlannerBackupData importFromJson(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup inválido: o conteúdo não é um backup do UFSCar Planner.');
    }
    final version = decoded['version'];
    if (version is int && version > currentVersion) {
      throw FormatException('Backup inválido: ele foi criado por uma versão mais nova do aplicativo (versão $version).');
    }
    final hasKnownKeys = decoded.containsKey('tasks') ||
        decoded.containsKey('schedule') ||
        decoded.containsKey('grades') ||
        decoded.containsKey('profile');
    if (!hasKnownKeys) {
      throw const FormatException('Backup inválido: o conteúdo não é um backup do UFSCar Planner.');
    }
    final profile = decoded['profile'];
    final profileMap = profile is Map<String, dynamic> ? profile : <String, dynamic>{};
    return PlannerBackupData(
      studentName: profileMap['name']?.toString() ?? '',
      studentRa: profileMap['ra']?.toString() ?? '',
      tasks: decodePlannerTasks(jsonEncode(decoded['tasks'] ?? [])),
      schedule: decodeScheduleEntries(jsonEncode(decoded['schedule'] ?? [])),
      grades: decodeGradeEntries(jsonEncode(decoded['grades'] ?? [])),
    );
  }
}
