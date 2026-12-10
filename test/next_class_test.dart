import 'package:flutter_test/flutter_test.dart';
import 'package:ufscar_vida_academica/grade_simulator.dart';
import 'package:ufscar_vida_academica/next_class.dart';
import 'package:ufscar_vida_academica/planner_entries.dart';

PersonalScheduleEntry entry(String id, String day, int start, int end) {
  return PersonalScheduleEntry(id: id, courseCode: '07.121-8', day: day, startMinute: start, endMinute: end);
}

void main() {
  group('Próxima aula', () {
    final schedule = [
      entry('a', 'Segunda-feira', 600, 720),
      entry('b', 'Segunda-feira', 840, 960),
      entry('c', 'Terça-feira', 480, 720),
      entry('d', 'Quarta-feira', 480, 600),
    ];

    test('Encontra a próxima aula do mesmo dia', () {
      // Segunda-feira 11:00: a aula das 10:00 já começou, a próxima é 14:00.
      final next = findNextClass(schedule, DateTime(2026, 11, 9, 11, 0));
      expect(next, isNotNull);
      expect(next!.entry.id, 'b');
      expect(next.start, DateTime(2026, 11, 9, 14, 0));
    });

    test('Pula para o dia seguinte quando não há mais aula hoje', () {
      // Segunda-feira 15:00: próxima é terça 08:00.
      final next = findNextClass(schedule, DateTime(2026, 11, 9, 15, 0));
      expect(next, isNotNull);
      expect(next!.entry.id, 'c');
      expect(next.start, DateTime(2026, 11, 10, 8, 0));
    });

    test('Aula que começa agora conta como próxima', () {
      final next = findNextClass(schedule, DateTime(2026, 11, 9, 10, 0));
      expect(next, isNotNull);
      expect(next!.entry.id, 'a');
    });

    test('Sem grade não há próxima aula', () {
      expect(findNextClass(const [], DateTime(2026, 11, 9, 10, 0)), isNull);
    });

    test('Contagem regressiva em linguagem natural', () {
      final in80min = NextClass(entry: schedule[1], start: DateTime(2026, 11, 9, 14, 0));
      expect(formatCountdown(in80min, DateTime(2026, 11, 9, 12, 40)), 'em 1 h 20 min');
      expect(formatCountdown(in80min, DateTime(2026, 11, 9, 13, 15)), 'em 45 min');
      expect(formatCountdown(in80min, DateTime(2026, 11, 9, 14, 0)), 'começa agora');
      final tomorrow = NextClass(entry: schedule[2], start: DateTime(2026, 11, 10, 8, 0));
      expect(formatCountdown(tomorrow, DateTime(2026, 11, 9, 15, 0)), 'amanhã às 08:00');
      final wednesday = NextClass(entry: schedule[3], start: DateTime(2026, 11, 11, 8, 0));
      expect(formatCountdown(wednesday, DateTime(2026, 11, 9, 15, 0)), 'Quarta-feira às 08:00');
    });
  });

  group('Simulador de média final', () {
    test('Nota necessária para alcançar 6,0', () {
      // Notas 7,5 e 8,0; falta 1 avaliação: (6*3 - 15,5)/1 = 2,5.
      final required = requiredScore(currentScores: [7.5, 8.0], remainingCount: 1);
      expect(required, closeTo(2.5, 0.01));
    });

    test('Meta já garantida com zero nas restantes', () {
      // Notas 9,0 e 9,0; falta 1: (6*3 - 18)/1 = 0.
      expect(requiredScore(currentScores: [9.0, 9.0], remainingCount: 1), closeTo(0, 0.01));
      expect(targetAlreadyReached(currentScores: [9.0, 9.0], remainingCount: 1), isTrue);
    });

    test('Meta inalcançável mesmo com 10', () {
      // Notas 2,0 e 2,0; falta 1: (6*3 - 4)/1 = 14 > 10.
      expect(requiredScore(currentScores: [2.0, 2.0], remainingCount: 1), closeTo(14, 0.01));
      expect(targetUnreachable(currentScores: [2.0, 2.0], remainingCount: 1), isTrue);
    });

    test('Sem avaliações restantes não há simulação', () {
      expect(requiredScore(currentScores: [7.0], remainingCount: 0), isNull);
    });

    test('Cenários da média final com cada nota possível', () {
      final table = scenarioTable(currentScores: [7.0, 8.0], remainingCount: 1);
      // (15 + 6)/3 = 7,0 se tirar 6; (15 + 10)/3 = 8,33 se tirar 10.
      expect(table[6.0], closeTo(7.0, 0.01));
      expect(table[10.0], closeTo(8.33, 0.01));
      expect(table[5.0], closeTo(6.67, 0.01));
      expect(table.length, 6);
    });

    test('Meta personalizada diferente de 6,0', () {
      final required = requiredScore(currentScores: [8.0], remainingCount: 1, target: 9.0);
      expect(required, closeTo(10.0, 0.01));
    });
  });
}
