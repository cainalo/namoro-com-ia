import 'package:flutter/material.dart';

import '../planner_data.dart';
import '../theme.dart';

// Calendário mensal com as atividades da agenda.
//
// A função plannerTasksOnDay é pura e testada: ela filtra as atividades
// cuja data de prazo cai em um determinado dia.

List<PlannerTask> plannerTasksOnDay(List<PlannerTask> tasks, DateTime day) {
  return tasks
      .where((task) => task.dueAt.year == day.year && task.dueAt.month == day.month && task.dueAt.day == day.day)
      .toList();
}

const _monthNames = [
  'Janeiro',
  'Fevereiro',
  'Março',
  'Abril',
  'Maio',
  'Junho',
  'Julho',
  'Agosto',
  'Setembro',
  'Outubro',
  'Novembro',
  'Dezembro',
];

const _weekdayLabels = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

class MonthlyCalendar extends StatelessWidget {
  const MonthlyCalendar({
    super.key,
    required this.month,
    required this.tasks,
    required this.selectedDay,
    required this.onMonthChanged,
    required this.onDaySelected,
  });

  /// Primeiro dia do mês exibido.
  final DateTime month;
  final List<PlannerTask> tasks;
  final DateTime? selectedDay;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onDaySelected;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final firstDay = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leadingBlanks = firstDay.weekday % 7;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Mês anterior',
                  onPressed: () => onMonthChanged(DateTime(month.year, month.month - 1)),
                  icon: const Icon(Icons.chevron_left_rounded, color: navy),
                ),
                Expanded(
                  child: Text(
                    _monthNames[month.month - 1] + ' de ' + month.year.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: navy, fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  tooltip: 'Próximo mês',
                  onPressed: () => onMonthChanged(DateTime(month.year, month.month + 1)),
                  icon: const Icon(Icons.chevron_right_rounded, color: navy),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: _weekdayLabels
                  .map((label) => Expanded(
                        child: Text(label, textAlign: TextAlign.center, style: const TextStyle(color: muted, fontSize: 12, fontWeight: FontWeight.w800)),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 6),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 1.15,
              children: [
                for (var i = 0; i < leadingBlanks; i++) const SizedBox.shrink(),
                for (var day = 1; day <= daysInMonth; day++) _buildDayCell(DateTime(month.year, month.month, day), today),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayCell(DateTime date, DateTime today) {
    final dayTasks = plannerTasksOnDay(tasks, date);
    final hasOverdue = dayTasks.any((task) => !task.isDone && task.dueAt.isBefore(DateTime.now()));
    final isSelected = selectedDay != null &&
        selectedDay!.year == date.year &&
        selectedDay!.month == date.month &&
        selectedDay!.day == date.day;
    final isToday = date == today;
    return Material(
      color: isSelected ? navy : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: () => onDaySelected(date),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          decoration: isToday && !isSelected
              ? BoxDecoration(border: Border.all(color: ufscarBlue), borderRadius: BorderRadius.circular(10))
              : null,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                date.day.toString(),
                style: TextStyle(
                  color: isSelected ? Colors.white : navy,
                  fontSize: 13,
                  fontWeight: isSelected || isToday ? FontWeight.w900 : FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              if (dayTasks.isNotEmpty)
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: hasOverdue ? ufscarRed : orange,
                    shape: BoxShape.circle,
                  ),
                )
              else
                const SizedBox(width: 6, height: 6),
            ],
          ),
        ),
      ),
    );
  }
}
