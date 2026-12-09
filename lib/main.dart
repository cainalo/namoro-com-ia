import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'academic_data.dart';
import 'planner_data.dart';

const navy = Color(0xFF17324D);
const navyDeep = Color(0xFF10283F);
const orange = Color(0xFFE76B3A);
const cream = Color(0xFFF5F3EE);
const surface = Colors.white;
const ink = Color(0xFF202B36);
const muted = Color(0xFF647383);
const line = Color(0xFFE3E8EC);


List<PlannerTask> decodePlannerTasks(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded.whereType<Map>()
        .map((entry) => PlannerTask.fromJson(Map<String, dynamic>.from(entry)))
        .where((task) => task.title.trim().isNotEmpty)
        .toList();
  } catch (_) {
    return [];
  }
}


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const UFSCarPlannerApp());
}

class UFSCarPlannerApp extends StatelessWidget {
  const UFSCarPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UFSCar Planner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: navy,
          brightness: Brightness.light,
          primary: navy,
          secondary: orange,
          surface: surface,
        ),
        scaffoldBackgroundColor: cream,
        appBarTheme: const AppBarTheme(
          backgroundColor: surface,
          foregroundColor: ink,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          toolbarHeight: 72,
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(color: navyDeep, fontSize: 32, fontWeight: FontWeight.w800),
          headlineMedium: TextStyle(color: navyDeep, fontSize: 27, fontWeight: FontWeight.w800),
          titleLarge: TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.w800),
          titleMedium: TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w700),
          bodyLarge: TextStyle(color: ink, fontSize: 15, height: 1.5),
          bodyMedium: TextStyle(color: ink, fontSize: 14, height: 1.45),
          bodySmall: TextStyle(color: muted, fontSize: 12, height: 1.4),
        ),
        cardTheme: CardThemeData(
          color: surface,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: line),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surface,
          contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: line)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: line)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: navy, width: 1.5)),
        ),
      ),
      home: const StudentHome(),
    );
  }
}

class StudentHome extends StatefulWidget {
  const StudentHome({super.key});

  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {
  static const labels = ['Início', 'Planejador', 'Disciplinas', 'Horários', 'Notas', 'Documentos', 'Meu perfil'];
  static const icons = [
    Icons.dashboard_rounded,
    Icons.event_note_rounded,
    Icons.menu_book_rounded,
    Icons.calendar_month_rounded,
    Icons.assessment_rounded,
    Icons.folder_copy_rounded,
    Icons.person_rounded,
  ];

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
  String plannerFilter = 'Pendentes';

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

  Future<void> loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        studentName = prefs.getString('student_name') ?? '';
        studentRa = prefs.getString('student_ra') ?? '';
        final rawTasks = prefs.getString('planner_tasks_v1');
        plannerTasks = rawTasks == null ? [] : decodePlannerTasks(rawTasks);
        final rawSchedule = prefs.getString('personal_schedule_v1');
        final rawGrades = prefs.getString('personal_grades_v1');
        scheduleEntries = rawSchedule == null ? [] : decodeScheduleEntries(rawSchedule);
        gradeEntries = rawGrades == null ? [] : decodeGradeEntries(rawGrades);
        nameController.text = studentName;
        raController.text = studentRa;
        profileSaved = prefs.getBool('student_profile_saved') ?? false;
        loading = false;
      });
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

  Future<void> openScheduleForm({PersonalScheduleEntry? entry}) async {
    final result = await showDialog<PersonalScheduleEntry>(
      context: context,
      builder: (dialogContext) => ScheduleEntryDialog(entry: entry),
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

  Future<void> openGradeForm() async {
    final result = await showDialog<PersonalGradeEntry>(
      context: context,
      builder: (dialogContext) => const GradeEntryDialog(),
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
      builder: (dialogContext) => PlannerTaskDialog(task: task),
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
  }

  Future<void> togglePlannerTask(PlannerTask task, bool isDone) async {
    final index = plannerTasks.indexWhere((item) => item.id == task.id);
    if (index < 0) return;
    setState(() => plannerTasks[index] = plannerTasks[index].copyWith(isDone: isDone));
    await persistPlannerTasks();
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
    setState(() => plannerTasks.removeWhere((item) => item.id == task.id));
    await persistPlannerTasks(successMessage: 'Atividade excluída.');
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
                    indicatorColor: const Color(0xFFEAF0F5),
                    destinations: const [
                      NavigationRailDestination(icon: Icon(Icons.dashboard_rounded), label: Text('Início')),
                      NavigationRailDestination(icon: Icon(Icons.event_note_rounded), label: Text('Agenda')),
                      NavigationRailDestination(icon: Icon(Icons.menu_book_rounded), label: Text('Disciplinas')),
                      NavigationRailDestination(icon: Icon(Icons.calendar_month_rounded), label: Text('Horários')),
                      NavigationRailDestination(icon: Icon(Icons.assessment_rounded), label: Text('Notas')),
                      NavigationRailDestination(icon: Icon(Icons.folder_copy_rounded), label: Text('Documentos')),
                      NavigationRailDestination(icon: Icon(Icons.person_rounded), label: Text('Perfil')),
                    ],
                  ),
                ),
              Expanded(child: buildPage()),
            ],
          ),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: selectedIndex <= 2 ? selectedIndex : 3,
                  height: 72,
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  onDestinationSelected: (index) {
                    if (index == 3) {
                      openMoreMenu();
                    } else {
                      setState(() => selectedIndex = index);
                    }
                  },
                  destinations: const [
                    NavigationDestination(icon: Icon(Icons.dashboard_rounded), label: 'Início'),
                    NavigationDestination(icon: Icon(Icons.event_note_rounded), label: 'Agenda'),
                    NavigationDestination(icon: Icon(Icons.menu_book_rounded), label: 'Curso'),
                    NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Mais'),
                  ],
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
      default: return buildOverview();
    }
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
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 25),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(color: Color(0x1717324D), blurRadius: 22, offset: Offset(0, 9)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'CAMPUS SÃO CARLOS',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 17),
                Text(
                  studentName.isEmpty ? 'Bem-vindo(a)' : 'Olá, ' + studentName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                const Text(
                  courseName,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 27, height: 1.15, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                Text(
                  '2º perfil curricular  •  Integral  •  Presencial',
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
          const SizedBox(height: 15),
          responsiveGrid([
            MetricCard(icon: Icons.menu_book_rounded, value: secondProfileUnits.length.toString(), label: 'Disciplinas', detail: 'Perfil curricular'),
            MetricCard(icon: Icons.school_rounded, value: secondProfileCredits.toString(), label: 'Créditos', detail: 'Carga curricular'),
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
                      secondProfileUnits.length.toString() + ' componentes curriculares • ' +
                          secondProfileCredits.toString() + ' créditos',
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
                                  Text(_formatPlannerDate(task.dueAt),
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
          const SizedBox(height: 12),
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
              ),
            )),
        ],
      ),
    );
  }


  Widget buildDisciplines() {
    return pageFrame(
      'Disciplinas',
      'Componentes curriculares do Bacharelado em Química.',
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          responsiveGrid(
            secondProfileUnits.map((unit) => CourseUnitCard(unit: unit)).toList(),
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
                    secondProfileCredits.toString() + ' créditos  •  ' + secondProfileHours.toString() + ' h',
                    style: const TextStyle(color: navy, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),
          ),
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
          if (gradeEntries.isEmpty)
            EmptyAcademicState(
              icon: Icons.assessment_rounded,
              title: 'Nenhuma avaliação registrada',
              text: 'Adicione suas notas por disciplina para acompanhar sua evolução ao longo do semestre.',
              actionLabel: 'Adicionar avaliação',
              onAction: openGradeForm,
            )
          else
            ...secondProfileUnits.map((unit) {
              final records = gradeEntries.where((entry) => entry.courseCode == unit.code).toList()
                ..sort((a, b) => a.title.compareTo(b.title));
              if (records.isEmpty) return const SizedBox.shrink();
              final courseAverage = records.fold<double>(0, (sum, entry) => sum + entry.score) / records.length;
              return Padding(
                padding: const EdgeInsets.only(bottom: 11),
                child: OverviewPanel(
                  title: unit.name,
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
              icon: Icons.event_note_rounded,
              title: 'Agenda acadêmica',
              description: 'Provas, trabalhos, leituras e prazos importantes.',
              action: 'Abrir agenda',
              onTap: () => setState(() => selectedIndex = 1),
            ),
          ], minTileWidth: 230, aspectRatio: 1.3),
          const SizedBox(height: 16),
          const OverviewPanel(
            title: 'Coordenação do curso',
            icon: Icons.support_agent_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bacharelado em Química — Campus São Carlos', style: TextStyle(fontWeight: FontWeight.w700)),
                SizedBox(height: 7),
                Text('E-mail: ' + departmentEmail),
                Text('Telefone: ' + departmentPhone),
                SizedBox(height: 7),
                Text(departmentAddress, style: TextStyle(color: muted, height: 1.4)),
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
                          decoration: BoxDecoration(color: const Color(0xFFEAF3EE), borderRadius: BorderRadius.circular(30)),
                          child: const Text('Perfil ativo', style: TextStyle(color: Color(0xFF2E7653), fontSize: 11, fontWeight: FontWeight.w800)),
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
                  const ReadOnlyDetail(label: 'Curso', value: courseName),
                  const SizedBox(height: 8),
                  const ReadOnlyDetail(label: 'Campus', value: campusName),
                  const SizedBox(height: 8),
                  const ReadOnlyDetail(label: 'Perfil curricular', value: '2º perfil'),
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
        ],
      ),
    );
  }


}


String _formatPlannerDate(DateTime value) {
  return value.day.toString().padLeft(2, '0') + '/' +
      value.month.toString().padLeft(2, '0') + '/' + value.year.toString();
}
String _formatPlannerTime(DateTime value) {
  return value.hour.toString().padLeft(2, '0') + ':' + value.minute.toString().padLeft(2, '0');
}
String _plannerCourseName(String? code) {
  if (code == null || code.isEmpty) return '';
  for (final unit in secondProfileUnits) {
    if (unit.code == code) return unit.name;
  }
  return code;
}

class PlannerTaskCard extends StatelessWidget {
  const PlannerTaskCard({super.key, required this.task, required this.onToggle, required this.onEdit, required this.onDelete});
  final PlannerTask task;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isOverdue = !task.isDone && task.dueAt.isBefore(DateTime.now());
    final course = _plannerCourseName(task.courseCode);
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
                  Icon(isOverdue ? Icons.warning_amber_rounded : Icons.schedule_rounded, size: 15, color: isOverdue ? orange : muted),
                  const SizedBox(width: 5),
                  Expanded(child: Text(
                    (isOverdue ? 'Atrasada • ' : task.isDone ? 'Concluída • ' : 'Prazo • ') +
                        _formatPlannerDate(task.dueAt) + ' às ' + _formatPlannerTime(task.dueAt),
                    style: TextStyle(color: isOverdue ? orange : muted, fontSize: 12, fontWeight: isOverdue ? FontWeight.w800 : FontWeight.w600),
                  )),
                ]),
              ],
            )),
            const SizedBox(width: 4),
            Column(children: [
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
  const PlannerTaskDialog({super.key, this.task});
  final PlannerTask? task;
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
    courseCode = secondProfileUnits.any((unit) => unit.code == existingCode) ? existingCode : '';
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
                  ...secondProfileUnits.map((unit) => DropdownMenuItem(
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
                OutlinedButton.icon(onPressed: pickDate, icon: const Icon(Icons.calendar_today_outlined, size: 16), label: Text(_formatPlannerDate(dueAt))),
                OutlinedButton.icon(onPressed: pickTime, icon: const Icon(Icons.schedule_rounded, size: 16), label: Text(_formatPlannerTime(dueAt))),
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

class MetricCard extends StatelessWidget {
  const MetricCard({super.key, required this.icon, required this.value, required this.label, required this.detail});
  final IconData icon;
  final String value;
  final String label;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 13),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: orange, size: 20),
            const SizedBox(height: 7),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: const TextStyle(color: navy, fontSize: 24, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
            ),
            const SizedBox(height: 2),
            Text(
              detail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

class OverviewPanel extends StatelessWidget {
  const OverviewPanel({super.key, required this.title, required this.icon, required this.child});
  final String title;
  final IconData icon;
  final Widget child;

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
                Icon(icon, color: orange, size: 21),
                const SizedBox(width: 9),
                Expanded(child: Text(title, style: const TextStyle(color: navy, fontSize: 16, fontWeight: FontWeight.w800))),
              ],
            ),
            const SizedBox(height: 13),
            child,
          ],
        ),
      ),
    );
  }
}

class CourseUnitCard extends StatelessWidget {
  const CourseUnitCard({super.key, required this.unit});
  final CourseUnit unit;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(color: const Color(0xFFFFEEE7), borderRadius: BorderRadius.circular(9)),
                  child: Text(unit.code, style: const TextStyle(color: orange, fontWeight: FontWeight.w900, fontSize: 12)),
                ),
                const Spacer(),
                Text(unit.credits.toString() + ' créditos', style: const TextStyle(color: navy, fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 11),
            Text(unit.name, style: const TextStyle(color: navy, fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                SmallTag(label: unit.hours.toString() + ' h no semestre'),
                SmallTag(label: unit.theoryCredits.toString() + ' teóricos'),
                SmallTag(label: unit.practiceCredits.toString() + ' práticos'),
              ],
            ),
            const SizedBox(height: 11),
            Text('Pré-requisito: ' + unit.prerequisite, style: const TextStyle(color: muted, fontSize: 13)),
            const SizedBox(height: 6),
            Text('Horário no catálogo: ' + unit.scheduleReference, style: const TextStyle(color: navy, fontSize: 12, fontWeight: FontWeight.w600)),
            if (unit.observation != null) ...[
              const SizedBox(height: 5),
              Text('Observação: ' + unit.observation!, style: const TextStyle(color: muted, fontSize: 12)),
            ],
            const SizedBox(height: 4),
            Text(unit.department, style: const TextStyle(color: muted, fontSize: 12)),
            const SizedBox(height: 9),
          ],
        ),
      ),
    );
  }
}

class SmallTag extends StatelessWidget {
  const SmallTag({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(color: const Color(0xFFF2F5F7), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: const TextStyle(color: muted, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}

class EmptyAcademicState extends StatelessWidget {
  const EmptyAcademicState({super.key, required this.icon, required this.title, required this.text, required this.actionLabel, required this.onAction});
  final IconData icon;
  final String title;
  final String text;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 21, vertical: 29),
        child: Column(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(color: const Color(0xFFFFEEE7), borderRadius: BorderRadius.circular(17)),
              child: Icon(icon, color: orange, size: 29),
            ),
            const SizedBox(height: 15),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(color: navy, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: Text(text, textAlign: TextAlign.center, style: const TextStyle(color: muted, height: 1.55)),
            ),
            const SizedBox(height: 17),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: navy, foregroundColor: Colors.white),
              onPressed: onAction,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class DocumentCard extends StatelessWidget {
  const DocumentCard({super.key, required this.icon, required this.title, required this.description, required this.action, required this.onTap});
  final IconData icon;
  final String title;
  final String description;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: const Color(0xFFEAF0F5), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: navy),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: navy, fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 5),
                  Text(description, style: const TextStyle(color: muted, height: 1.4)),
                  const SizedBox(height: 7),
                  TextButton(onPressed: onTap, child: Text(action)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReadOnlyDetail extends StatelessWidget {
  const ReadOnlyDetail({super.key, required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(color: const Color(0xFFF4F6F8), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          SizedBox(width: 112, child: Text(label, style: const TextStyle(color: muted, fontSize: 12))),
          Expanded(child: Text(value, style: const TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}


class UFSCarWordmark extends StatelessWidget {
  const UFSCarWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 37,
          height: 37,
          decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(12)),
          child: Stack(
            children: [
              const Center(child: Icon(Icons.auto_stories_rounded, color: Colors.white, size: 22)),
              Positioned(
                right: 5,
                bottom: 5,
                child: Container(width: 7, height: 7, decoration: const BoxDecoration(color: orange, shape: BoxShape.circle)),
              ),
            ],
          ),
        ),
        const SizedBox(width: 9),
        const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('UFSCar', style: TextStyle(color: navy, fontSize: 17, height: 1.0, fontWeight: FontWeight.w900)),
            SizedBox(height: 4),
            Text('PLANNER', style: TextStyle(color: orange, fontSize: 9, height: 1.0, letterSpacing: 2.0, fontWeight: FontWeight.w900)),
          ],
        ),
      ],
    );
  }
}

class MoreDestinationTile extends StatelessWidget {
  const MoreDestinationTile({super.key, required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF4F6F8),
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(icon, color: navy, size: 21),
              const SizedBox(width: 9),
              Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: navy, fontWeight: FontWeight.w800))),
              const Icon(Icons.chevron_right_rounded, color: muted, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatMinutes(int value) {
  final hours = value ~/ 60;
  final minutes = value % 60;
  return hours.toString().padLeft(2, '0') + ':' + minutes.toString().padLeft(2, '0');
}

class PersonalScheduleEntry {
  const PersonalScheduleEntry({
    required this.id,
    required this.courseCode,
    required this.day,
    required this.startMinute,
    required this.endMinute,
    this.room = '',
  });

  final String id;
  final String courseCode;
  final String day;
  final int startMinute;
  final int endMinute;
  final String room;

  Map<String, dynamic> toJson() => {
    'id': id,
    'courseCode': courseCode,
    'day': day,
    'startMinute': startMinute,
    'endMinute': endMinute,
    'room': room,
  };

  factory PersonalScheduleEntry.fromJson(Map<String, dynamic> json) => PersonalScheduleEntry(
    id: json['id']?.toString() ?? DateTime.now().microsecondsSinceEpoch.toString(),
    courseCode: json['courseCode']?.toString() ?? '',
    day: json['day']?.toString() ?? 'Segunda-feira',
    startMinute: (json['startMinute'] as num?)?.toInt() ?? 480,
    endMinute: (json['endMinute'] as num?)?.toInt() ?? 600,
    room: json['room']?.toString() ?? '',
  );
}

List<PersonalScheduleEntry> decodeScheduleEntries(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded.whereType<Map>()
        .map((entry) => PersonalScheduleEntry.fromJson(Map<String, dynamic>.from(entry)))
        .where((entry) => entry.courseCode.isNotEmpty && entry.endMinute > entry.startMinute)
        .toList();
  } catch (_) {
    return [];
  }
}

class PersonalGradeEntry {
  const PersonalGradeEntry({
    required this.id,
    required this.courseCode,
    required this.title,
    required this.score,
  });

  final String id;
  final String courseCode;
  final String title;
  final double score;

  Map<String, dynamic> toJson() => {
    'id': id,
    'courseCode': courseCode,
    'title': title,
    'score': score,
  };

  factory PersonalGradeEntry.fromJson(Map<String, dynamic> json) => PersonalGradeEntry(
    id: json['id']?.toString() ?? DateTime.now().microsecondsSinceEpoch.toString(),
    courseCode: json['courseCode']?.toString() ?? '',
    title: json['title']?.toString() ?? '',
    score: (json['score'] as num?)?.toDouble() ?? 0,
  );
}

List<PersonalGradeEntry> decodeGradeEntries(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded.whereType<Map>()
        .map((entry) => PersonalGradeEntry.fromJson(Map<String, dynamic>.from(entry)))
        .where((entry) => entry.courseCode.isNotEmpty && entry.title.trim().isNotEmpty && entry.score >= 0 && entry.score <= 10)
        .toList();
  } catch (_) {
    return [];
  }
}

class ScheduleEntryDialog extends StatefulWidget {
  const ScheduleEntryDialog({super.key, this.entry});
  final PersonalScheduleEntry? entry;

  @override
  State<ScheduleEntryDialog> createState() => _ScheduleEntryDialogState();
}

class _ScheduleEntryDialogState extends State<ScheduleEntryDialog> {
  static const days = ['Segunda-feira', 'Terça-feira', 'Quarta-feira', 'Quinta-feira', 'Sexta-feira', 'Sábado'];
  final formKey = GlobalKey<FormState>();
  late final TextEditingController roomController;
  late String courseCode;
  late String day;
  late TimeOfDay startTime;
  late TimeOfDay endTime;

  @override
  void initState() {
    super.initState();
    roomController = TextEditingController(text: widget.entry?.room ?? '');
    courseCode = widget.entry?.courseCode ?? secondProfileUnits.first.code;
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
    final startMinute = startTime.hour * 60 + startTime.minute;
    final endMinute = endTime.hour * 60 + endTime.minute;
    if (endMinute <= startMinute) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('O horário final deve ser posterior ao inicial.')));
      return;
    }
    Navigator.of(context).pop(PersonalScheduleEntry(
      id: widget.entry?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      courseCode: courseCode,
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
                DropdownButtonFormField<String>(
                  value: courseCode,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Disciplina'),
                  items: secondProfileUnits.map((unit) => DropdownMenuItem(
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
                        label: Text(_formatMinutes(startTime.hour * 60 + startTime.minute)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => pickTime(start: false),
                        icon: const Icon(Icons.schedule_rounded, size: 17),
                        label: Text(_formatMinutes(endTime.hour * 60 + endTime.minute)),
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
  const GradeEntryDialog({super.key});

  @override
  State<GradeEntryDialog> createState() => _GradeEntryDialogState();
}

class _GradeEntryDialogState extends State<GradeEntryDialog> {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final scoreController = TextEditingController();
  String courseCode = secondProfileUnits.first.code;

  @override
  void dispose() {
    titleController.dispose();
    scoreController.dispose();
    super.dispose();
  }

  void save() {
    if (!formKey.currentState!.validate()) return;
    final score = double.tryParse(scoreController.text.trim().replaceAll(',', '.'));
    if (score == null || score < 0 || score > 10) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Informe uma nota entre 0 e 10.')));
      return;
    }
    Navigator.of(context).pop(PersonalGradeEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      courseCode: courseCode,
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
              DropdownButtonFormField<String>(
                value: courseCode,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Disciplina'),
                items: secondProfileUnits.map((unit) => DropdownMenuItem(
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
        color: const Color(0xFFEAF0F5),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 86,
            child: Text(
              _formatMinutes(entry.startMinute) + '\n' + _formatMinutes(entry.endMinute),
              textAlign: TextAlign.center,
              style: const TextStyle(color: navy, fontSize: 11, height: 1.5, fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(width: 10),
          Container(width: 1, height: 39, color: const Color(0xFFD3DDE5)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_plannerCourseName(entry.courseCode), maxLines: 2, overflow: TextOverflow.ellipsis,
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

