import 'planner_entries.dart';

// Próxima aula da grade semanal, a partir do momento atual.
//
// Procura nos próximos 7 dias a primeira aula cujo início ainda não
// passou, usando os dias da semana e os horários da grade. Se não houver
// nenhuma aula nos próximos 7 dias, retorna null.

const _weekdayNames = <int, String>{
  DateTime.monday: 'Segunda-feira',
  DateTime.tuesday: 'Terça-feira',
  DateTime.wednesday: 'Quarta-feira',
  DateTime.thursday: 'Quinta-feira',
  DateTime.friday: 'Sexta-feira',
  DateTime.saturday: 'Sábado',
  DateTime.sunday: 'Domingo',
};

class NextClass {
  const NextClass({required this.entry, required this.start});

  final PersonalScheduleEntry entry;

  /// Data e hora de início da próxima aula.
  final DateTime start;

  Duration timeUntil(DateTime now) => start.difference(now);
}

NextClass? findNextClass(List<PersonalScheduleEntry> schedule, DateTime now) {
  if (schedule.isEmpty) return null;
  for (var dayOffset = 0; dayOffset < 7; dayOffset++) {
    final day = DateTime(now.year, now.month, now.day).add(Duration(days: dayOffset));
    final dayName = _weekdayNames[day.weekday];
    if (dayName == null) continue;
    final dayEntries = schedule.where((entry) => entry.day == dayName).toList()
      ..sort((a, b) => a.startMinute.compareTo(b.startMinute));
    for (final entry in dayEntries) {
      final start = DateTime(day.year, day.month, day.day).add(Duration(minutes: entry.startMinute));
      if (!start.isBefore(now)) return NextClass(entry: entry, start: start);
    }
  }
  return null;
}

/// Contagem regressiva em linguagem natural: "em 1 h 20 min", "em 45 min",
/// "amanhã às 14:00", "começa agora".
String formatCountdown(NextClass next, DateTime now) {
  final until = next.timeUntil(now);
  if (until.inMinutes <= 0) return 'começa agora';
  final sameDay = next.start.year == now.year && next.start.month == now.month && next.start.day == now.day;
  if (!sameDay) {
    final tomorrow = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
    final isTomorrow = next.start.year == tomorrow.year && next.start.month == tomorrow.month && next.start.day == tomorrow.day;
    final time = _formatTime(next.start.hour, next.start.minute);
    if (isTomorrow) return 'amanhã às $time';
    final weekday = _weekdayNames[next.start.weekday] ?? '';
    return '$weekday às $time';
  }
  if (until.inHours >= 1) {
    final minutes = until.inMinutes % 60;
    return 'em ${until.inHours} h' + (minutes > 0 ? ' $minutes min' : '');
  }
  return 'em ${until.inMinutes} min';
}

String _formatTime(int hour, int minute) {
  return hour.toString().padLeft(2, '0') + ':' + minute.toString().padLeft(2, '0');
}
