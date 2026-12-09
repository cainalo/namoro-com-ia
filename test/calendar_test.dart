import 'package:flutter_test/flutter_test.dart';
import 'package:ufscar_vida_academica/planner_data.dart';
import 'package:ufscar_vida_academica/screens/calendar_screen.dart';

void main() {
  final tasks = [
    PlannerTask(id: 'a', title: 'Prova 1', category: 'Prova', dueAt: DateTime(2026, 12, 15, 9), isDone: false),
    PlannerTask(id: 'b', title: 'Trabalho', category: 'Trabalho', dueAt: DateTime(2026, 12, 15, 18, 30), isDone: true),
    PlannerTask(id: 'c', title: 'Leitura', category: 'Leitura', dueAt: DateTime(2026, 12, 16, 10), isDone: false),
  ];

  test('atividades do dia são encontradas, incluindo as concluídas', () {
    final found = plannerTasksOnDay(tasks, DateTime(2026, 12, 15));
    expect(found.map((task) => task.id).toList(), ['a', 'b']);
  });

  test('um dia sem atividades retorna lista vazia', () {
    expect(plannerTasksOnDay(tasks, DateTime(2026, 12, 20)), isEmpty);
  });

  test('a hora do prazo não muda o dia da atividade', () {
    final found = plannerTasksOnDay(tasks, DateTime(2026, 12, 16, 23, 59));
    expect(found.map((task) => task.id).toList(), ['c']);
  });
}
