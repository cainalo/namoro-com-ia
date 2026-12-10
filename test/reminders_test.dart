import 'package:flutter_test/flutter_test.dart';
import 'package:ufscar_vida_academica/planner_data.dart';
import 'package:ufscar_vida_academica/services/reminders.dart';

void main() {
  final task = PlannerTask(
    id: 'task-1',
    title: 'Prova de Química Orgânica',
    category: 'Prova',
    courseCode: '07.232-0',
    dueAt: DateTime(2026, 12, 15, 14, 30),
  );

  test('lembrete no dia dispara no prazo, no horário escolhido', () {
    final rule = const ReminderRule(taskId: 'task-1', kind: 'sameDay', hour: 8, minute: 0);
    expect(reminderDateTime(task, rule), DateTime(2026, 12, 15, 8, 0));
  });

  test('lembrete de um dia antes dispara no dia anterior, no horário escolhido', () {
    final rule = const ReminderRule(taskId: 'task-1', kind: 'dayBefore', hour: 18, minute: 30);
    expect(reminderDateTime(task, rule), DateTime(2026, 12, 14, 18, 30));
  });

  test('regra desligada não gera lembrete', () {
    final rule = const ReminderRule(taskId: 'task-1', kind: 'sameDay', hour: 8, minute: 0, enabled: false);
    expect(reminderDateTime(task, rule), isNull);
    expect(reminderDateTimes(task, [rule]), isEmpty);
  });

  test('as datas dos lembretes de uma atividade vêm ordenadas', () {
    final rules = [
      const ReminderRule(taskId: 'task-1', kind: 'sameDay', hour: 8, minute: 0),
      const ReminderRule(taskId: 'task-1', kind: 'dayBefore', hour: 18, minute: 30),
      const ReminderRule(taskId: 'outra', kind: 'sameDay', hour: 8, minute: 0),
    ];
    expect(
      reminderDateTimes(task, rules),
      [DateTime(2026, 12, 14, 18, 30), DateTime(2026, 12, 15, 8, 0)],
    );
    expect(taskHasReminder('task-1', rules), isTrue);
    expect(taskHasReminder('sem-lembrete', rules), isFalse);
  });

  test('regras inválidas são descartadas na decodificação', () {
    expect(decodeReminderRules('não é json'), isEmpty);
    expect(decodeReminderRules('[{"taskId": "", "kind": "sameDay", "hour": 8, "minute": 0}]'), isEmpty);
    final rules = decodeReminderRules(
      '[{"taskId": "task-1", "kind": "dayBefore", "hour": 25, "minute": 90, "enabled": true}]',
    );
    expect(rules.length, 1);
    expect(rules.first.hour, 23);
    expect(rules.first.minute, 59);
  });

  test('regra sobrevive à serialização em JSON', () {
    const rule = ReminderRule(taskId: 'task-1', kind: 'dayBefore', hour: 18, minute: 30);
    final restored = ReminderRule.fromJson(rule.toJson());
    expect(restored.taskId, 'task-1');
    expect(restored.kind, 'dayBefore');
    expect(restored.hour, 18);
    expect(restored.minute, 30);
    expect(restored.enabled, isTrue);
  });
}
