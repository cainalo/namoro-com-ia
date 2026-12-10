import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../academic_data.dart';
import '../attendance.dart';
import '../format.dart';
import '../planner_data.dart';
import '../planner_entries.dart';
import '../progress.dart';
import '../subject_details.dart';
import '../theme.dart';
import '../widgets/attendance_widgets.dart';
import '../widgets/common.dart';

// Painel de progresso do semestre.
//
// Tudo é calculado a partir dos dados locais: médias das avaliações
// registradas, tarefas concluídas e aulas da grade. Disciplinas sem
// avaliação registrada mostram o estado vazio, sem inventar nota.
//
// Exceção explícita: as notas simuladas parciais (inventadas a pedido do
// estudante, porque o semestre 2026/2 vai até 19/12/2026) entram no
// cálculo quando a disciplina não tem avaliação registrada, sempre com o
// selo "Simulada — edite com suas notas reais".

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.units,
    required this.grades,
    required this.tasks,
    required this.schedule,
    required this.onOpenGrades,
    required this.onOpenSchedule,
    required this.onOpenTasks,
    required this.onOpenProfile,
    this.simulatedGrades = const [],
    this.attendance = const [],
  });

  final List<CourseUnit> units;
  final List<PersonalGradeEntry> grades;
  final List<PlannerTask> tasks;
  final List<PersonalScheduleEntry> schedule;
  final VoidCallback onOpenGrades;
  final VoidCallback onOpenSchedule;
  final VoidCallback onOpenTasks;
  final VoidCallback onOpenProfile;
  final List<SimulatedGrades> simulatedGrades;
  final List<AttendanceRecord> attendance;

  @override
  Widget build(BuildContext context) {
    final semester = computeSemesterProgress(units: units, grades: grades, tasks: tasks, simulatedGrades: simulatedGrades);
    final perCourse = computeCourseProgress(units: units, grades: grades, tasks: tasks, schedule: schedule, simulatedGrades: simulatedGrades);
    final attendanceSummaries = computeAttendance(units: units, records: attendance);
    final attendanceByCode = {for (final item in attendanceSummaries) item.unit.code: item};
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Progresso do semestre',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 7),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: const Text(
                    'Seu desempenho a partir das avaliações registradas e das tarefas concluídas.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: muted, height: 1.45),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              if (semester.averageSimulated)
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: ufscarOrangeSoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: ufscarOrange.withValues(alpha: 0.35)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SimulatedBadge(),
                      SizedBox(height: 8),
                      Text(
                        semesterEndNote,
                        style: TextStyle(color: ink, fontSize: 12, height: 1.45),
                      ),
                    ],
                  ),
                ),
              if (semester.averageSimulated) const SizedBox(height: 16),
              OverviewPanel(
                title: 'Resumo do semestre',
                icon: Icons.trending_up_rounded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryItem(
                            label: 'Créditos',
                            value: semester.totalCredits.toString(),
                            detail: semester.totalHours.toString() + ' h no semestre',
                          ),
                        ),
                        Expanded(
                          child: _SummaryItem(
                            label: 'Disciplinas',
                            value: semester.unitsCount.toString(),
                            detail: 'No perfil curricular',
                          ),
                        ),
                        Expanded(
                          child: _SummaryItem(
                            label: 'Média geral',
                            value: formatScore(semester.overallAverage),
                            detail: semester.averageSimulated
                                ? 'Parcial simulada'
                                : grades.isEmpty
                                    ? 'Sem notas registradas'
                                    : grades.length.toString() + ' avaliações',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        const Text('Tarefas concluídas', style: TextStyle(fontWeight: FontWeight.w800)),
                        const Spacer(),
                        Text(
                          semester.tasksDone.toString() + ' de ' + semester.tasksTotal.toString(),
                          style: const TextStyle(color: navy, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: semester.tasksTotal == 0 ? 0 : semester.taskCompletion,
                        minHeight: 9,
                        backgroundColor: ufscarSkyPale,
                        valueColor: const AlwaysStoppedAnimation<Color>(ufscarDeep),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (semester.upcoming.isEmpty)
                      const Text('Nenhuma atividade pendente.', style: TextStyle(color: muted))
                    else ...[
                      const Text('Próximos prazos', style: TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      ...semester.upcoming.map((task) => Padding(
                            padding: const EdgeInsets.only(bottom: 7),
                            child: Row(
                              children: [
                                const Icon(Icons.circle, color: orange, size: 8),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Text(task.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontWeight: FontWeight.w700)),
                                ),
                                const SizedBox(width: 8),
                                Text(formatPlannerDate(task.dueAt),
                                    style: const TextStyle(color: muted, fontSize: 12, fontWeight: FontWeight.w700)),
                              ],
                            ),
                          )),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text('Por disciplina', style: TextStyle(color: navy, fontSize: 18, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              if (perCourse.isEmpty)
                EmptyAcademicState(
                  icon: Icons.trending_up_rounded,
                  title: 'Nenhuma disciplina no catálogo',
                  text: 'O catálogo carregado neste aplicativo é o do 2º perfil de Bacharelado em Química, Campus São Carlos. Para acompanhar o progresso de outro curso, altere o curso no seu perfil.',
                  actionLabel: 'Abrir meu perfil',
                  onAction: onOpenProfile,
                )
              else
                ...perCourse.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 11),
                      child: _CourseProgressCard(
                        progress: item,
                        attendance: attendanceByCode[item.unit.code],
                        onOpenGrades: onOpenGrades,
                      ),
                    )),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onOpenGrades,
                      icon: const Icon(Icons.assessment_rounded, size: 18),
                      label: const Text('Registrar avaliação'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onOpenSchedule,
                      icon: const Icon(Icons.calendar_month_rounded, size: 18),
                      label: const Text('Ver minha grade'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: navy, foregroundColor: Colors.white),
                  onPressed: () {
                    final text = semesterSummaryText(
                      semester: semester,
                      perCourse: perCourse,
                      attendance: attendanceSummaries,
                    );
                    Clipboard.setData(ClipboardData(text: text));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Resumo do semestre copiado.')),
                    );
                  },
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: const Text('Copiar resumo do semestre'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({required this.label, required this.value, required this.detail});
  final String label;
  final String value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: const TextStyle(color: navy, fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
        Text(detail, style: const TextStyle(color: muted, fontSize: 11)),
      ],
    );
  }
}

class _CourseProgressCard extends StatelessWidget {
  const _CourseProgressCard({required this.progress, required this.onOpenGrades, this.attendance});
  final CourseProgress progress;
  final VoidCallback onOpenGrades;
  final AttendanceSummary? attendance;

  @override
  Widget build(BuildContext context) {
    final unit = progress.unit;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(unit.name, style: const TextStyle(color: navy, fontSize: 16, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(color: ufscarOrangeSoft, borderRadius: BorderRadius.circular(9)),
                  child: Text(unit.code, style: const TextStyle(color: orange, fontWeight: FontWeight.w900, fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _SummaryItem(
                    label: 'Média',
                    value: formatScore(progress.average),
                    detail: progress.averageSimulated
                        ? 'Parcial simulada'
                        : progress.gradeCount == 0
                            ? 'Sem avaliações registradas'
                            : progress.gradeCount.toString() + (progress.gradeCount == 1 ? ' avaliação' : ' avaliações'),
                  ),
                ),
                Expanded(
                  child: _SummaryItem(
                    label: 'Tarefas',
                    value: progress.tasksDone.toString() + '/' + progress.tasksTotal.toString(),
                    detail: 'Concluídas',
                  ),
                ),
                Expanded(
                  child: _SummaryItem(
                    label: 'Aulas na semana',
                    value: progress.classCount.toString(),
                    detail: unit.credits.toString() + ' créditos • ' + unit.hours.toString() + ' h',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress.taskCompletion,
                minHeight: 8,
                backgroundColor: ufscarSkyPale,
                valueColor: const AlwaysStoppedAnimation<Color>(ufscarBlue),
              ),
            ),
            if (attendance != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.event_busy_rounded, size: 17, color: muted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Faltas: ${attendance!.missedHoursLabel} de ${attendance!.limitHoursLabel} '
                      '(${attendance!.missedPercent.toStringAsFixed(0)}%)',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ),
                  AttendanceStatusChip(status: attendance!.status),
                ],
              ),
            ],
            if (progress.average == null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Expanded(
                    child: Text('Registre uma avaliação para ver a média desta disciplina.',
                        style: TextStyle(color: muted, fontSize: 12)),
                  ),
                  TextButton(onPressed: onOpenGrades, child: const Text('Registrar')),
                ],
              ),
            ] else if (progress.averageSimulated) ...[
              const SizedBox(height: 12),
              const Align(alignment: Alignment.centerLeft, child: SimulatedBadge()),
            ],
          ],
        ),
      ),
    );
  }
}
