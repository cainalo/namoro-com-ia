import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'academic_data.dart';

const navy = Color(0xFF17324D);
const navyDeep = Color(0xFF10283F);
const orange = Color(0xFFE76B3A);
const cream = Color(0xFFF5F3EE);
const surface = Colors.white;
const ink = Color(0xFF202B36);
const muted = Color(0xFF647383);
const line = Color(0xFFE3E8EC);
const officialLogo = 'https://www.ccs.ufscar.br/imagens/logotipo-png-positivo-preto.png';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const UFSCarStudentApp());
}

class UFSCarStudentApp extends StatelessWidget {
  const UFSCarStudentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UFSCar • Vida Acadêmica',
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
  static const labels = ['Início', 'Disciplinas', 'Horários', 'Notas', 'Documentos', 'Meu perfil'];
  static const icons = [
    Icons.dashboard_rounded,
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
      showMessage('Perfil local salvo neste dispositivo.');
    } catch (_) {
      showMessage('Não foi possível salvar o perfil.');
    }
  }

  Future<void> clearProfile() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Apagar perfil local?'),
        content: const Text('O nome e o RA salvos neste dispositivo serão apagados. Isso não altera a matrícula ou os dados da Universidade.'),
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
    showMessage('Perfil local apagado.');
  }

  void showMessage(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(value)));
  }

  Future<void> openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) {
      showMessage('Endereço inválido.');
      return;
    }
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) showMessage('Não foi possível abrir o endereço.');
    } catch (_) {
      showMessage('Não foi possível abrir o endereço.');
    }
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
            titleSpacing: 16,
            title: Row(
              children: [
                SizedBox(
                  width: 118,
                  height: 42,
                  child: Image.network(
                    officialLogo,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stack) => const Text(
                      'UFSCar',
                      style: TextStyle(color: navy, fontSize: 25, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Container(width: 1, height: 34, color: line),
                const SizedBox(width: 13),
                const Expanded(
                  child: Text(
                    'Vida acadêmica',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: navy, fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            actions: [
              if (profileSaved)
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF3EE),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.verified_user_outlined, size: 15, color: Color(0xFF2E7653)),
                          SizedBox(width: 6),
                          Text('Perfil local', style: TextStyle(color: Color(0xFF2E7653), fontSize: 11, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          body: Row(
            children: [
              if (wide)
                Container(
                  width: 210,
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
                    destinations: List.generate(
                      labels.length,
                      (index) => NavigationRailDestination(icon: Icon(icons[index]), label: Text(labels[index])),
                    ),
                  ),
                ),
              Expanded(child: buildPage()),
            ],
          ),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: (index) => setState(() => selectedIndex = index),
                  height: 72,
                  destinations: List.generate(
                    labels.length,
                    (index) => NavigationDestination(icon: Icon(icons[index]), label: labels[index]),
                  ),
                ),
        );
      },
    );
  }

  Widget buildPage() {
    switch (selectedIndex) {
      case 1: return buildDisciplines();
      case 2: return buildSchedule();
      case 3: return buildGrades();
      case 4: return buildDocuments();
      case 5: return buildProfile();
      default: return buildOverview();
    }
  }

  Widget pageFrame(String title, String subtitle, Widget child) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 25, 22, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(subtitle, style: const TextStyle(color: muted)),
              const SizedBox(height: 22),
              child,
              const SizedBox(height: 20),
              const FooterNote(),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildOverview() {
    return pageFrame(
      'Visão geral',
      'Sua jornada acadêmica no Campus São Carlos.',
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [BoxShadow(color: Color(0x1617324D), blurRadius: 22, offset: Offset(0, 10))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(30)),
                  child: const Text('BACHARELADO • CAMPUS SÃO CARLOS', style: TextStyle(color: Colors.white, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 16),
                Text(studentName.isEmpty ? 'Bem-vindo(a)' : 'Olá, ' + studentName, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 5),
                const Text(courseName, style: TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w800)),
                const SizedBox(height: 9),
                Text('2º semestre do curso • Perfil 02 • Integral • Presencial', style: TextStyle(color: Colors.white.withValues(alpha: .78), fontSize: 14)),
                const SizedBox(height: 19),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: orange, foregroundColor: Colors.white),
                      onPressed: () => setState(() => selectedIndex = 5),
                      icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                      label: Text(profileSaved ? 'Editar meu perfil' : 'Configurar meu perfil'),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: BorderSide(color: Colors.white.withValues(alpha: .55))),
                      onPressed: () => openUrl(sigaUrl),
                      icon: const Icon(Icons.open_in_new_rounded, size: 17),
                      label: const Text('Acessar SIGA'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 13,
            runSpacing: 13,
            children: [
              MetricCard(icon: Icons.menu_book_rounded, value: secondProfileUnits.length.toString(), label: 'disciplinas no 2º perfil', detail: 'Matriz curricular'),
              MetricCard(icon: Icons.school_rounded, value: secondProfileCredits.toString(), label: 'créditos previstos', detail: secondProfileHours.toString() + ' horas curriculares'),
              MetricCard(icon: Icons.badge_outlined, value: profileSaved ? studentRa : '—', label: 'número UFSCar', detail: profileSaved ? 'Salvo neste dispositivo' : 'Perfil não configurado'),
              const MetricCard(icon: Icons.sync_problem_rounded, value: 'SIGA', label: 'dados acadêmicos', detail: 'Integração pendente'),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final left = OverviewPanel(
                title: 'Seu percurso curricular',
                icon: Icons.route_rounded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('O 2º perfil do Bacharelado em Química reúne seis componentes curriculares, totalizando 24 créditos.'),
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: () => setState(() => selectedIndex = 1),
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text('Ver disciplinas e pré-requisitos'),
                    ),
                  ],
                ),
              );
              final right = OverviewPanel(
                title: 'Calendário acadêmico',
                icon: Icons.event_available_rounded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('2026/2 — cursos semestrais', style: TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 5),
                    const Text('17 de agosto a 19 de dezembro de 2026'),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () => openUrl(officialCalendarUrl),
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      label: const Text('Abrir calendário oficial'),
                    ),
                  ],
                ),
              );
              if (constraints.maxWidth > 760) {
                return Row(children: [Expanded(child: left), const SizedBox(width: 13), Expanded(child: right)]);
              }
              return Column(children: [left, const SizedBox(height: 13), right]);
            },
          ),
          const SizedBox(height: 16),
          NoticeCard(
            icon: Icons.info_outline_rounded,
            title: 'Dados curriculares e dados individuais',
            text: 'As disciplinas vêm da matriz oficial. Sua inscrição em turmas, horários, salas, notas e frequência ainda precisa ser consultada individualmente no SIGA.',
            actionLabel: 'Consultar o SIGA',
            onAction: () => openUrl(sigaUrl),
          ),
        ],
      ),
    );
  }

  Widget buildDisciplines() {
    return pageFrame(
      'Disciplinas',
      'Componentes do 2º perfil curricular do Bacharelado em Química.',
      Column(
        children: [
          NoticeCard(
            icon: Icons.fact_check_outlined,
            title: 'Matriz curricular oficial',
            text: 'A relação descreve o segundo perfil previsto no catálogo. Ela não confirma a inscrição pessoal em cada turma.',
            actionLabel: 'Abrir catálogo oficial 2026',
            onAction: () => openUrl(officialCatalogUrl),
          ),
          const SizedBox(height: 14),
          ...secondProfileUnits.map((unit) => Padding(
                padding: const EdgeInsets.only(bottom: 11),
                child: CourseUnitCard(unit: unit),
              )),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(child: Text('Total do 2º perfil', style: TextStyle(fontWeight: FontWeight.w800))),
                  Text(secondProfileCredits.toString() + ' créditos • ' + secondProfileHours.toString() + ' h', style: const TextStyle(color: navy, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          SourceLink(label: 'Consultar a matriz curricular na ProGrad', onTap: () => openUrl(officialMatrixUrl)),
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
    ];

    return pageFrame(
      'Horários e salas',
      'Sua grade semanal proposta para o 2º semestre de Química.',
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NoticeCard(
            icon: Icons.edit_calendar_rounded,
            title: 'Grade pessoal demonstrativa • 24 h de aula',
            text: scheduleNotice,
            actionLabel: 'Conferir turmas e salas no SIGA',
            onAction: () => openUrl(sigaUrl),
          ),
          const SizedBox(height: 14),
          ...days.map((day) {
            final entries = weeklySchedule.where((entry) => entry.day == day).toList();
            return Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        day,
                        style: const TextStyle(
                          color: navy,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...entries.map((entry) => ScheduleTile(entry: entry)),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 6),
          const OverviewPanel(
            title: 'Localização do Campus São Carlos',
            icon: Icons.location_on_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Universidade Federal de São Carlos'),
                SizedBox(height: 6),
                Text(departmentAddress),
                SizedBox(height: 8),
                Text('Os nomes de salas/laboratórios mostrados na grade são referências fictícias para prototipação. Consulte o SIGA para a localização oficial de cada turma.'),
              ],
            ),
          ),
          const SizedBox(height: 9),
          SourceLink(
            label: 'Abrir localização do campus no mapa',
            onTap: () => openUrl(
              'https://www.google.com/maps/search/?api=1&query=Universidade+Federal+de+Sao+Carlos+Campus+Sao+Carlos',
            ),
          ),
        ],
      ),
    );
  }

  Widget buildGrades() {
    return pageFrame(
      'Notas e frequência',
      'Exemplo de boletim parcial para demonstrar a experiência do aplicativo.',
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NoticeCard(
            icon: Icons.science_outlined,
            title: 'Dados demonstrativos — não são notas oficiais',
            text: 'As avaliações, médias e frequências abaixo foram inventadas para preencher o protótipo a seu pedido. Não foram consultadas no SIGA e não representam seu histórico escolar. Os valores reais só podem ser importados por integração autorizada.',
            actionLabel: 'Consultar dados oficiais no SIGA',
            onAction: () => openUrl(sigaUrl),
          ),
          const SizedBox(height: 14),
          ...demoGrades.map(
            (grade) => Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: DemoGradeCard(grade: grade),
            ),
          ),
          const SizedBox(height: 5),
          const OverviewPanel(
            title: 'Como ler este exemplo',
            icon: Icons.info_outline_rounded,
            child: Text(
              'P1 e P2 são notas ilustrativas em escala de 0 a 10. A média parcial e o percentual de frequência também são fictícios. O aplicativo não calcula aprovação nem reprovação com base nesses dados.',
            ),
          ),
          const SizedBox(height: 13),
          NoticeCard(
            icon: Icons.verified_outlined,
            title: 'Histórico escolar oficial',
            text: 'A ProGrad informa que o SIGA permite emitir Histórico Completo, Histórico Oficial e Atestado de Matrícula.',
            actionLabel: 'Ver documentos acadêmicos',
            onAction: () => openUrl(documentsUrl),
          ),
        ],
      ),
    );
  }

  Widget buildDocuments() {
    return pageFrame(
      'Documentos acadêmicos',
      'Acesso aos sistemas e às referências oficiais da Universidade.',
      Column(
        children: [
          DocumentCard(icon: Icons.assignment_turned_in_outlined, title: 'Atestado de matrícula e histórico', description: 'Emissão de documentos acadêmicos oficiais diretamente pelo SIGA.', action: 'Acessar SIGA', onTap: () => openUrl(sigaUrl)),
          const SizedBox(height: 11),
          DocumentCard(icon: Icons.grid_view_rounded, title: 'Matriz curricular do Bacharelado', description: 'Disciplinas, perfis, créditos e pré-requisitos.', action: 'Abrir matriz', onTap: () => openUrl(officialMatrixUrl)),
          const SizedBox(height: 11),
          DocumentCard(icon: Icons.menu_book_outlined, title: 'Catálogo do curso — 2026', description: 'Informações do curso, matriz curricular e ementário.', action: 'Abrir catálogo', onTap: () => openUrl(officialCatalogUrl)),
          const SizedBox(height: 11),
          DocumentCard(icon: Icons.event_note_rounded, title: 'Calendário acadêmico 2026', description: 'Datas dos períodos letivos e prazos acadêmicos.', action: 'Abrir calendário', onTap: () => openUrl(officialCalendarUrl)),
          const SizedBox(height: 15),
          const OverviewPanel(
            title: 'Coordenação do curso',
            icon: Icons.support_agent_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bacharelado em Química — Campus São Carlos'),
                SizedBox(height: 6),
                Text('E-mail: ' + departmentEmail),
                Text('Telefone: ' + departmentPhone),
                SizedBox(height: 6),
                Text(departmentAddress),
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
      'Identificação local para personalizar sua experiência acadêmica.',
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NoticeCard(
            icon: Icons.lock_outline_rounded,
            title: profileSaved ? 'Perfil salvo neste dispositivo' : 'Configure seu perfil',
            text: profileSaved
                ? 'O RA e o nome ficam armazenados localmente no aparelho. Não são enviados à UFSCar ou ao SIGA por este aplicativo.'
                : 'Informe seu número UFSCar para associar os dados locais ao perfil neste aparelho. Isso não cria uma matrícula ou uma conta no SIGA.',
            actionLabel: profileSaved ? 'Apagar perfil local' : null,
            onAction: profileSaved ? clearProfile : null,
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(19),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Identificação do estudante', style: TextStyle(color: navy, fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 15),
                  TextField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Nome completo (opcional)', prefixIcon: Icon(Icons.person_outline_rounded)),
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
                      style: FilledButton.styleFrom(backgroundColor: navy, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15)),
                      onPressed: saveProfile,
                      icon: const Icon(Icons.save_rounded),
                      label: const Text('Salvar perfil neste dispositivo'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          NoticeCard(
            icon: Icons.security_rounded,
            title: 'Privacidade e autenticação',
            text: 'Não informe sua senha do SIGA aqui. A autenticação institucional deve ocorrer no ambiente oficial. A integração autorizada com dados acadêmicos individuais depende da UFSCar.',
            actionLabel: 'Abrir ambiente oficial',
            onAction: () => openUrl(sigaUrl),
          ),
        ],
      ),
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
    return SizedBox(
      width: 220,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: orange, size: 21),
              const SizedBox(height: 11),
              Text(value, style: const TextStyle(color: navy, fontSize: 25, fontWeight: FontWeight.w900)),
              const SizedBox(height: 3),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text(detail, style: const TextStyle(color: muted, fontSize: 12)),
            ],
          ),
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

class NoticeCard extends StatelessWidget {
  const NoticeCard({super.key, required this.icon, required this.title, required this.text, this.actionLabel, this.onAction});
  final IconData icon;
  final String title;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF0F5),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFD7E1EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: navy, size: 21),
              const SizedBox(width: 9),
              Expanded(child: Text(title, style: const TextStyle(color: navy, fontWeight: FontWeight.w800, fontSize: 15))),
            ],
          ),
          const SizedBox(height: 8),
          Text(text, style: const TextStyle(color: ink, height: 1.5)),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 7),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.arrow_outward_rounded, size: 16),
                label: Text(actionLabel!),
              ),
            ),
          ],
        ],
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
            const Row(
              children: [
                Icon(Icons.info_outline_rounded, color: muted, size: 15),
                SizedBox(width: 6),
                Expanded(child: Text('Componente do currículo; inscrição individual não verificada.', style: TextStyle(color: muted, fontSize: 11))),
              ],
            ),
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

class ScheduleReferenceCard extends StatelessWidget {
  const ScheduleReferenceCard({super.key, required this.unit});
  final CourseUnit unit;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(unit.code, style: const TextStyle(color: orange, fontWeight: FontWeight.w900, fontSize: 12)),
            const SizedBox(height: 5),
            Text(unit.name, style: const TextStyle(color: navy, fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 7),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.schedule_rounded, size: 17, color: navy),
                const SizedBox(width: 8),
                Expanded(child: Text(unit.scheduleReference, style: const TextStyle(color: navy, fontWeight: FontWeight.w700))),
              ],
            ),
            const SizedBox(height: 5),
            Text(unit.department + ' • horário de referência do currículo', style: const TextStyle(color: muted, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class ScheduleTile extends StatelessWidget {
  const ScheduleTile({super.key, required this.entry});

  final WeeklyScheduleEntry entry;

  @override
  Widget build(BuildContext context) {
    final free = entry.isFree;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: free ? const Color(0xFFF4F6F8) : const Color(0xFFEAF0F5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: free ? line : const Color(0xFFD7E1EA)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108,
            child: Text(
              entry.time,
              style: const TextStyle(
                color: navy,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  free ? 'Estudo independente • horário sem aula' : entry.courseName!,
                  style: TextStyle(
                    color: free ? muted : navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (!free) ...[
                  const SizedBox(height: 4),
                  Text(entry.courseCode!, style: const TextStyle(color: muted, fontSize: 11)),
                  const SizedBox(height: 3),
                  Text(entry.location ?? 'Local demonstrativo — a confirmar', style: const TextStyle(color: muted, fontSize: 11)),
                  const SizedBox(height: 2),
                  const Text('Sala ilustrativa • confirmar no SIGA', style: TextStyle(color: muted, fontSize: 10)),
                ],
                if (free && entry.location != null) ...[
                  const SizedBox(height: 3),
                  Text(entry.location!, style: const TextStyle(color: muted, fontSize: 11)),
                ],
              ],
            ),
          ),
          if (entry.isDoubleLab)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEEE7),
                borderRadius: BorderRadius.circular(7),
              ),
              child: const Text(
                'DUPLA',
                style: TextStyle(color: orange, fontSize: 9, fontWeight: FontWeight.w900),
              ),
            ),
        ],
      ),
    );
  }
}

class DemoGradeCard extends StatelessWidget {
  const DemoGradeCard({super.key, required this.grade});

  final DemoGrade grade;

  String formatGrade(double value) => value.toStringAsFixed(1).replaceAll('.', ',');

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(grade.courseCode, style: const TextStyle(color: orange, fontWeight: FontWeight.w900, fontSize: 11)),
            const SizedBox(height: 4),
            Text(grade.courseName, style: const TextStyle(color: navy, fontSize: 15, fontWeight: FontWeight.w800)),
            const SizedBox(height: 13),
            Row(
              children: [
                Expanded(child: _GradeValue(label: 'P1', value: formatGrade(grade.firstAssessment))),
                Expanded(child: _GradeValue(label: 'P2', value: formatGrade(grade.secondAssessment))),
                Expanded(child: _GradeValue(label: 'Média parcial', value: formatGrade(grade.partialAverage), emphasized: true)),
                Expanded(child: _GradeValue(label: 'Frequência', value: '${grade.attendance}%')),
              ],
            ),
            const SizedBox(height: 10),
            const Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 14, color: muted),
                SizedBox(width: 5),
                Text('Valores fictícios • em andamento', style: TextStyle(color: muted, fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GradeValue extends StatelessWidget {
  const _GradeValue({required this.label, required this.value, this.emphasized = false});

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: muted, fontSize: 10)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: emphasized ? navy : ink,
            fontSize: emphasized ? 18 : 16,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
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
              icon: const Icon(Icons.open_in_new_rounded, size: 17),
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

class SourceLink extends StatelessWidget {
  const SourceLink({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(onPressed: onTap, icon: const Icon(Icons.open_in_new_rounded, size: 16), label: Text(label)),
    );
  }
}

class FooterNote extends StatelessWidget {
  const FooterNote({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(color: line),
          SizedBox(height: 8),
          Text(
            'Projeto em desenvolvimento. Dados curriculares consultados em fontes oficiais da UFSCar. Informações pessoais e acadêmicas devem ser confirmadas no SIGA.',
            style: TextStyle(color: muted, fontSize: 11, height: 1.5),
          ),
        ],
      ),
    );
  }
}
