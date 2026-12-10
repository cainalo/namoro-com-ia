import 'package:flutter/material.dart';

import '../academic_data.dart';
import '../format.dart';
import '../planner_entries.dart';
import '../theme.dart';

// Formulários e cartões da grade semanal e das avaliações.

class ScheduleEntryDialog extends StatefulWidget {
  const ScheduleEntryDialog({super.key, this.entry, this.units = secondProfileUnits});
  final PersonalScheduleEntry? entry;

  /// Disciplinas do catálogo ativo; vazio quando o catálogo do curso
  /// escolhido não está carregado — nesse caso a disciplina é digitada.
  final List<CourseUnit> units;

  @override
  State<ScheduleEntryDialog> createState() => _ScheduleEntryDialogState();
}

class _ScheduleEntryDialogState extends State<ScheduleEntryDialog> {
  static const days = ['Segunda-feira', 'Terça-feira', 'Quarta-feira', 'Quinta-feira', 'Sexta-feira', 'Sábado'];
  final formKey = GlobalKey<FormState>();
  late final TextEditingController roomController;
  late final TextEditingController courseController;
  late String courseCode;
  late String day;
  late TimeOfDay startTime;
  late TimeOfDay endTime;

  @override
  void initState() {
    super.initState();
    roomController = TextEditingController(text: widget.entry?.room ?? '');
    courseController = TextEditingController(text: widget.entry?.courseCode ?? '');
    courseCode = widget.entry?.courseCode ?? (widget.units.isNotEmpty ? widget.units.first.code : '');
    day = days.contains(widget.entry?.day) ? widget.entry!.day : days.first;
    startTime = widget.entry == null
        ? const TimeOfDay(hour: 8, minute: 0)
        : TimeOfDay(hour: widget.entry!.startMinute ~/ 60, minute: widget.entry!.startMinute % 60);
    endTime = widget.entry == null
        ? const TimeOfDay(hour: 10, minute: 0)
        : TimeOfDay(hour: widget.entry!.endMinute ~/ 60, minute: widget.entry!.endMinute % 60);
  }

  @override
  void dispose() {
    roomController.dispose();
    courseController.dispose();
    super.dispose();
  }

  Future<void> pickTime({required bool start}) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: start ? startTime : endTime,
    );
    if (selected == null) return;
    setState(() {
      if (start) {
        startTime = selected;
      } else {
        endTime = selected;
      }
    });
  }

  void save() {
    if (!formKey.currentState!.validate()) return;
    final resolvedCode = widget.units.isEmpty ? courseController.text.trim() : courseCode;
    if (resolvedCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Informe a disciplina da aula.')));
      return;
    }
    final startMinute = startTime.hour * 60 + startTime.minute;
    final endMinute = endTime.hour * 60 + endTime.minute;
    if (endMinute <= startMinute) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('O horário final deve ser posterior ao inicial.')));
      return;
    }
    Navigator.of(context).pop(PersonalScheduleEntry(
      id: widget.entry?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      courseCode: resolvedCode,
      day: day,
      startMinute: startMinute,
      endMinute: endMinute,
      room: roomController.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.entry == null ? 'Adicionar aula' : 'Editar aula'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.units.isEmpty)
                  TextFormField(
                    controller: courseController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Disciplina', hintText: 'Nome ou código da disciplina'),
                    validator: (value) => value == null || value.trim().isEmpty ? 'Informe a disciplina.' : null,
                  )
                else
                  DropdownButtonFormField<String>(
                    value: courseCode,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Disciplina'),
                    items: widget.units.map((unit) => DropdownMenuItem(
                      value: unit.code,
                      child: Text(unit.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    )).toList(),
                    onChanged: (value) { if (value != null) setState(() => courseCode = value); },
                  ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: day,
                  decoration: const InputDecoration(labelText: 'Dia da semana'),
                  items: days.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                  onChanged: (value) { if (value != null) setState(() => day = value); },
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => pickTime(start: true),
                        icon: const Icon(Icons.schedule_rounded, size: 17),
                        label: Text(formatMinutes(startTime.hour * 60 + startTime.minute)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => pickTime(start: false),
                        icon: const Icon(Icons.schedule_rounded, size: 17),
                        label: Text(formatMinutes(endTime.hour * 60 + endTime.minute)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: roomController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Sala (opcional)', prefixIcon: Icon(Icons.location_on_outlined)),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: save, child: const Text('Salvar aula')),
      ],
    );
  }
}

class GradeEntryDialog extends StatefulWidget {
  const GradeEntryDialog({super.key, this.units = secondProfileUnits});

  /// Disciplinas do catálogo ativo; vazio quando o catálogo do curso
  /// escolhido não está carregado — nesse caso a disciplina é digitada.
  final List<CourseUnit> units;

  @override
  State<GradeEntryDialog> createState() => _GradeEntryDialogState();
}

class _GradeEntryDialogState extends State<GradeEntryDialog> {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final scoreController = TextEditingController();
  final courseController = TextEditingController();
  String courseCode = '';

  @override
  void initState() {
    super.initState();
    courseCode = widget.units.isNotEmpty ? widget.units.first.code : '';
  }

  @override
  void dispose() {
    titleController.dispose();
    scoreController.dispose();
    courseController.dispose();
    super.dispose();
  }

  void save() {
    if (!formKey.currentState!.validate()) return;
    final resolvedCode = widget.units.isEmpty ? courseController.text.trim() : courseCode;
    if (resolvedCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Informe a disciplina da avaliação.')));
      return;
    }
    final score = double.tryParse(scoreController.text.trim().replaceAll(',', '.'));
    if (score == null || score < 0 || score > 10) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Informe uma nota entre 0 e 10.')));
      return;
    }
    Navigator.of(context).pop(PersonalGradeEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      courseCode: resolvedCode,
      title: titleController.text.trim(),
      score: score,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Adicionar avaliação'),
      content: SizedBox(
        width: 440,
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.units.isEmpty)
                TextFormField(
                  controller: courseController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Disciplina', hintText: 'Nome ou código da disciplina'),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Informe a disciplina.' : null,
                )
              else
                DropdownButtonFormField<String>(
                  value: courseCode,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Disciplina'),
                  items: widget.units.map((unit) => DropdownMenuItem(
                    value: unit.code,
                    child: Text(unit.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  )).toList(),
                  onChanged: (value) { if (value != null) setState(() => courseCode = value); },
                ),
              const SizedBox(height: 12),
              TextFormField(
                controller: titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Nome da avaliação', prefixIcon: Icon(Icons.edit_note_rounded)),
                validator: (value) => value == null || value.trim().isEmpty ? 'Informe o nome da avaliação.' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: scoreController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Nota (0 a 10)', prefixIcon: Icon(Icons.grade_outlined)),
                validator: (value) {
                  final parsed = double.tryParse((value ?? '').trim().replaceAll(',', '.'));
                  return parsed == null || parsed < 0 || parsed > 10 ? 'Digite uma nota entre 0 e 10.' : null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: save, child: const Text('Salvar nota')),
      ],
    );
  }
}

class PersonalScheduleTile extends StatelessWidget {
  const PersonalScheduleTile({super.key, required this.entry, required this.onEdit, required this.onDelete});
  final PersonalScheduleEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: ufscarSkyPale,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 86,
            child: Text(
              formatMinutes(entry.startMinute) + '\n' + formatMinutes(entry.endMinute),
              textAlign: TextAlign.center,
              style: const TextStyle(color: navy, fontSize: 11, height: 1.5, fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(width: 10),
          Container(width: 1, height: 39, color: line),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(plannerCourseName(entry.courseCode), maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: navy, fontSize: 13, fontWeight: FontWeight.w800)),
                if (entry.room.isNotEmpty)
                  Text(entry.room, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: muted, fontSize: 11)),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Opções da aula',
            onSelected: (value) {
              if (value == 'edit') onEdit();
              if (value == 'delete') onDelete();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'edit', child: Text('Editar')),
              PopupMenuItem(value: 'delete', child: Text('Excluir')),
            ],
          ),
        ],
      ),
    );
  }
}

class PersonalGradeTile extends StatelessWidget {
  const PersonalGradeTile({super.key, required this.entry, required this.onDelete});
  final PersonalGradeEntry entry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: ink, fontWeight: FontWeight.w700)),
                Text(entry.courseCode, style: const TextStyle(color: muted, fontSize: 10)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(entry.score.toStringAsFixed(1).replaceAll('.', ','),
              style: const TextStyle(color: navy, fontSize: 16, fontWeight: FontWeight.w900)),
          IconButton(
            tooltip: 'Excluir avaliação',
            visualDensity: VisualDensity.compact,
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded, color: muted, size: 19),
          ),
        ],
      ),
    );
  }
}
