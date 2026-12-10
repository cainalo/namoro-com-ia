import 'dart:convert';

import '../attendance.dart';
import '../curriculum.dart';
import '../planner_data.dart';
import '../planner_entries.dart';
import '../subject_details.dart';
import 'attendance_store.dart';
import 'reminders.dart';
import 'study_progress_store.dart';
import 'subject_details_store.dart';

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
    this.academicConfig = defaultAcademicConfig,
    this.reminderRules = const [],
    this.remindersEnabled = true,
    this.locations = const {},
    this.simulatedGrades = const [],
    this.materials = const {},
    this.studyProgress = const {},
    this.attendance = const [],
  });

  final String studentName;
  final String studentRa;
  final List<PlannerTask> tasks;
  final List<PersonalScheduleEntry> schedule;
  final List<PersonalGradeEntry> grades;
  final AcademicConfig academicConfig;
  final List<ReminderRule> reminderRules;
  final bool remindersEnabled;
  final Map<String, SubjectLocation> locations;
  final List<SimulatedGrades> simulatedGrades;
  final Map<String, List<StudyMaterial>> materials;
  final Map<String, StudyProgress> studyProgress;
  final List<AttendanceRecord> attendance;
}

class PlannerBackup {
  static const int currentVersion = 4;

  static String exportToJson({
    required String studentName,
    required String studentRa,
    required List<PlannerTask> tasks,
    required List<PersonalScheduleEntry> schedule,
    required List<PersonalGradeEntry> grades,
    AcademicConfig academicConfig = defaultAcademicConfig,
    List<ReminderRule> reminderRules = const [],
    bool remindersEnabled = true,
    Map<String, SubjectLocation> locations = const {},
    List<SimulatedGrades> simulatedGrades = const [],
    Map<String, List<StudyMaterial>> materials = const {},
    Map<String, StudyProgress> studyProgress = const {},
    List<AttendanceRecord> attendance = const [],
  }) {
    final data = <String, dynamic>{
      'app': 'ufscar-planner',
      'version': currentVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'profile': {'name': studentName, 'ra': studentRa},
      'tasks': tasks.map((task) => task.toJson()).toList(),
      'schedule': schedule.map((entry) => entry.toJson()).toList(),
      'grades': grades.map((entry) => entry.toJson()).toList(),
      'config': academicConfig.toJson(),
      'reminders': reminderRules.map((rule) => rule.toJson()).toList(),
      'remindersEnabled': remindersEnabled,
      'locations': locations.map((key, value) => MapEntry(key, value.toJson())),
      'simulatedGrades': simulatedGrades.map((item) => item.toJson()).toList(),
      'materials': materials.map((key, value) => MapEntry(key, value.map((item) => item.toJson()).toList())),
      'studyProgress': jsonDecode(StudyProgressStore.encode(studyProgress)),
      'attendance': attendance.map((record) => record.toJson()).toList(),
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
    final config = decoded['config'];
    final configMap = config is Map<String, dynamic>
        ? config
        : config is Map
            ? Map<String, dynamic>.from(config)
            : <String, dynamic>{};
    return PlannerBackupData(
      studentName: profileMap['name']?.toString() ?? '',
      studentRa: profileMap['ra']?.toString() ?? '',
      tasks: decodePlannerTasks(jsonEncode(decoded['tasks'] ?? [])),
      schedule: decodeScheduleEntries(jsonEncode(decoded['schedule'] ?? [])),
      grades: decodeGradeEntries(jsonEncode(decoded['grades'] ?? [])),
      academicConfig: configMap.isEmpty ? defaultAcademicConfig : AcademicConfig.fromJson(configMap),
      reminderRules: decodeReminderRules(jsonEncode(decoded['reminders'] ?? [])),
      remindersEnabled: decoded['remindersEnabled'] as bool? ?? true,
      // Backups da versão 1 não trazem os detalhes por disciplina: nesse
      // caso valem os dados-semente, como na primeira instalação.
      locations: decoded.containsKey('locations')
          ? SubjectDetailsStore.decodeLocations(jsonEncode(decoded['locations']))
          : seedLocations(),
      simulatedGrades: decoded.containsKey('simulatedGrades')
          ? SubjectDetailsStore.decodeGrades(jsonEncode(decoded['simulatedGrades']))
          : seedSimulatedGrades(),
      materials: decoded.containsKey('materials')
          ? SubjectDetailsStore.decodeMaterials(jsonEncode(decoded['materials']))
          : seedMaterials(),
      // Backups da versão 2 não trazem o progresso de estudo: nesse caso
      // ele começa vazio, sem apagar nenhum outro dado.
      studyProgress: decoded.containsKey('studyProgress')
          ? StudyProgressStore.decode(jsonEncode(decoded['studyProgress']))
          : <String, StudyProgress>{},
      // Backups da versão 3 não trazem as faltas: nesse caso a lista
      // começa vazia, sem apagar nenhum outro dado.
      attendance: decoded.containsKey('attendance')
          ? AttendanceStore.decode(jsonEncode(decoded['attendance']))
          : <AttendanceRecord>[],
    );
  }
}
