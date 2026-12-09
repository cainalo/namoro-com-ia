import 'academic_data.dart';

// Formatação de datas, horas e nomes de disciplinas, em português.

String formatPlannerDate(DateTime value) {
  return value.day.toString().padLeft(2, '0') +
      '/' +
      value.month.toString().padLeft(2, '0') +
      '/' +
      value.year.toString();
}

String formatPlannerTime(DateTime value) {
  return value.hour.toString().padLeft(2, '0') + ':' + value.minute.toString().padLeft(2, '0');
}

String formatMinutes(int value) {
  final hours = value ~/ 60;
  final minutes = value % 60;
  return hours.toString().padLeft(2, '0') + ':' + minutes.toString().padLeft(2, '0');
}

String plannerCourseName(String? code) {
  if (code == null || code.isEmpty) return '';
  for (final unit in secondProfileUnits) {
    if (unit.code == code) return unit.name;
  }
  return code;
}
