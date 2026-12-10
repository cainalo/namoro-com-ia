import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../academic_data.dart';
import '../attendance.dart';
import '../curriculum.dart';
import '../default_schedule.dart';
import '../format.dart';
import '../next_class.dart';
import '../planner_data.dart';
import '../planner_entries.dart';
import '../progress.dart';
import '../services/attendance_store.dart';
import '../services/backup.dart';
import '../services/reminders.dart';
import '../services/study_progress_store.dart';
import '../services/subject_details_store.dart';
import '../study_content.dart';
import '../subject_details.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/curriculum_widgets.dart';
import '../widgets/floating_nav.dart';
import '../widgets/grade_simulator.dart';
import '../widgets/reminder_widgets.dart';
import '../widgets/schedule_widgets.dart';
import '../widgets/task_widgets.dart';
import '../widgets/timetable.dart';
import '../widgets/ufscar_icons.dart';
import 'calendar_screen.dart';
import 'progress_screen.dart';
import 'subject_detail_screen.dart';

// Tela principal do aplicativo: navegação, estado e persistência local.
//
// As chaves do shared_preferences são as mesmas desde a primeira versão;
// não as altere sem uma migração, para não perder os dados dos usuários.

class StudentHome extends StatefulWidget {
  const StudentHome({super.key});

  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {

  final nameController = TextEditingController();
  final raController = TextEditingController();
  int selectedIndex = 0;
  bool loading = true;
  bool profileSaved = false;
  String studentName = '';
  String studentRa = '';
  List<PlannerTask> plannerTasks = [];
  List<PersonalScheduleEntry> scheduleEntries = [];
  List<PersonalGradeEntry> gradeEntries = [];
  List<ReminderRule> reminderRules = [];
  Map<String, SubjectLocation> locations = {};
  List<SimulatedGrades> simulatedGrades = [];
  Map<String, List<StudyMaterial>> studyMaterials = {};
  Map<String, StudyProgress> studyProgress = {};
  List<AttendanceRecord> attendance = [];
  AcademicConfig academicConfig = defaultAcademicConfig;
  bool remindersEnabled = true;
  String plannerFilter = 'Pendentes';
  DateTime calendarMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime calendarSelectedDay = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  @override
  void dispose() {
    nameController.dispose();
    raController.dispose();
    super.dispose();
  }

  List<CourseUnit> get activeUnits => unitsForConfig(academicConfig);

  Future<void> loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      final config = decodeAcademicConfig(prefs.getString('academic_config_v1'));
      setState(() {
        academicConfig = config;
        studentName = prefs.getString('student_name') ?? '';
        studentRa = prefs.getString('student_ra') ?? '';
        final rawTasks = prefs.getString('planner_tasks_v1');
        plannerTasks = rawTasks == null ? [] : decodePlannerTasks(rawTasks);
        final rawSchedule = prefs.getString('personal_schedule_v1');
        final rawGrades = prefs.getString('personal_grades_v1');
        scheduleEntries = rawSchedule == null
            ? (isCatalogLoaded(config) ? defaultScheduleEntries() : [])
            : decodeScheduleEntries(rawSchedule);
        gradeEntries = rawGrades == null ? [] : decodeGradeEntries(rawGrades);
        reminderRules = decodeReminderRules(prefs.getString('task_reminders_v1') ?? '[]');
        remindersEnabled = prefs.getBool('reminders_enabled_v1') ?? true;
        locations = SubjectDetailsStore.decodeLocations(prefs.getString(SubjectDetailsStore.locationsKey));
        simulatedGrades = SubjectDetailsStore.decodeGrades(prefs.getString(SubjectDetailsStore.gradesKey));
        studyMaterials = SubjectDetailsStore.decodeMaterials(prefs.getString(SubjectDetailsStore.materialsKey));
        studyProgress = StudyProgressStore.decode(prefs.getString(StudyProgressStore.progressKey));
        attendance = AttendanceStore.decode(prefs.getString(AttendanceStore.attendanceKey));
        nameController.text = studentName;
        raController.text = studentRa;
        profileSaved = prefs.getBool('student_profile_saved') ?? false;
        loading = false;
      });
      await ReminderService.instance.initialize();
      await ReminderService.instance.rescheduleAll(plannerTasks, reminderRules, globalEnabled: remindersEnabled);
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> saveProfile() async {
    final ra = raController.text.trim();
    final name = nameController.text.trim();
    if (!RegExp(r'^\d{4,12}$').hasMatch(ra)) {
      showMessage('Informe o número UFSCar usando somente números.');
      return;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('student_ra', ra);
      await prefs.setString('student_name', name);
      await prefs.setBool('student_profile_saved', true);
      if (!mounted) return;
      setState(() {
        studentRa = ra;
        studentName = name;
        profileSaved = true;
      });
      showMessage('Perfil atualizado com sucesso.');
    } catch (_) {
      showMessage('Não foi possível salvar o perfil.');
    }
  }

  Future<void> clearProfile() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Apagar perfil?'),
        content: const Text('O nome e o RA serão removidos do seu perfil no aplicativo.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Apagar')),
        ],
      ),
    );
    if (confirm != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('student_ra');
    await prefs.remove('student_name');
    await prefs.remove('student_profile_saved');
    if (!mounted) return;
    setState(() {
      studentRa = '';
      studentName = '';
      profileSaved = false;
      raController.clear();
      nameController.clear();
    });
    showMessage('Perfil apagado.');
  }

  void showMessage(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(value)));
  }

  Future<void> persistPlannerTasks({String? successMessage}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('planner_tasks_v1', jsonEncode(plannerTasks.map((task) => task.toJson()).toList()));
      if (successMessage != null) showMessage(successMessage);
    } catch (_) {
      showMessage('Não foi possível salvar suas atividades.');
    }
  }

  Future<void> persistScheduleEntries({String? successMessage}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'personal_schedule_v1',
        jsonEncode(scheduleEntries.map((entry) => entry.toJson()).toList()),
      );
      if (successMessage != null) showMessage(successMessage);
    } catch (_) {
      showMessage('Não foi possível salvar sua grade.');
    }
  }

  Future<void> persistGradeEntries({String? successMessage}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'personal_grades_v1',
        jsonEncode(gradeEntries.map((entry) => entry.toJson()).toList()),
      );
      if (successMessage != null) showMessage(successMessage);
    } catch (_) {
      showMessage('Não foi possível salvar suas avaliações.');
    }
  }

  Future<void> persistAcademicConfig() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('academic_config_v1', jsonEncode(academicConfig.toJson()));
    } catch (_) {
      showMessage('Não foi possível salvar a configuração do curso.');
    }
  }

  Future<void> persistReminderRules() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'task_reminders_v1',
        jsonEncode(reminderRules.map((rule) => rule.toJson()).toList()),
      );
    } catch (_) {
      showMessage('Não foi possível salvar os lembretes.');
    }
  }

  Future<void> persistLocations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(SubjectDetailsStore.locationsKey, SubjectDetailsStore.encodeLocations(locations));
    } catch (_) {
      showMessage('Não foi possível salvar o local da aula.');
    }
  }

  Future<void> persistSimulatedGrades() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(SubjectDetailsStore.gradesKey, SubjectDetailsStore.encodeGrades(simulatedGrades));
    } catch (_) {
      showMessage('Não foi possível salvar as notas simuladas.');
    }
  }

  Future<void> persistStudyMaterials() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(SubjectDetailsStore.materialsKey, SubjectDetailsStore.encodeMaterials(studyMaterials));
    } catch (_) {
      showMessage('Não foi possível salvar os materiais de estudo.');
    }
  }

  Future<void> persistStudyProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(StudyProgressStore.progressKey, StudyProgressStore.encode(studyProgress));
    } catch (_) {
      showMessage('Não foi possível salvar seu progresso de estudo.');
    }
  }

  Future<void> persistAttendance() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AttendanceStore.attendanceKey, AttendanceStore.encode(attendance));
    } catch (_) {
      showMessage('Não foi possível salvar suas faltas.');
    }
  }

  Future<void> addAttendance(AttendanceRecord record) async {
    setState(() => attendance.add(record));
    await persistAttendance();
    showMessage('Falta registrada.');
  }

  Future<void> removeAttendance(AttendanceRecord record) async {
    setState(() => attendance.removeWhere((item) => item.id == record.id));
    await persistAttendance();
    showMessage('Falta removida.');
  }

  Future<void> openSubjectDetail(CourseUnit unit) async {
    final syllabi = seedSyllabi();
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (routeContext) => SubjectDetailScreen(
          unit: unit,
          location: locations[unit.code] ?? seedLocations()[unit.code]!,
          syllabus: syllabi[unit.code] ?? const Syllabus(text: '', source: syllabusSource),
          materials: studyMaterials[unit.code] ?? seedMaterials()[unit.code] ?? const [],
          grades: simulatedGrades.where((item) => item.courseCode == unit.code).toList().firstOrNull,
          studyContent: seedStudyContent()[unit.code],
          studyProgress: studyProgress[unit.code] ?? const StudyProgress(),
          attendance: attendance.where((item) => item.courseCode == unit.code).toList(),
          onAttendanceAdded: addAttendance,
          onAttendanceRemoved: removeAttendance,
          onStudyProgressChanged: (next) {
            setState(() => studyProgress[unit.code] = next);
            persistStudyProgress();
          },
          onLocationChanged: (next) {
            setState(() => locations[unit.code] = next);
            persistLocations();
          },
          onMaterialToggled: (material) {
            setState(() {
              final items = List<StudyMaterial>.of(studyMaterials[unit.code] ?? []);
              final index = items.indexWhere((item) => item.id == material.id);
              if (index >= 0) items[index] = material;
              studyMaterials[unit.code] = items;
            });
            persistStudyMaterials();
          },
          onMaterialAdded: (material) {
            setState(() {
              final items = List<StudyMaterial>.of(studyMaterials[unit.code] ?? []);
              items.add(material);
              studyMaterials[unit.code] = items;
            });
            persistStudyMaterials();
          },
          onMaterialRemoved: (materialId) {
            setState(() {
              final items = List<StudyMaterial>.of(studyMaterials[unit.code] ?? []);
              items.removeWhere((item) => item.id == materialId);
              studyMaterials[unit.code] = items;
            });
            persistStudyMaterials();
          },
          onGradeScoreChanged: (index, score) {
            setState(() {
              final position = simulatedGrades.indexWhere((item) => item.courseCode == unit.code);
              if (position < 0) return;
              final updated = List<AssessmentScore>.of(simulatedGrades[position].assessments);
              updated[index] = updated[index].copyWith(score: score);
              simulatedGrades[position] = simulatedGrades[position].copyWith(assessments: updated);
            });
            persistSimulatedGrades();
          },
          onGradeAssessmentRemoved: (index) {
            setState(() {
              final position = simulatedGrades.indexWhere((item) => item.courseCode == unit.code);
              if (position < 0) return;
              final updated = List<AssessmentScore>.of(simulatedGrades[position].assessments)..removeAt(index);
              simulatedGrades[position] = simulatedGrades[position].copyWith(assessments: updated);
            });
            persistSimulatedGrades();
          },
          onGradesRemoved: () {
            setState(() => simulatedGrades.removeWhere((item) => item.courseCode == unit.code));
            persistSimulatedGrades();
          },
          onGradesRestored: () {
            setState(() {
              simulatedGrades.removeWhere((item) => item.courseCode == unit.code);
              simulatedGrades.addAll(seedSimulatedGrades().where((item) => item.courseCode == unit.code));
            });
            persistSimulatedGrades();
          },
        ),
      ),
    );
  }

  Future<void> persistRemindersEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('reminders_enabled_v1', remindersEnabled);
    } catch (_) {
      showMessage('Não foi possível salvar a configuração de lembretes.');
    }
  }

  Future<void> syncTaskReminders(PlannerTask task) async {
    await ReminderService.instance.scheduleTask(task, reminderRules, globalEnabled: remindersEnabled);
  }

  Future<void> setRemindersEnabled(bool value) async {
    setState(() => remindersEnabled = value);
    await persistRemindersEnabled();
    if (value) {
      final granted = await ReminderService.instance.requestPermission();
      if (!granted && ReminderService.instance.supported) {
        showMessage('Permissão de notificações negada: os lembretes não serão exibidos.');
      }
      await ReminderService.instance.rescheduleAll(plannerTasks, reminderRules, globalEnabled: true);
    } else {
      await ReminderService.instance.cancelAll();
      showMessage('Lembretes desligados.');
    }
  }

  Future<void> openReminderSettings(PlannerTask task) async {
    final result = await showDialog<List<ReminderRule>>(
      context: context,
      builder: (dialogContext) => ReminderSettingsDialog(
        task: task,
        rules: reminderRules.where((rule) => rule.taskId == task.id).toList(),
        globalEnabled: remindersEnabled,
        supported: ReminderService.instance.supported,
      ),
    );
    if (result == null) return;
    setState(() {
      reminderRules.removeWhere((rule) => rule.taskId == task.id);
      reminderRules.addAll(result);
    });
    await persistReminderRules();
    await syncTaskReminders(task);
    showMessage(result.isEmpty ? 'Lembretes removidos.' : 'Lembretes salvos.');
  }

  Future<void> applyAcademicConfig(AcademicConfig next) async {
    if (next == academicConfig) return;
    final switchingToEmptyCatalog = !isCatalogLoaded(next);
    if (switchingToEmptyCatalog && scheduleEntries.isNotEmpty) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Trocar de curso?'),
          content: const Text(
            'Somente o 2º perfil de Bacharelado em Química, Campus São Carlos, tem o catálogo carregado neste aplicativo. '
            'Ao trocar de curso, a grade semanal atual será apagada e começará vazia, para você montar a sua. '
            'Suas atividades e notas serão mantidas.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Trocar de curso')),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    setState(() {
      academicConfig = next;
      if (isCatalogLoaded(next)) {
        if (scheduleEntries.isEmpty) scheduleEntries = defaultScheduleEntries();
      } else {
        scheduleEntries = [];
      }
    });
    await persistAcademicConfig();
    await persistScheduleEntries();
    showMessage('Configuração do curso atualizada.');
  }

  Future<void> openAcademicConfig() async {
    final result = await showDialog<AcademicConfig>(
      context: context,
      builder: (dialogContext) => AcademicConfigDialog(current: academicConfig),
    );
    if (result == null) return;
    await applyAcademicConfig(result);
  }

  Future<void> exportBackup() async {
    final json = PlannerBackup.exportToJson(
      studentName: studentName,
      studentRa: studentRa,
      tasks: plannerTasks,
      schedule: scheduleEntries,
      grades: gradeEntries,
      academicConfig: academicConfig,
      reminderRules: reminderRules,
      remindersEnabled: remindersEnabled,
      locations: locations,
      simulatedGrades: simulatedGrades,
      materials: studyMaterials,
      studyProgress: studyProgress,
      attendance: attendance,
    );
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Exportar backup'),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: SelectableText(json, style: const TextStyle(fontSize: 12)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Fechar')),
          FilledButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: json));
              Navigator.pop(dialogContext);
              showMessage('Backup copiado. Guarde-o em um lugar seguro.');
            },
            child: const Text('Copiar backup'),
          ),
        ],
      ),
    );
  }

  Future<void> importBackup() async {
    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Importar backup'),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Cole abaixo o backup exportado por este aplicativo. Os dados atuais serão substituídos.'),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                minLines: 6,
                maxLines: 10,
                decoration: const InputDecoration(labelText: 'Backup em JSON', alignLabelWithHint: true),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Importar')),
        ],
      ),
    );
    if (confirmed != true) return;
    late final PlannerBackupData restored;
    try {
      restored = PlannerBackup.importFromJson(controller.text);
    } on FormatException catch (error) {
      showMessage(error.message);
      return;
    } catch (_) {
      showMessage('Não foi possível importar o backup.');
      return;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      if (restored.studentName.isNotEmpty) await prefs.setString('student_name', restored.studentName);
      if (restored.studentRa.isNotEmpty) await prefs.setString('student_ra', restored.studentRa);
      await prefs.setBool('student_profile_saved', restored.studentName.isNotEmpty || restored.studentRa.isNotEmpty);
      if (!mounted) return;
      setState(() {
        studentName = restored.studentName;
        studentRa = restored.studentRa;
        nameController.text = restored.studentName;
        raController.text = restored.studentRa;
        profileSaved = restored.studentName.isNotEmpty || restored.studentRa.isNotEmpty;
        plannerTasks = restored.tasks;
        scheduleEntries = restored.schedule;
        gradeEntries = restored.grades;
        academicConfig = restored.academicConfig;
        reminderRules = restored.reminderRules;
        remindersEnabled = restored.remindersEnabled;
        locations = restored.locations;
        simulatedGrades = restored.simulatedGrades;
        studyMaterials = restored.materials;
        studyProgress = restored.studyProgress;
        attendance = restored.attendance;
      });
      await persistAcademicConfig();
      await persistReminderRules();
      await persistRemindersEnabled();
      await persistPlannerTasks();
      await persistScheduleEntries();
      await persistGradeEntries();
      await persistLocations();
      await persistSimulatedGrades();
      await persistStudyMaterials();
      await persistStudyProgress();
      await persistAttendance();
      await ReminderService.instance.rescheduleAll(plannerTasks, reminderRules, globalEnabled: remindersEnabled);
      showMessage('Backup importado com sucesso.');
    } catch (_) {
      showMessage('Não foi possível importar o backup.');
    }
  }

  Future<void> openScheduleForm({PersonalScheduleEntry? entry}) async {
    final result = await showDialog<PersonalScheduleEntry>(
      context: context,
      builder: (dialogContext) => ScheduleEntryDialog(entry: entry, units: activeUnits),
    );
    if (result == null) return;
    setState(() {
      final index = scheduleEntries.indexWhere((item) => item.id == result.id);
      if (index >= 0) {
        scheduleEntries[index] = result;
      } else {
        scheduleEntries.add(result);
      }
    });
    await persistScheduleEntries(successMessage: entry == null ? 'Aula adicionada à grade.' : 'Aula atualizada.');
  }

  Future<void> removeScheduleEntry(PersonalScheduleEntry entry) async {
    setState(() => scheduleEntries.removeWhere((item) => item.id == entry.id));
    await persistScheduleEntries(successMessage: 'Aula removida da grade.');
  }

  Future<void> openGradeSimulator({
    required String courseName,
    required List<double> scores,
    required double? average,
    bool isSimulated = false,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => GradeSimulatorDialog(
        courseName: courseName,
        currentScores: scores,
        currentAverage: average,
        isSimulated: isSimulated,
      ),
    );
  }

  Future<void> openGradeForm() async {
    final result = await showDialog<PersonalGradeEntry>(
      context: context,
      builder: (dialogContext) => GradeEntryDialog(units: activeUnits),
    );
    if (result == null) return;
    setState(() => gradeEntries.add(result));
    await persistGradeEntries(successMessage: 'Avaliação registrada.');
  }

  Future<void> removeGradeEntry(PersonalGradeEntry entry) async {
    setState(() => gradeEntries.removeWhere((item) => item.id == entry.id));
    await persistGradeEntries(successMessage: 'Avaliação removida.');
  }

  Future<void> openPlannerTaskForm({PlannerTask? task}) async {
    final result = await showDialog<PlannerTask>(
      context: context,
      builder: (dialogContext) => PlannerTaskDialog(task: task, units: activeUnits),
    );
    if (result == null) return;
    final editing = plannerTasks.any((item) => item.id == result.id);
    setState(() {
      if (editing) {
        final index = plannerTasks.indexWhere((item) => item.id == result.id);
        plannerTasks[index] = result;
      } else {
        plannerTasks.add(result);
      }
    });
    await persistPlannerTasks(successMessage: editing ? 'Atividade atualizada.' : 'Atividade adicionada ao planejador.');
    await syncTaskReminders(result);
  }

  Future<void> togglePlannerTask(PlannerTask task, bool isDone) async {
    final index = plannerTasks.indexWhere((item) => item.id == task.id);
    if (index < 0) return;
    setState(() => plannerTasks[index] = plannerTasks[index].copyWith(isDone: isDone));
    await persistPlannerTasks();
    if (isDone) {
      await ReminderService.instance.cancelTask(task.id);
    } else {
      await syncTaskReminders(plannerTasks[index]);
    }
  }

  Future<void> removePlannerTask(PlannerTask task) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir atividade?'),
        content: Text('A atividade "' + task.title + '" será removida do seu planejador.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Excluir')),
        ],
      ),
    );
    if (confirm != true) return;
    setState(() {
      plannerTasks.removeWhere((item) => item.id == task.id);
      reminderRules.removeWhere((rule) => rule.taskId == task.id);
    });
    await persistPlannerTasks(successMessage: 'Atividade excluída.');
    await persistReminderRules();
    await ReminderService.instance.cancelTask(task.id);
  }

  Future<void> openMoreMenu() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => Container(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        decoration: const BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(color: line, borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Expanded(
                  child: Text('Mais áreas', style: TextStyle(color: navy, fontSize: 19, fontWeight: FontWeight.w900)),
                ),
                IconButton(
                  tooltip: 'Fechar menu',
                  onPressed: () => Navigator.pop(sheetContext),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.7,
              children: [
                MoreDestinationTile(
                  icon: Icons.trending_up_rounded,
                  label: 'Progresso',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    setState(() => selectedIndex = 7);
                  },
                ),
                MoreDestinationTile(
                  icon: Icons.calendar_month_rounded,
                  label: 'Horários',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    setState(() => selectedIndex = 3);
                  },
                ),
                MoreDestinationTile(
                  icon: Icons.assessment_rounded,
                  label: 'Notas',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    setState(() => selectedIndex = 4);
                  },
                ),
                MoreDestinationTile(
                  icon: Icons.folder_copy_rounded,
                  label: 'Documentos',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    setState(() => selectedIndex = 5);
                  },
                ),
                MoreDestinationTile(
                  icon: Icons.person_rounded,
                  label: 'Meu perfil',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    setState(() => selectedIndex = 6);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            centerTitle: true,
            leading: const SizedBox(width: 56),
            title: const UFSCarWordmark(),
            actions: [
              SizedBox(
                width: 56,
                child: IconButton(
                  tooltip: 'Meu perfil',
                  onPressed: () => setState(() => selectedIndex = 6),
                  icon: const Icon(Icons.account_circle_outlined, color: navy, size: 25),
                ),
              ),
            ],
          ),
          body: Row(
            children: [
              if (wide)
                Container(
                  width: 218,
                  decoration: const BoxDecoration(
                    color: surface,
                    border: Border(right: BorderSide(color: line)),
                  ),
                  child: NavigationRail(
                    selectedIndex: selectedIndex,
                    onDestinationSelected: (index) => setState(() => selectedIndex = index),
                    extended: true,
                    labelType: NavigationRailLabelType.none,
                    backgroundColor: surface,
                    indicatorColor: ufscarSkyPale,
                    destinations: const [
                      NavigationRailDestination(icon: UfscarIcon(kind: UfscarIconKind.home, size: 22, color: navy), label: Text('Início')),
                      NavigationRailDestination(icon: UfscarIcon(kind: UfscarIconKind.calendar, size: 22, color: navy), label: Text('Agenda')),
                      NavigationRailDestination(icon: UfscarIcon(kind: UfscarIconKind.book, size: 22, color: navy), label: Text('Disciplinas')),
                      NavigationRailDestination(icon: UfscarIcon(kind: UfscarIconKind.calendar, size: 22, color: navy), label: Text('Horários')),
                      NavigationRailDestination(icon: UfscarIcon(kind: UfscarIconKind.chart, size: 22, color: navy), label: Text('Notas')),
                      NavigationRailDestination(icon: UfscarIcon(kind: UfscarIconKind.doc, size: 22, color: navy), label: Text('Documentos')),
                      NavigationRailDestination(icon: UfscarIcon(kind: UfscarIconKind.person, size: 22, color: navy), label: Text('Perfil')),
                      NavigationRailDestination(icon: UfscarIcon(kind: UfscarIconKind.chart, size: 22, color: navy), label: Text('Progresso')),
                    ],
                  ),
                ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  transitionBuilder: (child, animation) {
                    final slide = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(
                      CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
                    );
                    return FadeTransition(opacity: animation, child: SlideTransition(position: slide, child: child));
                  },
                  child: KeyedSubtree(key: ValueKey<int>(selectedIndex), child: buildPage()),
                ),
              ),
            ],
          ),
          bottomNavigationBar: wide
              ? null
              : FloatingNavBar(
                  selectedIndex: selectedIndex <= 2 ? selectedIndex : 3,
                  onSelected: (index) {
                    if (index == 3) {
                      openMoreMenu();
                    } else {
                      setState(() => selectedIndex = index);
                    }
                  },
                ),
        );
      },
    );
  }


  Widget buildPage() {
    switch (selectedIndex) {
      case 1: return buildPlanner();
      case 2: return buildDisciplines();
      case 3: return buildSchedule();
      case 4: return buildGrades();
      case 5: return buildDocuments();
      case 6: return buildProfile();
      case 7: return buildProgress();
      default: return buildOverview();
    }
  }

  Widget buildProgress() {
    return ProgressScreen(
      units: activeUnits,
      grades: gradeEntries,
      tasks: plannerTasks,
      schedule: scheduleEntries,
      simulatedGrades: simulatedGrades,
      attendance: attendance,
      onOpenGrades: () => setState(() => selectedIndex = 4),
      onOpenSchedule: () => setState(() => selectedIndex = 3),
      onOpenTasks: () => setState(() => selectedIndex = 1),
      onOpenProfile: () => setState(() => selectedIndex = 6),
    );
  }

  Widget pageFrame(String title, String subtitle, Widget child) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 7),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: muted, height: 1.45),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              child,
            ],
          ),
        ),
      ),
    );
  }

  Widget responsiveGrid(
    List<Widget> children, {
    double minTileWidth = 145,
    double aspectRatio = 1.18,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / minTileWidth).floor().clamp(1, 4).toInt();
        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: aspectRatio,
          children: children,
        );
      },
    );
  }

  Widget buildNextClassCard() {
    final next = findNextClass(scheduleEntries, DateTime.now());
    if (next == null) return const SizedBox.shrink();
    final name = plannerCourseName(next.entry.courseCode);
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => selectedIndex = 3),
        child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: ufscarSkyPale, borderRadius: BorderRadius.circular(13)),
                child: const Center(child: UfscarIcon(kind: UfscarIconKind.clock, size: 23, color: navy)),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('PRÓXIMA AULA', style: TextStyle(color: muted, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: navy, fontSize: 15, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(
                      next.entry.day + ' • ' + formatMinutes(next.entry.startMinute) + '–' + formatMinutes(next.entry.endMinute) +
                          (next.entry.room.isEmpty ? '' : ' • ' + next.entry.room),
                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                formatCountdown(next, DateTime.now()),
                textAlign: TextAlign.right,
                style: const TextStyle(color: orange, fontSize: 13, fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }

  Widget buildOverview() {
    final pending = plannerTasks.where((task) => !task.isDone).length;
    final completed = plannerTasks.where((task) => task.isDone).length;
    return pageFrame(
      'Visão geral',
      'Sua rotina acadêmica em um só lugar.',
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: ufscarGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: ufscarDeep.withValues(alpha: 0.25),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -34,
                  top: -34,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.07),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  left: -22,
                  bottom: -46,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: ufscarOrange.withValues(alpha: 0.22),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    academicConfig.campus.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 17),
                Text(
                  studentName.isEmpty ? 'Bem-vindo(a)' : 'Olá, ' + studentName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  academicConfig.displayName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 27, height: 1.15, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                Text(
                  academicConfig.profile +
                      (isCatalogLoaded(academicConfig) ? '  •  Integral  •  Presencial' : ''),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withValues(alpha: .78), fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 20),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 9,
                  runSpacing: 9,
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                      ),
                      onPressed: () => setState(() => selectedIndex = 6),
                      icon: const Icon(Icons.person_outline_rounded, size: 18),
                      label: const Text('Meu perfil'),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: Colors.white.withValues(alpha: .55)),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                      ),
                      onPressed: () => openPlannerTaskForm(),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Nova tarefa'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
          const SizedBox(height: 15),
          buildNextClassCard(),
          responsiveGrid([
            MetricCard(icon: Icons.menu_book_rounded, value: activeUnits.length.toString(), label: 'Disciplinas', detail: 'Perfil curricular'),
            MetricCard(icon: Icons.school_rounded, value: activeUnits.fold<int>(0, (sum, unit) => sum + unit.credits).toString(), label: 'Créditos', detail: 'Carga curricular'),
            MetricCard(icon: Icons.pending_actions_rounded, value: pending.toString(), label: 'Pendentes', detail: 'Na sua agenda'),
            MetricCard(icon: Icons.task_alt_rounded, value: completed.toString(), label: 'Concluídas', detail: 'Tarefas finalizadas'),
          ], minTileWidth: 135, aspectRatio: 1.14),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final curriculum = OverviewPanel(
                title: 'Percurso curricular',
                icon: Icons.route_rounded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activeUnits.isEmpty
                          ? 'O catálogo deste curso ainda não está carregado no aplicativo. Monte sua grade nos Horários.'
                          : activeUnits.length.toString() + ' componentes curriculares • ' +
                              activeUnits.fold<int>(0, (sum, unit) => sum + unit.credits).toString() + ' créditos',
                      style: const TextStyle(color: ink, height: 1.45),
                    ),
                    const SizedBox(height: 9),
                    TextButton.icon(
                      onPressed: () => setState(() => selectedIndex = 2),
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text('Ver disciplinas'),
                    ),
                  ],
                ),
              );
              final calendar = OverviewPanel(
                title: 'Sua semana',
                icon: Icons.calendar_today_rounded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      scheduleEntries.isEmpty
                          ? 'Monte sua grade e acompanhe suas aulas por dia.'
                          : scheduleEntries.length.toString() + ' aulas organizadas na sua semana.',
                      style: const TextStyle(color: ink, height: 1.45),
                    ),
                    const SizedBox(height: 9),
                    TextButton.icon(
                      onPressed: () => setState(() => selectedIndex = 3),
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text('Abrir horários'),
                    ),
                  ],
                ),
              );
              if (constraints.maxWidth >= 650) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: curriculum),
                    const SizedBox(width: 13),
                    Expanded(child: calendar),
                  ],
                );
              }
              return Column(
                children: [
                  curriculum,
                  const SizedBox(height: 12),
                  calendar,
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          OverviewPanel(
            title: 'Próximos prazos',
            icon: Icons.event_note_rounded,
            child: plannerTasks.where((task) => !task.isDone).isEmpty
                ? const Text('Nenhuma atividade pendente. Sua agenda está livre.', style: TextStyle(color: muted))
                : Column(
                    children: (List<PlannerTask>.of(plannerTasks.where((task) => !task.isDone))
                          ..sort((a, b) => a.dueAt.compareTo(b.dueAt)))
                        .take(3)
                        .map((task) => Padding(
                              padding: const EdgeInsets.only(bottom: 9),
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
                                      style: const TextStyle(color: muted, fontSize: 11, fontWeight: FontWeight.w700)),
                                ],
                              ),
                            ))
                        .toList(),
                    ),
          ),
        ],
      ),
    );
  }



  Widget buildPlanner() {
    final ordered = List<PlannerTask>.of(plannerTasks)..sort((a, b) => a.dueAt.compareTo(b.dueAt));
    final pending = plannerTasks.where((task) => !task.isDone).length;
    final completed = plannerTasks.where((task) => task.isDone).length;
    final overdue = plannerTasks.where((task) => !task.isDone && task.dueAt.isBefore(DateTime.now())).length;
    final visible = ordered.where((task) {
      if (plannerFilter == 'Concluídas') return task.isDone;
      if (plannerFilter == 'Todas') return true;
      return !task.isDone;
    }).toList();
    final dayTasks = plannerTasksOnDay(plannerTasks, calendarSelectedDay);

    return pageFrame(
      'Agenda acadêmica',
      'Organize provas, trabalhos, leituras e compromissos.',
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: Text('Suas atividades', style: TextStyle(color: navy, fontSize: 18, fontWeight: FontWeight.w900))),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: navy, foregroundColor: Colors.white),
                onPressed: () => openPlannerTaskForm(),
                icon: const Icon(Icons.add_rounded, size: 19),
                label: const Text('Adicionar'),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Row(
                children: [
                  const Icon(Icons.notifications_rounded, color: orange, size: 20),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Lembretes', style: TextStyle(fontWeight: FontWeight.w800)),
                        Text('Avisos de provas, trabalhos e prazos no seu celular.',
                            style: TextStyle(color: muted, fontSize: 12)),
                      ],
                    ),
                  ),
                  Switch(value: remindersEnabled, onChanged: setRemindersEnabled),
                ],
              ),
            ),
          ),
          if (!ReminderService.instance.supported)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Nesta versão web os lembretes não são suportados pelo navegador. Eles funcionam no aplicativo Android.',
                style: TextStyle(color: muted, fontSize: 12, height: 1.4),
              ),
            ),
          const SizedBox(height: 16),
          responsiveGrid([
            MetricCard(icon: Icons.pending_actions_rounded, value: pending.toString(), label: 'Pendentes', detail: 'Em aberto'),
            MetricCard(icon: Icons.warning_amber_rounded, value: overdue.toString(), label: 'Atrasadas', detail: 'Prazo vencido'),
            MetricCard(icon: Icons.task_alt_rounded, value: completed.toString(), label: 'Concluídas', detail: 'Finalizadas'),
          ], minTileWidth: 135, aspectRatio: 1.22),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['Pendentes', 'Concluídas', 'Todas'].map((filter) => ChoiceChip(
              label: Text(filter),
              selected: plannerFilter == filter,
              onSelected: (_) => setState(() => plannerFilter = filter),
            )).toList(),
          ),
          const SizedBox(height: 16),
          MonthlyCalendar(
            month: calendarMonth,
            tasks: plannerTasks,
            selectedDay: calendarSelectedDay,
            onMonthChanged: (month) => setState(() => calendarMonth = DateTime(month.year, month.month)),
            onDaySelected: (day) => setState(() => calendarSelectedDay = day),
          ),
          const SizedBox(height: 12),
          if (dayTasks.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Atividades em ' + formatPlannerDate(calendarSelectedDay),
                      style: const TextStyle(color: navy, fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    ...dayTasks.map((task) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Icon(
                                task.isDone ? Icons.check_circle_rounded : Icons.circle,
                                size: 15,
                                color: task.isDone ? ufscarGreen : orange,
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Text(task.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.w700)),
                              ),
                              const SizedBox(width: 8),
                              Text(formatPlannerTime(task.dueAt),
                                  style: const TextStyle(color: muted, fontSize: 12, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        )),
                  ],
                ),
              ),
            ),
          if (dayTasks.isNotEmpty) const SizedBox(height: 12),
          if (visible.isEmpty)
            EmptyAcademicState(
              icon: plannerFilter == 'Concluídas' ? Icons.task_alt_rounded : Icons.event_note_rounded,
              title: plannerTasks.isEmpty ? 'Sua agenda está vazia' : plannerFilter == 'Concluídas' ? 'Nenhuma atividade concluída' : 'Tudo em dia',
              text: plannerTasks.isEmpty
                  ? 'Adicione uma prova, entrega, leitura ou tarefa para organizar seu semestre.'
                  : 'Não há atividades nesta lista no momento.',
              actionLabel: 'Adicionar atividade',
              onAction: () => openPlannerTaskForm(),
            )
          else
            ...visible.map((task) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PlannerTaskCard(
                task: task,
                onToggle: (isDone) { togglePlannerTask(task, isDone); },
                onEdit: () { openPlannerTaskForm(task: task); },
                onDelete: () { removePlannerTask(task); },
                hasReminder: taskHasReminder(task.id, reminderRules),
                onReminder: () { openReminderSettings(task); },
              ),
            )),
        ],
      ),
    );
  }


  Widget buildDisciplines() {
    final units = activeUnits;
    final totalCredits = units.fold<int>(0, (sum, unit) => sum + unit.credits);
    final totalHours = units.fold<int>(0, (sum, unit) => sum + unit.hours);
    return pageFrame(
      'Disciplinas',
      isCatalogLoaded(academicConfig)
          ? 'Componentes curriculares do Bacharelado em Química.'
          : 'Componentes curriculares de ' + academicConfig.displayName + '.',
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (units.isEmpty)
            EmptyAcademicState(
              icon: Icons.menu_book_rounded,
              title: 'Catálogo não carregado para este curso',
              text: 'Somente o 2º perfil de Bacharelado em Química, Campus São Carlos, tem o catálogo carregado neste aplicativo. Para outros cursos, a grade começa vazia e você monta a própria grade nos Horários.',
              actionLabel: 'Alterar curso',
              onAction: openAcademicConfig,
            )
          else ...[
            responsiveGrid(
              units.asMap().entries.map((entry) => AnimatedEntrance(
                index: entry.key,
                child: CourseUnitCard(
                  unit: entry.value,
                  location: locations[entry.value.code],
                  onTap: () => openSubjectDetail(entry.value),
                ),
              )).toList(),
              minTileWidth: 330,
              aspectRatio: 1.0,
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 16),
                child: Row(
                  children: [
                    const Expanded(child: Text('Total do perfil curricular', style: TextStyle(fontWeight: FontWeight.w800))),
                    Text(
                      totalCredits.toString() + ' créditos  •  ' + totalHours.toString() + ' h',
                      style: const TextStyle(color: navy, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }


  Widget buildSchedule() {
    const days = [
      'Segunda-feira',
      'Terça-feira',
      'Quarta-feira',
      'Quinta-feira',
      'Sexta-feira',
      'Sábado',
    ];
    final sorted = List<PersonalScheduleEntry>.of(scheduleEntries)
      ..sort((a, b) {
        final dayCompare = days.indexOf(a.day).compareTo(days.indexOf(b.day));
        return dayCompare != 0 ? dayCompare : a.startMinute.compareTo(b.startMinute);
      });

    return pageFrame(
      'Horários',
      'Monte e consulte sua grade semanal de aulas.',
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: Text('Grade da semana', style: TextStyle(color: navy, fontSize: 18, fontWeight: FontWeight.w900))),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: navy, foregroundColor: Colors.white),
                onPressed: () => openScheduleForm(),
                icon: const Icon(Icons.add_rounded, size: 19),
                label: const Text('Adicionar'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (sorted.isNotEmpty) ...[
            WeeklyTimetable(
              entries: sorted,
              units: activeUnits,
              now: DateTime.now(),
              onEntryTap: (entry) {
                final unit = activeUnits.where((item) => item.code == entry.courseCode).toList().firstOrNull;
                if (unit != null) openSubjectDetail(unit);
              },
            ),
            const SizedBox(height: 16),
          ],
          if (sorted.isEmpty)
            EmptyAcademicState(
              icon: Icons.calendar_month_rounded,
              title: 'Sua grade começa aqui',
              text: 'Adicione as disciplinas, os dias, os horários e as salas das suas aulas.',
              actionLabel: 'Adicionar aula',
              onAction: () => openScheduleForm(),
            )
          else
            ...days.map((day) {
              final entries = sorted.where((entry) => entry.day == day).toList();
              if (entries.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(15, 15, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(day, style: const TextStyle(color: navy, fontSize: 15, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 10),
                        ...entries.map((entry) => PersonalScheduleTile(
                          entry: entry,
                          onEdit: () => openScheduleForm(entry: entry),
                          onDelete: () => removeScheduleEntry(entry),
                        )),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }


  Widget buildGrades() {
    final average = gradeEntries.isEmpty
        ? '—'
        : (gradeEntries.fold<double>(0, (sum, entry) => sum + entry.score) / gradeEntries.length)
            .toStringAsFixed(1)
            .replaceAll('.', ',');
    final gradeCodes = <String>[];
    for (final entry in gradeEntries) {
      if (!gradeCodes.contains(entry.courseCode)) gradeCodes.add(entry.courseCode);
    }
    return pageFrame(
      'Notas e avaliações',
      'Registre suas avaliações e acompanhe seu desempenho.',
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: Text('Seu desempenho', style: TextStyle(color: navy, fontSize: 18, fontWeight: FontWeight.w900))),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: navy, foregroundColor: Colors.white),
                onPressed: openGradeForm,
                icon: const Icon(Icons.add_rounded, size: 19),
                label: const Text('Adicionar'),
              ),
            ],
          ),
          const SizedBox(height: 13),
          responsiveGrid([
            MetricCard(icon: Icons.assignment_turned_in_outlined, value: gradeEntries.length.toString(), label: 'Avaliações', detail: 'Registradas'),
            MetricCard(icon: Icons.show_chart_rounded, value: average, label: 'Média', detail: 'Das notas inseridas'),
          ], minTileWidth: 145, aspectRatio: 1.22),
          const SizedBox(height: 16),
          if (simulatedGrades.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(16),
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
            const SizedBox(height: 12),
            ...simulatedGrades.asMap().entries.map((entry) {
              final simulated = entry.value;
              final unit = activeUnits.where((item) => item.code == simulated.courseCode).toList().firstOrNull;
              if (unit == null) return const SizedBox.shrink();
              return AnimatedEntrance(
                index: entry.key,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 11),
                  child: OverviewPanel(
                    title: unit.name,
                    icon: Icons.menu_book_rounded,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Text('Média parcial simulada', style: TextStyle(color: muted, fontSize: 12)),
                            const Spacer(),
                            Text(
                              formatScore(simulated.partialAverage),
                              style: const TextStyle(color: navy, fontSize: 19, fontWeight: FontWeight.w900),
                            ),
                          ],
                        ),
                        const Divider(height: 18),
                        ...simulated.assessments.map((assessment) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  assessment.title + (assessment.dateLabel.isEmpty ? '' : ' • ${assessment.dateLabel}'),
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                              Text(formatScore(assessment.score), style: const TextStyle(color: navy, fontWeight: FontWeight.w900)),
                            ],
                          ),
                        )),
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Wrap(
                            spacing: 4,
                            children: [
                              TextButton.icon(
                                onPressed: () => openSubjectDetail(unit),
                                icon: const Icon(Icons.edit_outlined, size: 16),
                                label: const Text('Editar notas simuladas'),
                              ),
                              TextButton.icon(
                                onPressed: () => openGradeSimulator(
                                  courseName: unit.name,
                                  scores: simulated.assessments.map((item) => item.score).toList(),
                                  average: simulated.partialAverage,
                                  isSimulated: true,
                                ),
                                icon: const Icon(Icons.calculate_outlined, size: 16),
                                label: const Text('Simular média final'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
          if (gradeEntries.isEmpty)
            EmptyAcademicState(
              icon: Icons.assessment_rounded,
              title: 'Nenhuma avaliação registrada',
              text: 'Adicione suas notas por disciplina para acompanhar sua evolução ao longo do semestre.',
              actionLabel: 'Adicionar avaliação',
              onAction: openGradeForm,
            )
          else
            ...gradeCodes.map((code) {
              final records = gradeEntries.where((entry) => entry.courseCode == code).toList()
                ..sort((a, b) => a.title.compareTo(b.title));
              final courseAverage = records.fold<double>(0, (sum, entry) => sum + entry.score) / records.length;
              return Padding(
                padding: const EdgeInsets.only(bottom: 11),
                child: OverviewPanel(
                  title: plannerCourseName(code),
                  icon: Icons.menu_book_rounded,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Text('Média registrada', style: TextStyle(color: muted, fontSize: 12)),
                          const Spacer(),
                          Text(
                            courseAverage.toStringAsFixed(1).replaceAll('.', ','),
                            style: const TextStyle(color: navy, fontSize: 19, fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                      const Divider(height: 18),
                      ...records.map((record) => PersonalGradeTile(
                        entry: record,
                        onDelete: () => removeGradeEntry(record),
                      )),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => openGradeSimulator(
                            courseName: plannerCourseName(code),
                            scores: records.map((record) => record.score).toList(),
                            average: courseAverage,
                          ),
                          icon: const Icon(Icons.calculate_outlined, size: 16),
                          label: const Text('Simular média final'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }



  Widget buildDocuments() {
    return pageFrame(
      'Central acadêmica',
      'Acesse rapidamente as principais áreas da sua rotina universitária.',
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          responsiveGrid([
            DocumentCard(
              icon: Icons.menu_book_rounded,
              title: 'Matriz curricular',
              description: 'Disciplinas, créditos e pré-requisitos do curso.',
              action: 'Ver disciplinas',
              onTap: () => setState(() => selectedIndex = 2),
            ),
            DocumentCard(
              icon: Icons.calendar_month_rounded,
              title: 'Grade semanal',
              description: 'Organize aulas, horários e salas em um só lugar.',
              action: 'Abrir horários',
              onTap: () => setState(() => selectedIndex = 3),
            ),
            DocumentCard(
              icon: Icons.assessment_rounded,
              title: 'Notas e avaliações',
              description: 'Registre resultados e acompanhe suas médias.',
              action: 'Acompanhar notas',
              onTap: () => setState(() => selectedIndex = 4),
            ),
            DocumentCard(
              icon: Icons.trending_up_rounded,
              title: 'Progresso do semestre',
              description: 'Médias por disciplina, tarefas concluídas e próximos prazos.',
              action: 'Ver progresso',
              onTap: () => setState(() => selectedIndex = 7),
            ),
            DocumentCard(
              icon: Icons.event_note_rounded,
              title: 'Agenda acadêmica',
              description: 'Provas, trabalhos, leituras e prazos importantes.',
              action: 'Abrir agenda',
              onTap: () => setState(() => selectedIndex = 1),
            ),
            DocumentCard(
              icon: Icons.backup_rounded,
              title: 'Backup dos dados',
              description: 'Exporte e importe suas atividades, grade e notas.',
              action: 'Abrir backup',
              onTap: () => setState(() => selectedIndex = 6),
            ),
          ], minTileWidth: 230, aspectRatio: 1.3),
          const SizedBox(height: 16),
          OverviewPanel(
            title: 'Coordenação do curso',
            icon: Icons.support_agent_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(academicConfig.displayName + ' — ' + academicConfig.campus, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 7),
                const Text('E-mail: ' + departmentEmail),
                const Text('Telefone: ' + departmentPhone),
                const SizedBox(height: 7),
                const Text(departmentAddress, style: TextStyle(color: muted, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget buildProfile() {
    return pageFrame(
      'Meu perfil',
      'Sua identificação e informações acadêmicas.',
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(19),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text('Identificação do estudante', style: TextStyle(color: navy, fontSize: 18, fontWeight: FontWeight.w900)),
                      ),
                      if (profileSaved)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(color: ufscarGreenSoft, borderRadius: BorderRadius.circular(30)),
                          child: const Text('Perfil ativo', style: TextStyle(color: ufscarGreen, fontSize: 11, fontWeight: FontWeight.w800)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text('Personalize sua experiência acadêmica com seus dados.', style: TextStyle(color: muted)),
                  const SizedBox(height: 17),
                  TextField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Nome completo', prefixIcon: Icon(Icons.person_outline_rounded)),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: raController,
                    keyboardType: TextInputType.number,
                    maxLength: 12,
                    decoration: const InputDecoration(labelText: 'Número UFSCar (RA)', prefixIcon: Icon(Icons.badge_outlined), counterText: ''),
                  ),
                  const SizedBox(height: 13),
                  ReadOnlyDetail(label: 'Curso', value: academicConfig.displayName),
                  const SizedBox(height: 8),
                  ReadOnlyDetail(label: 'Campus', value: academicConfig.campus),
                  const SizedBox(height: 8),
                  ReadOnlyDetail(label: 'Perfil curricular', value: academicConfig.profile),
                  const SizedBox(height: 8),
                  if (!isCatalogLoaded(academicConfig))
                    const Text(
                      'Somente o 2º perfil de Bacharelado em Química, Campus São Carlos, tem o catálogo carregado neste aplicativo.',
                      style: TextStyle(color: muted, fontSize: 12, height: 1.4),
                    ),
                  const SizedBox(height: 13),
                  OutlinedButton.icon(
                    onPressed: openAcademicConfig,
                    icon: const Icon(Icons.school_rounded, size: 18),
                    label: const Text('Alterar curso e campus'),
                  ),
                  const SizedBox(height: 17),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: navy,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      onPressed: saveProfile,
                      icon: const Icon(Icons.save_rounded),
                      label: const Text('Salvar perfil'),
                    ),
                  ),
                  if (profileSaved) ...[
                    const SizedBox(height: 6),
                    TextButton.icon(
                      onPressed: clearProfile,
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: const Text('Apagar perfil'),
                      style: TextButton.styleFrom(foregroundColor: muted),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(19),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Seus dados', style: TextStyle(color: navy, fontSize: 18, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  const Text(
                    'Faça uma cópia de segurança das suas atividades, grade e notas. O backup fica só com você: o aplicativo não envia seus dados para nenhum servidor.',
                    style: TextStyle(color: muted, height: 1.45),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: exportBackup,
                          icon: const Icon(Icons.upload_rounded, size: 18),
                          label: const Text('Exportar backup'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: importBackup,
                          icon: const Icon(Icons.download_rounded, size: 18),
                          label: const Text('Importar backup'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(19),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text('Lembretes', style: TextStyle(color: navy, fontSize: 18, fontWeight: FontWeight.w900)),
                      ),
                      Switch(value: remindersEnabled, onChanged: setRemindersEnabled),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ReminderService.instance.supported
                        ? 'Quando ativados, o aplicativo avisa no dia do prazo ou um dia antes, no horário que você escolher em cada atividade. A permissão de notificações é pedida na primeira ativação.'
                        : 'Nesta versão web os lembretes não são suportados pelo navegador. Eles funcionam no aplicativo Android.',
                    style: const TextStyle(color: muted, height: 1.45),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => setState(() => selectedIndex = 1),
                    icon: const Icon(Icons.event_note_rounded, size: 18),
                    label: const Text('Configurar lembretes na Agenda'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

}
