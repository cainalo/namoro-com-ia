import 'package:flutter_test/flutter_test.dart';
import 'package:ufscar_vida_academica/attendance.dart';
import 'package:ufscar_vida_academica/curriculum.dart';
import 'package:ufscar_vida_academica/planner_data.dart';
import 'package:ufscar_vida_academica/planner_entries.dart';
import 'package:ufscar_vida_academica/services/backup.dart';
import 'package:ufscar_vida_academica/services/reminders.dart';

void main() {
  final task = PlannerTask(
    id: 'task-1',
    title: 'Revisar Química Orgânica',
    category: 'Prova',
    courseCode: '07.232-0',
    dueAt: DateTime(2026, 12, 15, 14, 30),
    notes: 'Capítulos 3 e 4',
  );
  final schedule = const PersonalScheduleEntry(
    id: 'aula-1',
    courseCode: '07.232-0',
    day: 'Segunda-feira',
    startMinute: 600,
    endMinute: 720,
    room: 'Q-201',
  );
  final grade = const PersonalGradeEntry(
    id: 'nota-1',
    courseCode: '07.232-0',
    title: 'Prova 1',
    score: 8.5,
  );

  test('exportar e importar o backup restaura todos os dados', () {
    final json = PlannerBackup.exportToJson(
      studentName: 'Maria Silva',
      studentRa: '123456',
      tasks: [task],
      schedule: [schedule],
      grades: [grade],
    );
    final restored = PlannerBackup.importFromJson(json);
    expect(restored.studentName, 'Maria Silva');
    expect(restored.studentRa, '123456');
    expect(restored.tasks.length, 1);
    expect(restored.tasks.first.title, 'Revisar Química Orgânica');
    expect(restored.tasks.first.dueAt, DateTime(2026, 12, 15, 14, 30));
    expect(restored.schedule.length, 1);
    expect(restored.schedule.first.room, 'Q-201');
    expect(restored.grades.length, 1);
    expect(restored.grades.first.score, 8.5);
  });

  test('um backup vazio restaura listas vazias sem erro', () {
    final json = PlannerBackup.exportToJson(
      studentName: '',
      studentRa: '',
      tasks: [],
      schedule: [],
      grades: [],
    );
    final restored = PlannerBackup.importFromJson(json);
    expect(restored.tasks, isEmpty);
    expect(restored.schedule, isEmpty);
    expect(restored.grades, isEmpty);
  });

  test('o backup restaura a configuração do curso e os lembretes', () {
    const config = AcademicConfig(
      campus: 'Campus Sorocaba',
      course: 'Engenharia de Produção',
      degree: 'Bacharelado',
      profile: '2º perfil',
    );
    const rules = [ReminderRule(taskId: 'task-1', kind: 'dayBefore', hour: 18, minute: 30)];
    final json = PlannerBackup.exportToJson(
      studentName: 'Maria Silva',
      studentRa: '123456',
      tasks: [task],
      schedule: [schedule],
      grades: [grade],
      academicConfig: config,
      reminderRules: rules,
      remindersEnabled: false,
    );
    final restored = PlannerBackup.importFromJson(json);
    expect(restored.academicConfig, config);
    expect(restored.reminderRules.length, 1);
    expect(restored.reminderRules.first.kind, 'dayBefore');
    expect(restored.reminderRules.first.hour, 18);
    expect(restored.remindersEnabled, isFalse);
  });

  test('um backup antigo sem curso e lembretes usa os padrões', () {
    final restored = PlannerBackup.importFromJson(
      '{"app": "ufscar-planner", "version": 1, "tasks": [], "schedule": [], "grades": []}',
    );
    expect(restored.academicConfig, defaultAcademicConfig);
    expect(restored.reminderRules, isEmpty);
    expect(restored.remindersEnabled, isTrue);
  });

  test('conteúdo que não é um backup é rejeitado', () {
    expect(() => PlannerBackup.importFromJson('não é json'), throwsFormatException);
    expect(() => PlannerBackup.importFromJson('{"outra": "coisa"}'), throwsFormatException);
    expect(() => PlannerBackup.importFromJson('[1, 2, 3]'), throwsFormatException);
  });

  test('backup de versão mais nova é rejeitado', () {
    expect(
      () => PlannerBackup.importFromJson('{"app": "ufscar-planner", "version": 99, "tasks": []}'),
      throwsFormatException,
    );
  });

  test('decodificar atividades inválidas retorna lista vazia', () {
    expect(decodePlannerTasks('não é json'), isEmpty);
    expect(decodePlannerTasks('{"a": 1}'), isEmpty);
    expect(decodePlannerTasks('[{"id": "x", "title": "  ", "dueAt": "2026-12-20T18:00:00.000"}]'), isEmpty);
  });

  test('backup v4 exporta e importa as faltas', () {
    final attendance = [
      AttendanceRecord(id: 'f1', courseCode: '07.121-8', date: DateTime(2026, 9, 1), minutes: 120),
      AttendanceRecord(id: 'f2', courseCode: '08.920-6', date: DateTime(2026, 9, 2), minutes: 240),
    ];
    final json = PlannerBackup.exportToJson(
      studentName: 'Maria Silva',
      studentRa: '123456',
      tasks: [task],
      schedule: [schedule],
      grades: [grade],
      attendance: attendance,
    );
    final restored = PlannerBackup.importFromJson(json);
    expect(restored.attendance.length, 2);
    expect(restored.attendance.first.courseCode, '07.121-8');
    expect(restored.attendance.first.minutes, 120);
    expect(restored.attendance.last.minutes, 240);
  });

  test('backup v3 sem faltas importa com lista de faltas vazia', () {
    final restored = PlannerBackup.importFromJson(
      '{"app": "ufscar-planner", "version": 3, "tasks": [], "schedule": [], "grades": []}',
    );
    expect(restored.attendance, isEmpty);
    expect(restored.tasks, isEmpty);
  });
}
