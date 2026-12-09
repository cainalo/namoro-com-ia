import 'package:flutter_test/flutter_test.dart';
import 'package:ufscar_vida_academica/planner_data.dart';
import 'package:ufscar_vida_academica/planner_entries.dart';
import 'package:ufscar_vida_academica/services/backup.dart';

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
}
