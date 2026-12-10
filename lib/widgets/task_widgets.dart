import 'package:flutter/material.dart';

import '../academic_data.dart';
import '../format.dart';
import '../planner_data.dart';
import '../theme.dart';
import 'common.dart';

// Cartão e formulário de uma atividade da agenda.

class PlannerTaskCard extends StatelessWidget {
  const PlannerTaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    this.hasReminder = false,
    this.onReminder,
  });
  final PlannerTask task;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  /// Verdadeiro quando a atividade tem pelo menos um lembrete ativo.
  final bool hasReminder;

  /// Abre a configuração de lembretes da atividade; null esconde o sino.
  final VoidCallback? onReminder;

  @override
  Widget build(BuildContext context) {
    final isOverdue = !task.isDone && task.dueAt.isBefore(DateTime.now());
    final course = plannerCourseName(task.courseCode);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(value: task.isDone, onChanged: (value) => onToggle(value ?? false), activeColor: navy),
            const SizedBox(width: 5),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(spacing: 6, runSpacing: 6, children: [
                  SmallTag(label: task.category),
                  if (course.isNotEmpty) SmallTag(label: course),
                ]),
                const SizedBox(height: 8),
                Text(task.title, style: TextStyle(
                  color: task.isDone ? muted : navy,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  decoration: task.isDone ? TextDecoration.lineThrough : TextDecoration.none,
                )),
                if (task.notes.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(task.notes, style: const TextStyle(color: muted, fontSize: 13, height: 1.4)),
                ],
                const SizedBox(height: 8),
                Row(children: [
                  Icon(isOverdue ? Icons.warning_amber_rounded : Icons.schedule_rounded, size: 15, color: isOverdue ? ufscarRed : muted),
                  const SizedBox(width: 5),
                  Expanded(child: Text(
                    (isOverdue ? 'Atrasada • ' : task.isDone ? 'Concluída • ' : 'Prazo • ') +
                        formatPlannerDate(task.dueAt) + ' às ' + formatPlannerTime(task.dueAt),
                    style: TextStyle(color: isOverdue ? ufscarRed : muted, fontSize: 12, fontWeight: isOverdue ? FontWeight.w800 : FontWeight.w600),
                  )),
                ]),
              ],
            )),
            const SizedBox(width: 4),
            Column(children: [
              if (onReminder != null)
                IconButton(
                  tooltip: hasReminder ? 'Lembretes ativos' : 'Configurar lembretes',
                  onPressed: onReminder,
                  icon: Icon(hasReminder ? Icons.notifications_rounded : Icons.notifications_outlined, size: 19),
                  color: hasReminder ? orange : muted,
                ),
              IconButton(tooltip: 'Editar atividade', onPressed: onEdit, icon: const Icon(Icons.edit_outlined, size: 19), color: navy),
              IconButton(tooltip: 'Excluir atividade', onPressed: onDelete, icon: const Icon(Icons.delete_outline_rounded, size: 19), color: muted),
            ]),
          ],
        ),
      ),
    );
  }
}

class PlannerTaskDialog extends StatefulWidget {
  const PlannerTaskDialog({super.key, this.task, this.units = secondProfileUnits});
  final PlannerTask? task;

  /// Disciplinas disponíveis para associação; vazio quando o catálogo
  /// do curso escolhido não está carregado.
  final List<CourseUnit> units;
  @override
  State<PlannerTaskDialog> createState() => _PlannerTaskDialogState();
}

class _PlannerTaskDialogState extends State<PlannerTaskDialog> {
  static const categories = ['Atividade', 'Prova', 'Trabalho', 'Leitura', 'Outro'];
  final formKey = GlobalKey<FormState>();
  late final TextEditingController titleController;
  late final TextEditingController notesController;
  late DateTime dueAt;
  late String category;
  late String courseCode;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.task?.title ?? '');
    notesController = TextEditingController(text: widget.task?.notes ?? '');
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    dueAt = widget.task?.dueAt ?? DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 18);
    category = categories.contains(widget.task?.category) ? widget.task!.category : categories.first;
    final existingCode = widget.task?.courseCode ?? '';
    courseCode = widget.units.any((unit) => unit.code == existingCode) ? existingCode : '';
  }

  @override
  void dispose() {
    titleController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final selected = await showDatePicker(context: context, initialDate: dueAt, firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (selected == null) return;
    setState(() => dueAt = DateTime(selected.year, selected.month, selected.day, dueAt.hour, dueAt.minute));
  }

  Future<void> pickTime() async {
    final selected = await showTimePicker(context: context, initialTime: TimeOfDay(hour: dueAt.hour, minute: dueAt.minute));
    if (selected == null) return;
    setState(() => dueAt = DateTime(dueAt.year, dueAt.month, dueAt.day, selected.hour, selected.minute));
  }

  void save() {
    if (!formKey.currentState!.validate()) return;
    Navigator.of(context).pop(PlannerTask(
      id: widget.task?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: titleController.text.trim(),
      category: category,
      courseCode: courseCode.isEmpty ? null : courseCode,
      dueAt: dueAt,
      notes: notesController.text.trim(),
      isDone: widget.task?.isDone ?? false,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.task == null ? 'Nova atividade' : 'Editar atividade'),
      content: SizedBox(
        width: 470,
        child: Form(
          key: formKey,
          child: SingleChildScrollView(child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: titleController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'O que você precisa fazer?', prefixIcon: Icon(Icons.edit_note_rounded)),
                validator: (value) => value == null || value.trim().isEmpty ? 'Informe um título.' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: category,
                decoration: const InputDecoration(labelText: 'Tipo de atividade'),
                items: categories.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                onChanged: (value) { if (value != null) setState(() => category = value); },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: courseCode,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Disciplina (opcional)'),
                items: [
                  const DropdownMenuItem(value: '', child: Text('Sem disciplina')),
                  ...widget.units.map((unit) => DropdownMenuItem(
                    value: unit.code,
                    child: Text(unit.code + ' • ' + unit.name, overflow: TextOverflow.ellipsis),
                  )),
                ],
                onChanged: (value) { if (value != null) setState(() => courseCode = value); },
              ),
              const SizedBox(height: 14),
              const Text('Prazo', style: TextStyle(color: navy, fontWeight: FontWeight.w800)),
              const SizedBox(height: 7),
              Wrap(spacing: 8, runSpacing: 8, children: [
                OutlinedButton.icon(onPressed: pickDate, icon: const Icon(Icons.calendar_today_outlined, size: 16), label: Text(formatPlannerDate(dueAt))),
                OutlinedButton.icon(onPressed: pickTime, icon: const Icon(Icons.schedule_rounded, size: 16), label: Text(formatPlannerTime(dueAt))),
              ]),
              const SizedBox(height: 12),
              TextFormField(
                controller: notesController,
                textCapitalization: TextCapitalization.sentences,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Observações (opcional)', alignLabelWithHint: true),
              ),
            ],
          )),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: save, child: const Text('Salvar')),
      ],
    );
  }
}
