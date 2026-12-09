import 'academic_data.dart';
import 'planner_entries.dart';

const _dayNames = <String, String>{
  'SEG': 'Segunda-feira',
  'TER': 'Terça-feira',
  'QUA': 'Quarta-feira',
  'QUI': 'Quinta-feira',
  'SEX': 'Sexta-feira',
  'SAB': 'Sábado',
};

/// Converte as referências de horário do catálogo — como
/// "TER 08 e TER 10 • QUA 08 e QUA 10" — nas aulas da grade semanal.
///
/// Cada código de horário equivale a um bloco de 2 horas (08 = 08:00–10:00,
/// 10 = 10:00–12:00, 14 = 14:00–16:00, 16 = 16:00–18:00). Blocos
/// consecutivos do mesmo dia viram uma única aula. Os dias e horários são os
/// do 2º perfil curricular de Bacharelado em Química, Campus São Carlos.
///
/// A sala não consta no catálogo: fica vazia para o estudante informar em
/// cada aula. Usado só na primeira abertura, quando ainda não há grade salva.
List<PersonalScheduleEntry> defaultScheduleEntries() {
  final entries = <PersonalScheduleEntry>[];
  for (final unit in secondProfileUnits) {
    final slotsByDay = <String, List<int>>{};
    for (final part in unit.scheduleReference.split('•')) {
      for (final token in part.split(' e ')) {
        final pieces = token.trim().split(' ');
        if (pieces.length != 2) continue;
        final day = _dayNames[pieces[0]];
        final hour = int.tryParse(pieces[1]);
        if (day == null || hour == null) continue;
        slotsByDay.putIfAbsent(day, () => []).add(hour);
      }
    }
    for (final dayEntry in slotsByDay.entries) {
      final hours = dayEntry.value..sort();
      var start = hours.first;
      var end = hours.first + 2;
      for (final hour in hours.skip(1)) {
        if (hour == end) {
          end = hour + 2;
        } else {
          entries.add(_entry(unit, dayEntry.key, start, end));
          start = hour;
          end = hour + 2;
        }
      }
      entries.add(_entry(unit, dayEntry.key, start, end));
    }
  }
  return entries;
}

PersonalScheduleEntry _entry(CourseUnit unit, String day, int startHour, int endHour) {
  final dayCode = _dayNames.entries.firstWhere((entry) => entry.value == day).key.toLowerCase();
  return PersonalScheduleEntry(
    id: 'grade-${unit.code}-$dayCode-$startHour',
    courseCode: unit.code,
    day: day,
    startMinute: startHour * 60,
    endMinute: endHour * 60,
    room: '',
  );
}
