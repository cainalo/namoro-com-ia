import 'academic_data.dart';
import 'planner_data.dart';
import 'planner_entries.dart';

// Progresso do semestre calculado só a partir dos dados locais já
// existentes: avaliações registradas, atividades da agenda e aulas da
// grade. Nada aqui inventa notas, faltas ou avaliações: quando um dado
// não existe, a média fica sem valor e o painel mostra o estado vazio.

class CourseProgress {
  const CourseProgress({
    required this.unit,
    required this.average,
    required this.gradeCount,
    required this.tasksDone,
    required this.tasksTotal,
    required this.classCount,
  });

  final CourseUnit unit;

  /// Média das avaliações registradas, ou null quando não há nenhuma.
  final double? average;
  final int gradeCount;
  final int tasksDone;
  final int tasksTotal;
  final int classCount;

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

  double get taskCompletion => tasksTotal == 0 ? 0 : tasksDone / tasksTotal;
}

String formatScore(double? value) {
  if (value == null) return '—';
  return value.toStringAsFixed(1).replaceAll('.', ',');
}

List<CourseProgress> computeCourseProgress({
  required List<CourseUnit> units,
  required List<PersonalGradeEntry> grades,
  required List<PlannerTask> tasks,
  required List<PersonalScheduleEntry> schedule,
}) {
  return units.map((unit) {
    final unitGrades = grades.where((entry) => entry.courseCode == unit.code).toList();
    final unitTasks = tasks.where((task) => task.courseCode == unit.code).toList();
    final average = unitGrades.isEmpty
        ? null
        : unitGrades.fold<double>(0, (sum, entry) => sum + entry.score) / unitGrades.length;
    return CourseProgress(
      unit: unit,
      average: average,
      gradeCount: unitGrades.length,
      tasksDone: unitTasks.where((task) => task.isDone).length,
      tasksTotal: unitTasks.length,
      classCount: schedule.where((entry) => entry.courseCode == unit.code).length,
    );
  }).toList();
}

SemesterProgress computeSemesterProgress({
  required List<CourseUnit> units,
  required List<PersonalGradeEntry> grades,
  required List<PlannerTask> tasks,
  int upcomingLimit = 5,
}) {
  final totalCredits = units.fold<int>(0, (sum, unit) => sum + unit.credits);
  final totalHours = units.fold<int>(0, (sum, unit) => sum + unit.hours);
  final overallAverage = grades.isEmpty
      ? null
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
  );
}
