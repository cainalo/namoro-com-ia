import 'package:flutter/material.dart';

import '../attendance.dart';
import '../format.dart';
import '../theme.dart';

// Widgets do controle de faltas: selo de status e diálogo para registrar
// uma falta.

class AttendanceStatusChip extends StatelessWidget {
  const AttendanceStatusChip({super.key, required this.status});
  final AttendanceStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color background, Color foreground) = switch (status) {
      AttendanceStatus.ok => (ufscarGreenSoft, ufscarGreen),
      AttendanceStatus.warning => (ufscarOrangeSoft, orange),
      AttendanceStatus.risk => (ufscarRed.withValues(alpha: 0.10), ufscarRed),
      AttendanceStatus.failed => (ufscarRed, Colors.white),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(20)),
      child: Text(
        attendanceStatusLabel(status),
        style: TextStyle(color: foreground, fontSize: 11, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class AbsenceDialog extends StatefulWidget {
  const AbsenceDialog({super.key, required this.courseCode});
  final String courseCode;

  @override
  State<AbsenceDialog> createState() => _AbsenceDialogState();
}

class _AbsenceDialogState extends State<AbsenceDialog> {
  DateTime date = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
  int minutes = 120;

  Future<void> pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime.now(),
    );
    if (selected != null) setState(() => date = DateTime(selected.year, selected.month, selected.day));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Registrar falta'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Informe o dia e a duração da aula que você perdeu. O limite é 25% da carga horária da disciplina.',
              style: TextStyle(color: muted, height: 1.45),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: pickDate,
              icon: const Icon(Icons.calendar_today_rounded, size: 18),
              label: Text('Dia da falta: ' + formatPlannerDate(date)),
            ),
            const SizedBox(height: 14),
            const Text('Duração da aula perdida', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 120, label: Text('2 h')),
                ButtonSegment(value: 240, label: Text('4 h')),
              ],
              selected: {minutes},
              onSelectionChanged: (selected) => setState(() => minutes = selected.first),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            AttendanceRecord(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              courseCode: widget.courseCode,
              date: date,
              minutes: minutes,
            ),
          ),
          child: const Text('Registrar falta'),
        ),
      ],
    );
  }
}
