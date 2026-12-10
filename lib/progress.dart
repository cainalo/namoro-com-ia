import 'academic_data.dart';
import 'attendance.dart';
import 'planner_data.dart';
import 'planner_entries.dart';
import 'subject_details.dart';

// Progresso do semestre calculado só a partir dos dados locais já
// existentes: avaliações registradas, atividades da agenda e aulas da
// grade. Nada aqui inventa notas, faltas ou avaliações: quando um dado
// não existe, a média fica sem valor e o painel mostra o estado vazio.
//
// Exceção explícita: as notas SIMULADAS parciais (inventadas a pedido do
// estudante, porque o semestre 2026/2 vai até 19/12/2026) entram no
// cálculo quando a disciplina não tem avaliação registrada, e a média é
// sempre marcada com `averageSimulated`, para o painel exibir o selo
// "Simulada — edite com suas notas reais". Avaliações registradas pelo
// estudante têm sempre prioridade sobre as simuladas.

class CourseProgress {
  const CourseProgress({
    required this.unit,
    required this.average,
    required this.gradeCount,
    required this.tasksDone,
    required this.tasksTotal,
    required this.classCount,
    this.averageSimulated = false,
  });

  final CourseUnit unit;

  /// Média das avaliações registradas, ou null quando não há nenhuma.
  final double? average;
  final int gradeCount;
  final int tasksDone;
  final int tasksTotal;
  final int classCount;

  /// Verdadeiro quando a média vem das notas simuladas parciais.
  final bool averageSimulated;

  double get taskCompletion => tasksTotal == 0 ? 0 : tasksDone / tasksTotal;
}

class SemesterProgress {
  const SemesterProgress({
    required this.totalCredits,
    required this.totalHours,
    required this.unitsCount,
    required this.tasksDone,
    required this.tasksTotal,
    required this.overallAverage,
    required this.upcoming,
    this.averageSimulated = false,
  });

  final int totalCredits;
  final int totalHours;
  final int unitsCount;
  final int tasksDone;
  final int tasksTotal;

  /// Média de todas as avaliações registradas, ou null quando não há nenhuma.
  final double? overallAverage;

  /// Próximas atividades pendentes, ordenadas por prazo.
  final List<PlannerTask> upcoming;

  /// Verdadeiro quando a média geral vem das notas simuladas parciais.
  final bool averageSimulated;

  double get taskCompletion => tasksTotal == 0 ? 0 : tasksDone / tasksTotal;
}

String formatScore(double? value) {
  if (value == null) return '—';
  return value.toStringAsFixed(1).replaceAll('.', ',');
}

/// Resumo do semestre em texto, pronto para copiar e compartilhar.
///
/// Usa só os dados locais já calculados: médias, tarefas, próximos
/// prazos e frequência. Médias simuladas são marcadas como tal.
String semesterSummaryText({
  required SemesterProgress semester,
  required List<CourseProgress> perCourse,
  required List<AttendanceSummary> attendance,
}) {
  final buffer = StringBuffer('UFSCar Planner — Resumo do semestre\n');
  buffer.writeln('Disciplinas: ${semester.unitsCount} • Créditos: ${semester.totalCredits} • Carga horária: ${semester.totalHours} h');
  buffer.writeln(
    'Média geral: ${formatScore(semester.overallAverage)}${semester.averageSimulated ? ' (parcial simulada)' : ''}',
  );
  buffer.writeln('Tarefas concluídas: ${semester.tasksDone} de ${semester.tasksTotal}');
  buffer.writeln();
  buffer.writeln('Por disciplina:');
  final attendanceByCode = {for (final item in attendance) item.unit.code: item};
  for (final item in perCourse) {
    final summary = attendanceByCode[item.unit.code];
    final attendanceText = summary == null
        ? 'sem faltas registradas'
        : 'faltas ${summary.missedHoursLabel} de ${summary.limitHoursLabel} (${attendanceStatusLabel(summary.status)})';
    buffer.writeln(
      '- ${item.unit.name}: média ${formatScore(item.average)}${item.averageSimulated ? ' (simulada)' : ''}; $attendanceText',
    );
  }
  if (semester.upcoming.isNotEmpty) {
    buffer.writeln();
    buffer.writeln('Próximos prazos:');
    for (final task in semester.upcoming) {
      buffer.writeln('- ${task.title}');
    }
  }
  return buffer.toString();
}

List<CourseProgress> computeCourseProgress({
  required List<CourseUnit> units,
  required List<PersonalGradeEntry> grades,
  required List<PlannerTask> tasks,
  required List<PersonalScheduleEntry> schedule,
  List<SimulatedGrades> simulatedGrades = const [],
}) {
  final simulatedByCode = {for (final item in simulatedGrades) item.courseCode: item};
  return units.map((unit) {
    final unitGrades = grades.where((entry) => entry.courseCode == unit.code).toList();
    final unitTasks = tasks.where((task) => task.courseCode == unit.code).toList();
    final simulated = simulatedByCode[unit.code];
    final simulatedAverage = simulated == null || simulated.assessments.isEmpty ? null : simulated.partialAverage;
    final hasSimulated = simulatedAverage != null;
    final average = unitGrades.isEmpty
        ? simulatedAverage
        : unitGrades.fold<double>(0, (sum, entry) => sum + entry.score) / unitGrades.length;
    return CourseProgress(
      unit: unit,
      average: average,
      gradeCount: unitGrades.isEmpty && hasSimulated ? (simulated?.assessments.length ?? 0) : unitGrades.length,
      tasksDone: unitTasks.where((task) => task.isDone).length,
      tasksTotal: unitTasks.length,
      classCount: schedule.where((entry) => entry.courseCode == unit.code).length,
      averageSimulated: unitGrades.isEmpty && hasSimulated,
    );
  }).toList();
}

SemesterProgress computeSemesterProgress({
  required List<CourseUnit> units,
  required List<PersonalGradeEntry> grades,
  required List<PlannerTask> tasks,
  int upcomingLimit = 5,
  List<SimulatedGrades> simulatedGrades = const [],
}) {
  final totalCredits = units.fold<int>(0, (sum, unit) => sum + unit.credits);
  final totalHours = units.fold<int>(0, (sum, unit) => sum + unit.hours);
  final hasSimulated = simulatedGrades.any((item) => item.assessments.isNotEmpty);
  final overallAverage = grades.isEmpty
      ? (hasSimulated ? semesterSimulatedAverage(simulatedGrades) : null)
      : grades.fold<double>(0, (sum, entry) => sum + entry.score) / grades.length;
  final upcoming = List<PlannerTask>.of(tasks.where((task) => !task.isDone))
    ..sort((a, b) => a.dueAt.compareTo(b.dueAt));
  return SemesterProgress(
    totalCredits: totalCredits,
    totalHours: totalHours,
    unitsCount: units.length,
    tasksDone: tasks.where((task) => task.isDone).length,
    tasksTotal: tasks.length,
    overallAverage: overallAverage,
    upcoming: upcoming.take(upcomingLimit).toList(),
    averageSimulated: grades.isEmpty && hasSimulated,
  );
}
