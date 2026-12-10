import 'package:flutter_test/flutter_test.dart';
import 'package:ufscar_vida_academica/academic_data.dart';
import 'package:ufscar_vida_academica/attendance.dart';
import 'package:ufscar_vida_academica/planner_data.dart';
import 'package:ufscar_vida_academica/planner_entries.dart';
import 'package:ufscar_vida_academica/progress.dart';

void main() {
  final grades = [
    const PersonalGradeEntry(id: 'n1', courseCode: '07.232-0', title: 'Prova 1', score: 8.0),
    const PersonalGradeEntry(id: 'n2', courseCode: '07.232-0', title: 'Prova 2', score: 6.0),
    const PersonalGradeEntry(id: 'n3', courseCode: '08.920-6', title: 'Prova 1', score: 9.0),
  ];
  final tasks = [
    PlannerTask(id: 't1', title: 'Lista 1', category: 'Trabalho', courseCode: '07.232-0', dueAt: DateTime(2026, 12, 12, 18), isDone: true),
    PlannerTask(id: 't2', title: 'Lista 2', category: 'Trabalho', courseCode: '07.232-0', dueAt: DateTime(2026, 12, 14, 18)),
    PlannerTask(id: 't3', title: 'Prova', category: 'Prova', courseCode: '08.920-6', dueAt: DateTime(2026, 12, 11, 14)),
  ];
  const schedule = [
    PersonalScheduleEntry(id: 'a1', courseCode: '07.232-0', day: 'Segunda-feira', startMinute: 600, endMinute: 720),
    PersonalScheduleEntry(id: 'a2', courseCode: '07.232-0', day: 'Quinta-feira', startMinute: 960, endMinute: 1080),
    PersonalScheduleEntry(id: 'a3', courseCode: '08.920-6', day: 'Segunda-feira', startMinute: 840, endMinute: 960),
  ];

  test('média por disciplina usa só as avaliações registradas', () {
    final result = computeCourseProgress(
      units: secondProfileUnits,
      grades: grades,
      tasks: tasks,
      schedule: schedule,
    );
    final organica = result.firstWhere((item) => item.unit.code == '07.232-0');
    expect(organica.average, 7.0);
    expect(organica.gradeCount, 2);
    expect(organica.tasksDone, 1);
    expect(organica.tasksTotal, 2);
    expect(organica.classCount, 2);
    final calculo = result.firstWhere((item) => item.unit.code == '08.920-6');
    expect(calculo.average, 9.0);
    expect(calculo.tasksDone, 0);
    expect(calculo.tasksTotal, 1);
    expect(calculo.classCount, 1);
  });

  test('disciplina sem avaliação fica sem média, sem inventar nota', () {
    final result = computeCourseProgress(
      units: secondProfileUnits,
      grades: [],
      tasks: [],
      schedule: [],
    );
    expect(result.every((item) => item.average == null), isTrue);
    expect(result.every((item) => item.gradeCount == 0), isTrue);
    expect(result.every((item) => item.taskCompletion == 0), isTrue);
  });

  test('resumo do semestre soma créditos, horas e tarefas e ordena os próximos prazos', () {
    final result = computeSemesterProgress(units: secondProfileUnits, grades: grades, tasks: tasks);
    expect(result.totalCredits, secondProfileCredits);
    expect(result.totalHours, secondProfileHours);
    expect(result.unitsCount, secondProfileUnits.length);
    expect(result.tasksDone, 1);
    expect(result.tasksTotal, 3);
    expect(result.overallAverage, closeTo(23 / 3, 0.001));
    expect(result.upcoming.map((task) => task.id).toList(), ['t3', 't2']);
  });

  test('sem dados, o resumo fica vazio com média ausente', () {
    final result = computeSemesterProgress(units: secondProfileUnits, grades: [], tasks: []);
    expect(result.overallAverage, isNull);
    expect(result.tasksTotal, 0);
    expect(result.upcoming, isEmpty);
    expect(formatScore(null), '—');
    expect(formatScore(7.5), '7,5');
  });

  test('resumo do semestre em texto traz médias, faltas e prazos', () {
    final semester = computeSemesterProgress(units: secondProfileUnits, grades: grades, tasks: tasks);
    final perCourse = computeCourseProgress(units: secondProfileUnits, grades: grades, tasks: tasks, schedule: []);
    final attendance = computeAttendance(
      units: secondProfileUnits,
      records: [
        AttendanceRecord(id: 'f1', courseCode: '07.121-8', date: DateTime(2026, 9, 1), minutes: 120),
      ],
    );
    final text = semesterSummaryText(semester: semester, perCourse: perCourse, attendance: attendance);
    expect(text, contains('UFSCar Planner — Resumo do semestre'));
    expect(text, contains('Créditos: 24'));
    expect(text, contains('Química Inorgânica dos Elementos'));
    expect(text, contains('faltas 2 h de 15 h (Dentro do limite)'));
    expect(text, contains('Próximos prazos:'));
  });
}
