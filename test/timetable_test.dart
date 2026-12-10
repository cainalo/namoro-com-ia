import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ufscar_vida_academica/academic_data.dart';
import 'package:ufscar_vida_academica/planner_entries.dart';
import 'package:ufscar_vida_academica/theme.dart';
import 'package:ufscar_vida_academica/widgets/timetable.dart';

void main() {
  group('Grade semanal visual', () {
    final entries = [
      const PersonalScheduleEntry(id: 'a', courseCode: '07.121-8', day: 'Terça-feira', startMinute: 840, endMinute: 960),
      const PersonalScheduleEntry(id: 'b', courseCode: '07.121-8', day: 'Sexta-feira', startMinute: 480, endMinute: 600),
      const PersonalScheduleEntry(id: 'c', courseCode: '08.920-6', day: 'Segunda-feira', startMinute: 840, endMinute: 960),
      const PersonalScheduleEntry(id: 'd', courseCode: '08.920-6', day: 'Quarta-feira', startMinute: 960, endMinute: 1080),
    ];

    test('Dias com aula na ordem da semana', () {
      expect(timetableDays(entries), ['Segunda-feira', 'Terça-feira', 'Quarta-feira', 'Sexta-feira']);
      expect(timetableDays(const []), isEmpty);
    });

    test('Posição e altura dos blocos na grade', () {
      // Grade começa às 08:00 com 62 px por hora.
      expect(timetableTop(480), 0);
      expect(timetableTop(600), closeTo(124, 0.01));
      expect(timetableTop(840), closeTo(372, 0.01));
      // Bloco de 2 h tem 124 px; bloco de 4 h tem 248 px.
      expect(timetableHeight(480, 600), closeTo(124, 0.01));
      expect(timetableHeight(480, 720), closeTo(248, 0.01));
    });

    test('Cada disciplina tem uma cor estável da paleta da UFSCar', () {
      final first = subjectTimetableColor('07.121-8', secondProfileUnits);
      final second = subjectTimetableColor('07.232-0', secondProfileUnits);
      final third = subjectTimetableColor('08.920-6', secondProfileUnits);
      expect(first, ufscarBlue);
      expect(second, ufscarOrange);
      expect(third, const Color(0xFF0E7C7B));
      expect(third, isNot(second));
      // Repetir a chamada devolve a mesma cor.
      expect(subjectTimetableColor('07.121-8', secondProfileUnits), first);
    });
  });
}
