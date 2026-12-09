import 'package:flutter_test/flutter_test.dart';
import 'package:ufscar_vida_academica/planner_data.dart';

void main() {
  test('uma atividade pode ser serializada e restaurada', () {
    final dueAt = DateTime(2026, 12, 15, 14, 30);
    final task = PlannerTask(
      id: 'task-1',
      title: 'Revisar Química Orgânica',
      category: 'Prova',
      courseCode: '07.232-0',
      dueAt: dueAt,
      notes: 'Capítulos 3 e 4',
    );
    final restored = PlannerTask.fromJson(task.toJson());
    expect(restored.id, task.id);
    expect(restored.title, task.title);
    expect(restored.category, task.category);
    expect(restored.courseCode, task.courseCode);
    expect(restored.dueAt, dueAt);
    expect(restored.notes, task.notes);
    expect(restored.isDone, isFalse);
  });

  test('concluir uma atividade preserva seus dados', () {
    final dueAt = DateTime(2026, 12, 18, 9);
    final task = PlannerTask(id: 'task-2', title: 'Entregar relatório', category: 'Trabalho', dueAt: dueAt, notes: 'Enviar em PDF');
    final completed = task.copyWith(isDone: true);
    expect(completed.isDone, isTrue);
    expect(completed.id, task.id);
    expect(completed.title, task.title);
    expect(completed.dueAt, dueAt);
    expect(completed.notes, task.notes);
  });

  test('campos opcionais ausentes recebem valores seguros', () {
    final task = PlannerTask.fromJson({'id': 'task-3', 'title': 'Ler artigo', 'dueAt': '2026-12-20T18:00:00.000'});
    expect(task.category, 'Atividade');
    expect(task.courseCode, isNull);
    expect(task.notes, isEmpty);
    expect(task.isDone, isFalse);
  });
}
