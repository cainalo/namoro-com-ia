import 'package:flutter_test/flutter_test.dart';
import 'package:ufscar_vida_academica/default_schedule.dart';

void main() {
  test('a grade inicial tem 14 aulas, uma por bloco de dias e horários', () {
    final entries = defaultScheduleEntries();
    expect(entries.length, 14);
    final ids = entries.map((entry) => entry.id).toSet();
    expect(ids.length, entries.length);
    expect(entries.every((entry) => entry.room.isEmpty), isTrue);
    expect(entries.every((entry) => entry.courseCode.isNotEmpty), isTrue);
  });

  test('blocos consecutivos do mesmo dia viram uma única aula', () {
    final entries = defaultScheduleEntries();
    final inorganic = entries.where((entry) => entry.courseCode == '07.107-2').toList();
    expect(inorganic.length, 3);
    expect(inorganic.map((entry) => '${entry.day} ${entry.startMinute}-${entry.endMinute}'), [
      'Terça-feira 480-720',
      'Quarta-feira 480-720',
      'Quinta-feira 480-720',
    ]);
  });

  test('disciplinas de um só bloco por dia geram uma aula por dia', () {
    final entries = defaultScheduleEntries();
    final organic = entries.where((entry) => entry.courseCode == '07.232-0').toList();
    expect(organic.map((entry) => '${entry.day} ${entry.startMinute}-${entry.endMinute}'), [
      'Segunda-feira 600-720',
      'Quinta-feira 960-1080',
    ]);
    final calculus = entries.where((entry) => entry.courseCode == '08.920-6').toList();
    expect(calculus.map((entry) => '${entry.day} ${entry.startMinute}-${entry.endMinute}'), [
      'Segunda-feira 840-960',
      'Quarta-feira 960-1080',
    ]);
  });

  test('não há aulas no sábado', () {
    final entries = defaultScheduleEntries();
    expect(entries.any((entry) => entry.day == 'Sábado'), isFalse);
  });
}
