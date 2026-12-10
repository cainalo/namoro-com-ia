import 'package:flutter/material.dart';

import '../format.dart';
import '../planner_data.dart';
import '../services/reminders.dart';
import '../theme.dart';

// Diálogo para configurar os lembretes de uma atividade.
//
// Duas regras possíveis, cada uma com horário escolhido pelo estudante:
// avisar no dia do prazo ou um dia antes. Retorna a lista de regras
// resultante (só as ativas entram no agendamento).

class ReminderSettingsDialog extends StatefulWidget {
  const ReminderSettingsDialog({
    super.key,
    required this.task,
    required this.rules,
    required this.globalEnabled,
    required this.supported,
  });

  final PlannerTask task;
  final List<ReminderRule> rules;
  final bool globalEnabled;
  final bool supported;

  @override
  State<ReminderSettingsDialog> createState() => _ReminderSettingsDialogState();
}

class _ReminderSettingsDialogState extends State<ReminderSettingsDialog> {
  late ReminderRule sameDay;
  late ReminderRule dayBefore;

  @override
  void initState() {
    super.initState();
    ReminderRule fallback(String kind) => ReminderRule(taskId: widget.task.id, kind: kind, hour: 8, minute: 0, enabled: false);
    sameDay = widget.rules.where((rule) => rule.kind == 'sameDay').firstOrNull ?? fallback('sameDay');
    dayBefore = widget.rules.where((rule) => rule.kind == 'dayBefore').firstOrNull ?? fallback('dayBefore');
  }

  Future<void> pickTime(ReminderRule rule) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: rule.hour, minute: rule.minute),
    );
    if (selected == null) return;
    setState(() {
      if (rule.isDayBefore) {
        dayBefore = dayBefore.copyWith(hour: selected.hour, minute: selected.minute);
      } else {
        sameDay = sameDay.copyWith(hour: selected.hour, minute: selected.minute);
      }
    });
  }

  String timeLabel(ReminderRule rule) {
    return rule.hour.toString().padLeft(2, '0') + ':' + rule.minute.toString().padLeft(2, '0');
  }

  Widget ruleRow(ReminderRule rule) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(rule.label, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(
                rule.isDayBefore
                    ? 'Aviso em ' + formatPlannerDate(widget.task.dueAt.subtract(const Duration(days: 1)))
                    : 'Aviso em ' + formatPlannerDate(widget.task.dueAt),
                style: const TextStyle(color: muted, fontSize: 12),
              ),
              value: rule.enabled,
              onChanged: (value) {
                setState(() {
                  if (rule.isDayBefore) {
                    dayBefore = dayBefore.copyWith(enabled: value);
                  } else {
                    sameDay = sameDay.copyWith(enabled: value);
                  }
                });
              },
            ),
            if (rule.enabled)
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () => pickTime(rule),
                  icon: const Icon(Icons.schedule_rounded, size: 16),
                  label: Text('Às ' + timeLabel(rule)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void save() {
    Navigator.of(context).pop(<ReminderRule>[
      if (sameDay.enabled) sameDay,
      if (dayBefore.enabled) dayBefore,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Lembretes da atividade'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.task.title, style: const TextStyle(color: navy, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(
                'Prazo: ' + formatPlannerDate(widget.task.dueAt) + ' às ' + formatPlannerTime(widget.task.dueAt),
                style: const TextStyle(color: muted, fontSize: 12),
              ),
              const SizedBox(height: 14),
              if (!widget.supported)
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(color: ufscarSkyPale, borderRadius: BorderRadius.circular(12)),
                  child: const Text(
                    'Nesta versão web os lembretes não são suportados pelo navegador. Eles funcionam no aplicativo Android.',
                    style: TextStyle(color: navy, fontSize: 12, height: 1.5),
                  ),
                )
              else if (!widget.globalEnabled)
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(color: ufscarSkyPale, borderRadius: BorderRadius.circular(12)),
                  child: const Text(
                    'Os lembretes estão desligados no aplicativo. Ative-os na Agenda para que os avisos desta atividade sejam agendados.',
                    style: TextStyle(color: navy, fontSize: 12, height: 1.5),
                  ),
                ),
              const SizedBox(height: 12),
              ruleRow(sameDay),
              const SizedBox(height: 10),
              ruleRow(dayBefore),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: save, child: const Text('Salvar lembretes')),
      ],
    );
  }
}
