import 'package:flutter/material.dart';

import '../academic_data.dart';
import '../format.dart';
import '../planner_entries.dart';
import '../theme.dart';

// Grade semanal visual: tabela da semana com os blocos de aula por dia.
//
// Os blocos usam as aulas da grade (dias e horários reais do catálogo ou
// informados pelo estudante) e uma cor por disciplina, sempre nas cores
// da UFSCar. Uma linha marca o horário atual no dia de hoje.

const double timetableHourHeight = 62;
const int timetableStartMinute = 8 * 60;
const int timetableEndMinute = 18 * 60;

const _orderedDays = [
  'Segunda-feira',
  'Terça-feira',
  'Quarta-feira',
  'Quinta-feira',
  'Sexta-feira',
  'Sábado',
];

const _dayShort = {
  'Segunda-feira': 'SEG',
  'Terça-feira': 'TER',
  'Quarta-feira': 'QUA',
  'Quinta-feira': 'QUI',
  'Sexta-feira': 'SEX',
  'Sábado': 'SÁB',
};

/// Dias com aula, na ordem da semana.
List<String> timetableDays(List<PersonalScheduleEntry> entries) {
  final present = entries.map((entry) => entry.day).toSet();
  return _orderedDays.where((day) => present.contains(day)).toList();
}

/// Posição vertical (em pixels) do início de uma aula na grade.
double timetableTop(int startMinute, {double hourHeight = timetableHourHeight}) {
  return (startMinute - timetableStartMinute) / 60 * hourHeight;
}

/// Altura (em pixels) do bloco de uma aula na grade.
double timetableHeight(int startMinute, int endMinute, {double hourHeight = timetableHourHeight}) {
  return (endMinute - startMinute) / 60 * hourHeight;
}

/// Cor da disciplina na grade: uma cor por disciplina, na ordem do
/// catálogo, sempre dentro da paleta da UFSCar.
Color subjectTimetableColor(String code, List<CourseUnit> units) {
  const palette = [
    ufscarDeep,
    ufscarBlue,
    ufscarOrange,
    ufscarGreen,
    Color(0xFF0E7C7B),
    Color(0xFFB7791F),
  ];
  final index = units.indexWhere((unit) => unit.code == code);
  if (index < 0) return palette[code.hashCode.abs() % palette.length];
  return palette[index % palette.length];
}

class WeeklyTimetable extends StatelessWidget {
  const WeeklyTimetable({
    super.key,
    required this.entries,
    required this.units,
    required this.now,
    this.onEntryTap,
  });

  final List<PersonalScheduleEntry> entries;
  final List<CourseUnit> units;
  final DateTime now;
  final void Function(PersonalScheduleEntry entry)? onEntryTap;

  @override
  Widget build(BuildContext context) {
    final days = timetableDays(entries);
    if (days.isEmpty) return const SizedBox.shrink();
    final gridHeight = timetableHeight(timetableStartMinute, timetableEndMinute);
    final nowMinutes = now.hour * 60 + now.minute;
    final todayName = _orderedDays.length > now.weekday - 1 ? _orderedDays[now.weekday - 1] : '';
    final showNow = days.contains(todayName) && nowMinutes >= timetableStartMinute && nowMinutes <= timetableEndMinute;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
        child: Column(
          children: [
            Row(
              children: [
                const SizedBox(width: 44),
                ...days.map((day) => Expanded(
                      child: Text(
                        _dayShort[day] ?? day,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: day == todayName ? orange : navy,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    )),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: gridHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 44,
                    child: Stack(
                      children: [
                        for (var hour = 8; hour <= 18; hour += 2)
                          Positioned(
                            top: timetableTop(hour * 60) - 7,
                            left: 0,
                            right: 6,
                            child: Text(
                              formatMinutes(hour * 60),
                              textAlign: TextAlign.right,
                              style: const TextStyle(color: muted, fontSize: 10, fontWeight: FontWeight.w700),
                            ),
                          ),
                      ],
                    ),
                  ),
                  ...days.map((day) {
                    final dayEntries = entries.where((entry) => entry.day == day).toList()
                      ..sort((a, b) => a.startMinute.compareTo(b.startMinute));
                    return Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: day == todayName ? ufscarSkyPale.withValues(alpha: 0.55) : cream,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Stack(
                          children: [
                            for (var hour = 8; hour <= 18; hour += 2)
                              Positioned(
                                top: timetableTop(hour * 60),
                                left: 0,
                                right: 0,
                                child: Container(height: 1, color: line.withValues(alpha: 0.6)),
                              ),
                            if (showNow && day == todayName)
                              Positioned(
                                top: timetableTop(nowMinutes) - 1,
                                left: 0,
                                right: 0,
                                child: Container(height: 2, color: ufscarOrange),
                              ),
                            ...dayEntries.map((entry) {
                              final color = subjectTimetableColor(entry.courseCode, units);
                              return Positioned(
                                top: timetableTop(entry.startMinute) + 2,
                                left: 2,
                                right: 2,
                                height: timetableHeight(entry.startMinute, entry.endMinute) - 4,
                                child: GestureDetector(
                                  onTap: onEntryTap == null ? null : () => onEntryTap!(entry),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: color,
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          plannerCourseName(entry.courseCode),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(color: Colors.white, fontSize: 10, height: 1.25, fontWeight: FontWeight.w800),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          formatMinutes(entry.startMinute) + '–' + formatMinutes(entry.endMinute),
                                          style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 9, fontWeight: FontWeight.w700),
                                        ),
                                        if (entry.room.isNotEmpty)
                                          Text(
                                            entry.room,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 9),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
