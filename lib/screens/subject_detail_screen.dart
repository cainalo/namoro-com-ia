import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../academic_data.dart';
import '../attendance.dart';
import '../format.dart';
import '../progress.dart';
import '../services/study_progress_store.dart';
import '../study_content.dart';
import '../subject_details.dart';
import '../theme.dart';
import '../widgets/attendance_widgets.dart';
import '../widgets/common.dart';
import '../widgets/ufscar_icons.dart';
import 'study_screen.dart';

// Detalhe de uma disciplina: local de aula com mapa, ementa oficial,
// materiais de estudo e notas simuladas parciais.
//
// As notas simuladas são inventadas a pedido do estudante (o semestre
// 2026/2 vai até 19/12/2026) e aparecem sempre com o selo de simulação.
// Elas podem ser editadas, apagadas e restauradas nesta tela.

class SubjectDetailScreen extends StatefulWidget {
  const SubjectDetailScreen({
    super.key,
    required this.unit,
    required this.location,
    required this.syllabus,
    required this.materials,
    required this.grades,
    required this.studyContent,
    required this.studyProgress,
    required this.attendance,
    required this.onAttendanceAdded,
    required this.onAttendanceRemoved,
    required this.onStudyProgressChanged,
    required this.onLocationChanged,
    required this.onMaterialToggled,
    required this.onMaterialAdded,
    required this.onMaterialRemoved,
    required this.onGradeScoreChanged,
    required this.onGradeAssessmentRemoved,
    required this.onGradesRemoved,
    required this.onGradesRestored,
  });

  final CourseUnit unit;
  final SubjectLocation location;
  final Syllabus syllabus;
  final List<StudyMaterial> materials;
  final SimulatedGrades? grades;
  final SubjectStudyContent? studyContent;
  final StudyProgress studyProgress;
  final List<AttendanceRecord> attendance;
  final void Function(AttendanceRecord record) onAttendanceAdded;
  final void Function(AttendanceRecord record) onAttendanceRemoved;
  final void Function(StudyProgress progress) onStudyProgressChanged;
  final void Function(SubjectLocation location) onLocationChanged;
  final void Function(StudyMaterial material) onMaterialToggled;
  final void Function(StudyMaterial material) onMaterialAdded;
  final void Function(String materialId) onMaterialRemoved;
  final void Function(int index, double score) onGradeScoreChanged;
  final void Function(int index) onGradeAssessmentRemoved;
  final VoidCallback onGradesRemoved;
  final VoidCallback onGradesRestored;

  @override
  State<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends State<SubjectDetailScreen> {
  late SubjectLocation location;
  late List<StudyMaterial> materials;
  late SimulatedGrades? grades;
  late StudyProgress studyProgress;
  late List<AttendanceRecord> attendance;

  @override
  void initState() {
    super.initState();
    location = widget.location;
    materials = List<StudyMaterial>.of(widget.materials);
    grades = widget.grades;
    studyProgress = widget.studyProgress;
    attendance = List<AttendanceRecord>.of(widget.attendance);
  }

  Future<void> _addAbsence() async {
    final result = await showDialog<AttendanceRecord>(
      context: context,
      builder: (dialogContext) => AbsenceDialog(courseCode: widget.unit.code),
    );
    if (result == null) return;
    setState(() => attendance.add(result));
    widget.onAttendanceAdded(result);
  }

  void _removeAbsence(AttendanceRecord record) {
    setState(() => attendance.removeWhere((item) => item.id == record.id));
    widget.onAttendanceRemoved(record);
  }

  Future<void> _openStudy() async {
    final content = widget.studyContent;
    if (content == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (routeContext) => StudyScreen(
          unit: widget.unit,
          content: content,
          progress: studyProgress,
          onProgressChanged: (next) {
            setState(() => studyProgress = next);
            widget.onStudyProgressChanged(next);
          },
        ),
      ),
    );
  }

  Future<void> _openMaps(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o mapa.')),
      );
    }
  }

  Future<void> _editLocation() async {
    final buildingController = TextEditingController(text: location.building);
    final roomController = TextEditingController(text: location.room);
    final addressController = TextEditingController(text: location.address);
    final mapsController = TextEditingController(text: location.mapsUrl);
    final result = await showDialog<SubjectLocation>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Editar local de aula'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: buildingController, decoration: const InputDecoration(labelText: 'Prédio / bloco')),
              const SizedBox(height: 10),
              TextField(controller: roomController, decoration: const InputDecoration(labelText: 'Sala / laboratório')),
              const SizedBox(height: 10),
              TextField(controller: addressController, decoration: const InputDecoration(labelText: 'Endereço')),
              const SizedBox(height: 10),
              TextField(controller: mapsController, decoration: const InputDecoration(labelText: 'Link do Google Maps')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              final mapsUrl = mapsController.text.trim();
              Navigator.pop(
                dialogContext,
                location.copyWith(
                  building: buildingController.text.trim(),
                  room: roomController.text.trim(),
                  address: addressController.text.trim(),
                  mapsUrl: mapsUrl.isEmpty ? location.mapsUrl : mapsUrl,
                  note: 'Local informado por você',
                ),
              );
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    if (result == null) return;
    setState(() => location = result);
    widget.onLocationChanged(result);
  }

  Future<void> _addMaterial() async {
    final titleController = TextEditingController();
    var kind = 'Lista';
    const kinds = ['Lista', 'Resumo', 'Roteiro', 'Flashcards', 'Tutorial', 'Atividade', 'Material'];
    final result = await showDialog<StudyMaterial>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Adicionar material'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Título do material')),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: kind,
                decoration: const InputDecoration(labelText: 'Tipo'),
                items: kinds.map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
                onChanged: (value) => setDialogState(() => kind = value ?? kind),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () {
                final title = titleController.text.trim();
                if (title.isEmpty) return;
                Navigator.pop(
                  dialogContext,
                  StudyMaterial(id: 'user-${DateTime.now().microsecondsSinceEpoch}', title: title, kind: kind),
                );
              },
              child: const Text('Adicionar'),
            ),
          ],
        ),
      ),
    );
    if (result == null) return;
    setState(() => materials.add(result));
    widget.onMaterialAdded(result);
  }

  void _toggleMaterial(StudyMaterial material) {
    final updated = material.copyWith(done: !material.done);
    setState(() {
      final index = materials.indexWhere((item) => item.id == material.id);
      if (index >= 0) materials[index] = updated;
    });
    widget.onMaterialToggled(updated);
  }

  void _removeMaterial(String materialId) {
    setState(() => materials.removeWhere((item) => item.id == materialId));
    widget.onMaterialRemoved(materialId);
  }

  Future<void> _editGradeScore(int index, AssessmentScore item) async {
    final controller = TextEditingController(text: item.score.toStringAsFixed(1).replaceAll('.', ','));
    final result = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Editar nota — ${item.title}'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Nota (0 a 10)', hintText: 'Ex.: 8,5'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              final value = double.tryParse(controller.text.trim().replaceAll(',', '.'));
              if (value == null || value < 0 || value > 10) return;
              Navigator.pop(dialogContext, value);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    if (result == null || grades == null) return;
    final updated = List<AssessmentScore>.of(grades!.assessments);
    updated[index] = item.copyWith(score: result);
    setState(() => grades = grades!.copyWith(assessments: updated));
    widget.onGradeScoreChanged(index, result);
  }

  void _removeGradeAssessment(int index) {
    if (grades == null) return;
    final updated = List<AssessmentScore>.of(grades!.assessments)..removeAt(index);
    setState(() => grades = grades!.copyWith(assessments: updated));
    widget.onGradeAssessmentRemoved(index);
  }

  void _removeGrades() {
    setState(() => grades = null);
    widget.onGradesRemoved();
  }

  void _restoreGrades() {
    final seed = seedSimulatedGrades().where((item) => item.courseCode == widget.unit.code).toList();
    if (seed.isEmpty) return;
    setState(() => grades = seed.first);
    widget.onGradesRestored();
  }

  @override
  Widget build(BuildContext context) {
    final unit = widget.unit;
    final attendanceSummary = computeAttendance(units: [unit], records: attendance).first;
    return Scaffold(
      appBar: AppBar(
        title: const UFSCarWordmark(),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 40),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: ufscarGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Text(unit.code, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)),
                          ),
                          const Spacer(),
                          Text(
                            '${unit.credits} créditos • ${unit.hours} h',
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontWeight: FontWeight.w700, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(unit.name, style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900, height: 1.2)),
                      const SizedBox(height: 8),
                      Text(unit.department, style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13)),
                      const SizedBox(height: 4),
                      Text('Horário no catálogo: ${unit.scheduleReference}', style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  title: 'Onde acontece a aula',
                  iconKind: UfscarIconKind.pin,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(location.building, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      const SizedBox(height: 4),
                      Text(location.room, style: const TextStyle(color: ink, height: 1.4)),
                      const SizedBox(height: 4),
                      Text(location.address, style: const TextStyle(color: muted, height: 1.4)),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: ufscarOrangeSoft, borderRadius: BorderRadius.circular(20)),
                        child: Text(location.note, style: const TextStyle(color: orange, fontSize: 11, fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(backgroundColor: navy, foregroundColor: Colors.white),
                              onPressed: () => _openMaps(location.mapsUrl),
                              icon: const UfscarIcon(kind: UfscarIconKind.pin, size: 18, color: Colors.white),
                              label: const Text('Ver no mapa'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _editLocation,
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              label: const Text('Editar local'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _SectionCard(
                  title: 'Ementa',
                  iconKind: UfscarIconKind.doc,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.syllabus.text, style: const TextStyle(height: 1.55)),
                      const SizedBox(height: 10),
                      Text(widget.syllabus.source, style: const TextStyle(color: muted, fontSize: 12, height: 1.4)),
                      const SizedBox(height: 10),
                      TextButton.icon(
                        onPressed: () => _openMaps(ppcBibliographyUrl),
                        icon: const Icon(Icons.open_in_new_rounded, size: 16),
                        label: const Text('Bibliografia básica (PPC do curso)'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _SectionCard(
                  title: 'Materiais de estudo',
                  iconKind: UfscarIconKind.book,
                  trailing: IconButton(
                    tooltip: 'Adicionar material',
                    onPressed: _addMaterial,
                    icon: const Icon(Icons.add_circle_outline_rounded, color: orange),
                  ),
                  child: materials.isEmpty
                      ? const Text('Nenhum material por aqui ainda. Adicione o primeiro.', style: TextStyle(color: muted))
                      : Column(
                          children: materials.map((material) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                Checkbox(
                                  value: material.done,
                                  onChanged: (_) => _toggleMaterial(material),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        material.title,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          decoration: material.done ? TextDecoration.lineThrough : null,
                                        ),
                                      ),
                                      Text(
                                        material.kind + (material.detail.isEmpty ? '' : ' • ${material.detail}'),
                                        style: const TextStyle(color: muted, fontSize: 12, height: 1.35),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Remover material',
                                  onPressed: () => _removeMaterial(material.id),
                                  icon: const Icon(Icons.delete_outline_rounded, color: muted, size: 20),
                                ),
                              ],
                            ),
                          )).toList(),
                        ),
                ),
                const SizedBox(height: 14),
                if (widget.studyContent != null)
                  _SectionCard(
                    title: 'Estudar de verdade',
                    iconKind: UfscarIconKind.flask,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.studyContent!.topics.length} textos de estudo • ${widget.studyContent!.exercises.length} exercícios com resolução • ${widget.studyContent!.videos.length} vídeo-aulas.',
                          style: const TextStyle(height: 1.5),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${studyProgress.readTopics.length} textos lidos • ${studyProgress.solvedExercises.length} exercícios resolvidos',
                          style: const TextStyle(color: muted, fontSize: 12, height: 1.4),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(backgroundColor: navy, foregroundColor: Colors.white),
                            onPressed: _openStudy,
                            icon: const UfscarIcon(kind: UfscarIconKind.book, size: 18, color: Colors.white),
                            label: const Text('Abrir material de estudo'),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (widget.studyContent != null) const SizedBox(height: 14),
                _SectionCard(
                  title: 'Notas parciais',
                  iconKind: UfscarIconKind.chart,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SimulatedBadge(),
                      const SizedBox(height: 10),
                      const Text(semesterEndNote, style: TextStyle(color: muted, fontSize: 12, height: 1.45)),
                      const SizedBox(height: 12),
                      if (grades == null || grades!.assessments.isEmpty) ...[
                        const Text('Nenhuma nota simulada nesta disciplina.', style: TextStyle(color: muted)),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _restoreGrades,
                          icon: const Icon(Icons.restore_rounded, size: 18),
                          label: const Text('Restaurar notas simuladas'),
                        ),
                      ] else ...[
                        ...grades!.assessments.asMap().entries.map((entry) {
                          final index = entry.key;
                          final item = entry.value;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                                      if (item.dateLabel.isNotEmpty)
                                        Text(item.dateLabel, style: const TextStyle(color: muted, fontSize: 12)),
                                    ],
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => _editGradeScore(index, item),
                                  child: Text(
                                    formatScore(item.score),
                                    style: const TextStyle(color: navy, fontSize: 17, fontWeight: FontWeight.w900),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Remover avaliação',
                                  onPressed: () => _removeGradeAssessment(index),
                                  icon: const Icon(Icons.delete_outline_rounded, color: muted, size: 20),
                                ),
                              ],
                            ),
                          );
                        }),
                        const Divider(height: 20),
                        Row(
                          children: [
                            const Text('Média parcial', style: TextStyle(fontWeight: FontWeight.w800)),
                            const Spacer(),
                            Text(
                              formatScore(grades!.partialAverage),
                              style: const TextStyle(color: navy, fontSize: 20, fontWeight: FontWeight.w900),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextButton.icon(
                          onPressed: _removeGrades,
                          icon: const Icon(Icons.delete_outline_rounded, size: 18),
                          label: const Text('Remover notas simuladas desta disciplina'),
                          style: TextButton.styleFrom(foregroundColor: ufscarRed),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _SectionCard(
                  title: 'Frequência',
                  iconKind: UfscarIconKind.clock,
                  trailing: IconButton(
                    tooltip: 'Registrar falta',
                    onPressed: _addAbsence,
                    icon: const Icon(Icons.add_circle_outline_rounded, color: orange),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${attendanceSummary.missedHoursLabel} de faltas • limite de ${attendanceSummary.limitHoursLabel} (${attendanceSummary.missedPercent.toStringAsFixed(0)}%)',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          AttendanceStatusChip(status: attendanceSummary.status),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: (attendanceSummary.missedPercent / 100).clamp(0, 1),
                          minHeight: 9,
                          backgroundColor: ufscarSkyPale,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            attendanceSummary.status == AttendanceStatus.ok
                                ? ufscarGreen
                                : attendanceSummary.status == AttendanceStatus.failed
                                    ? ufscarRed
                                    : ufscarOrange,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        attendanceSummary.status == AttendanceStatus.failed
                            ? 'Limite de 25% de faltas atingido: frequência abaixo do mínimo de 75% exigido pela UFSCar.'
                            : 'Você ainda pode faltar ${formatAttendanceHours(attendanceSummary.remainingMinutes)} '
                                '(${attendanceSummary.remainingClasses.toStringAsFixed(1).replaceAll('.', ',')} aulas de 2 h) antes do limite de 25%.',
                        style: const TextStyle(color: muted, fontSize: 12, height: 1.45),
                      ),
                      const SizedBox(height: 12),
                      if (attendance.isEmpty)
                        const Text('Nenhuma falta registrada nesta disciplina.', style: TextStyle(color: muted))
                      else
                        ...attendance.map((record) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  const Icon(Icons.event_busy_rounded, size: 17, color: muted),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Text(
                                      formatPlannerDate(record.date) + ' • ' + formatAttendanceHours(record.minutes),
                                      style: const TextStyle(fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Remover falta',
                                    onPressed: () => _removeAbsence(record),
                                    icon: const Icon(Icons.delete_outline_rounded, color: muted, size: 20),
                                  ),
                                ],
                              ),
                            )),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _addAbsence,
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Registrar falta'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.iconKind, required this.child, this.trailing});

  final String title;
  final UfscarIconKind iconKind;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(color: ufscarSkyPale, borderRadius: BorderRadius.circular(11)),
                  child: Center(child: UfscarIcon(kind: iconKind, size: 20, color: navy)),
                ),
                const SizedBox(width: 11),
                Expanded(child: Text(title, style: const TextStyle(color: navy, fontSize: 16, fontWeight: FontWeight.w800))),
                trailing ?? const SizedBox.shrink(),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}
