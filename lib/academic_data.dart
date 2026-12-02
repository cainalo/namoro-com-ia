class CourseUnit {
  const CourseUnit({
    required this.code,
    required this.name,
    required this.theoryCredits,
    required this.practiceCredits,
    required this.prerequisite,
    required this.department,
    required this.scheduleReference,
    this.observation,
  });

  final String code;
  final String name;
  final int theoryCredits;
  final int practiceCredits;
  final String prerequisite;
  final String department;
  final String scheduleReference;
  final String? observation;

  int get credits => theoryCredits + practiceCredits;
  int get hours => credits * 15;
}

const courseName = 'Bacharelado em Química';
const campusName = 'Campus São Carlos';
const officialCourseUrl = 'https://www.prograd.ufscar.br/pt-br/cursos/cursos-oferecidos/quimica/sao-carlos';
const officialCatalogUrl = 'https://www.dq.ufscar.br/catalogo_bacharelado-qubd-2026.pdf';
const officialMatrixUrl = 'https://www.prograd.ufscar.br/pt-br/assets/arquivos/cursos/cursos-oferecidos/quimica/Quimica%20Sao%20Carlos%20Bacharelado%20Matriz%20Curricular.pdf';
const officialCalendarUrl = 'https://www.prograd.ufscar.br/pt-br/assets/arquivos/estudantes/calendarios/2026/academicos/calendario-2026-cursos-semestrais.pdf/@@download/file/Calend%C3%A1rio%202026%20-%20Cursos%20Semestrais.pdf';
const sigaUrl = 'https://sistemas.ufscar.br/siga';
const documentsUrl = 'https://www.prograd.ufscar.br/pt-br/estudantes/documentos-academicos';
const departmentAddress = 'Rodovia Washington Luís, km 235, São Carlos - SP, CEP 13565-905';
const departmentEmail = 'coordq@ufscar.br';
const departmentPhone = '(16) 3509-1827';

const secondProfileUnits = <CourseUnit>[
  CourseUnit(
    code: '07.107-2',
    name: 'Química Inorgânica Experimental',
    theoryCredits: 0,
    practiceCredits: 4,
    prerequisite: '07.018-1 — Química Experimental Geral',
    department: 'Departamento de Química (DQ)',
    scheduleReference: 'TER 08 e TER 10 • QUA 08 e QUA 10 • QUI 08 e QUI 10',
  ),
  CourseUnit(
    code: '07.121-8',
    name: 'Química Inorgânica dos Elementos',
    theoryCredits: 4,
    practiceCredits: 0,
    prerequisite: '07.022-0 — Química Geral',
    department: 'Departamento de Química (DQ)',
    scheduleReference: 'TER 14 • SEX 08',
    observation: 'O catálogo indica cursar simultaneamente com 07.107-2 — Química Inorgânica Experimental.',
  ),
  CourseUnit(
    code: '07.232-0',
    name: 'Química Orgânica I',
    theoryCredits: 4,
    practiceCredits: 0,
    prerequisite: '07.022-0 — Química Geral',
    department: 'Departamento de Química (DQ)',
    scheduleReference: 'SEG 10 • QUI 16',
  ),
  CourseUnit(
    code: '07.408-0',
    name: 'Química Analítica Clássica Experimental',
    theoryCredits: 0,
    practiceCredits: 4,
    prerequisite: '07.406-3 — Química Analítica Geral',
    department: 'Departamento de Química (DQ)',
    scheduleReference: 'TER 08 e TER 10 • QUA 08 e QUA 10 • QUI 08 e QUI 10',
  ),
  CourseUnit(
    code: '08.920-6',
    name: 'Cálculo 2',
    theoryCredits: 3,
    practiceCredits: 1,
    prerequisite: '08.910-9 — Cálculo 1',
    department: 'Departamento de Matemática (DM)',
    scheduleReference: 'SEG 14 • QUA 16',
  ),
  CourseUnit(
    code: '08.940-1',
    name: 'Séries e Equações Diferenciais',
    theoryCredits: 3,
    practiceCredits: 1,
    prerequisite: '08.910-9 — Cálculo 1',
    department: 'Departamento de Matemática (DM)',
    scheduleReference: 'TER 16 • QUI 14',
  ),
];

int get secondProfileCredits => secondProfileUnits.fold(0, (sum, item) => sum + item.credits);
int get secondProfileHours => secondProfileUnits.fold(0, (sum, item) => sum + item.hours);


class WeeklyScheduleEntry {
  const WeeklyScheduleEntry({
    required this.day,
    required this.time,
    this.courseCode,
    this.courseName,
    this.location,
    this.isDoubleLab = false,
  });

  final String day;
  final String time;
  final String? courseCode;
  final String? courseName;
  final String? location;
  final bool isDoubleLab;

  bool get isFree => courseCode == null;
}

const weeklySchedule = <WeeklyScheduleEntry>[
  WeeklyScheduleEntry(day: 'Segunda-feira', time: '08:00–10:00', courseCode: '07.121-8', courseName: 'Química Inorgânica dos Elementos', location: 'Sala demonstrativa DQ-01'),
  WeeklyScheduleEntry(day: 'Segunda-feira', time: '10:00–12:00', courseCode: '07.232-0', courseName: 'Química Orgânica I', location: 'Sala demonstrativa DQ-02'),
  WeeklyScheduleEntry(day: 'Segunda-feira', time: '14:00–16:00', courseCode: '08.920-6', courseName: 'Cálculo 2', location: 'Sala demonstrativa DM-01'),
  WeeklyScheduleEntry(day: 'Segunda-feira', time: '16:00–18:00', location: 'Estudo independente'),
  WeeklyScheduleEntry(day: 'Terça-feira', time: '08:00–10:00', courseCode: '07.107-2', courseName: 'Química Inorgânica Experimental', location: 'Laboratório didático simulado DQ-L1', isDoubleLab: true),
  WeeklyScheduleEntry(day: 'Terça-feira', time: '10:00–12:00', courseCode: '07.107-2', courseName: 'Química Inorgânica Experimental', location: 'Laboratório didático simulado DQ-L1', isDoubleLab: true),
  WeeklyScheduleEntry(day: 'Terça-feira', time: '14:00–16:00', courseCode: '08.940-1', courseName: 'Séries e Equações Diferenciais', location: 'Sala demonstrativa DM-01'),
  WeeklyScheduleEntry(day: 'Terça-feira', time: '16:00–18:00', courseCode: '07.121-8', courseName: 'Química Inorgânica dos Elementos', location: 'Sala demonstrativa DQ-01'),
  WeeklyScheduleEntry(day: 'Quarta-feira', time: '08:00–10:00', courseCode: '07.408-0', courseName: 'Química Analítica Clássica Experimental', location: 'Laboratório didático simulado DQ-L2', isDoubleLab: true),
  WeeklyScheduleEntry(day: 'Quarta-feira', time: '10:00–12:00', courseCode: '07.408-0', courseName: 'Química Analítica Clássica Experimental', location: 'Laboratório didático simulado DQ-L2', isDoubleLab: true),
  WeeklyScheduleEntry(day: 'Quarta-feira', time: '14:00–16:00', courseCode: '07.232-0', courseName: 'Química Orgânica I', location: 'Sala demonstrativa DQ-02'),
  WeeklyScheduleEntry(day: 'Quarta-feira', time: '16:00–18:00', location: 'Estudo independente'),
  WeeklyScheduleEntry(day: 'Quinta-feira', time: '08:00–10:00', courseCode: '08.920-6', courseName: 'Cálculo 2', location: 'Sala demonstrativa DM-01'),
  WeeklyScheduleEntry(day: 'Quinta-feira', time: '10:00–12:00', courseCode: '08.940-1', courseName: 'Séries e Equações Diferenciais', location: 'Sala demonstrativa DM-01'),
  WeeklyScheduleEntry(day: 'Quinta-feira', time: '14:00–16:00', location: 'Estudo independente'),
  WeeklyScheduleEntry(day: 'Quinta-feira', time: '16:00–18:00', location: 'Estudo independente'),
  WeeklyScheduleEntry(day: 'Sexta-feira', time: '14:00–16:00', location: 'Estudo independente'),
  WeeklyScheduleEntry(day: 'Sexta-feira', time: '16:00–18:00', location: 'Estudo independente'),
];

const scheduleNotice =
    'Grade simulada montada a partir das faixas de horário informadas. As seis disciplinas do perfil 02 ocupam 24 horas semanais, com blocos duplos para os laboratórios. Os demais horários ficam livres para estudo. Todas as salas e os locais indicados são apenas exemplos e precisam ser confirmados no SIGA.';

class DemoGrade {
  const DemoGrade({
    required this.courseCode,
    required this.courseName,
    required this.firstAssessment,
    required this.secondAssessment,
    required this.partialAverage,
    required this.attendance,
  });

  final String courseCode;
  final String courseName;
  final double firstAssessment;
  final double secondAssessment;
  final double partialAverage;
  final int attendance;
}

const demoGrades = <DemoGrade>[
  DemoGrade(courseCode: '07.107-2', courseName: 'Química Inorgânica Experimental', firstAssessment: 8.2, secondAssessment: 9.0, partialAverage: 8.6, attendance: 96),
  DemoGrade(courseCode: '07.121-8', courseName: 'Química Inorgânica dos Elementos', firstAssessment: 7.6, secondAssessment: 8.4, partialAverage: 8.0, attendance: 94),
  DemoGrade(courseCode: '07.232-0', courseName: 'Química Orgânica I', firstAssessment: 8.5, secondAssessment: 7.8, partialAverage: 8.2, attendance: 92),
  DemoGrade(courseCode: '07.408-0', courseName: 'Química Analítica Clássica Experimental', firstAssessment: 7.9, secondAssessment: 8.7, partialAverage: 8.3, attendance: 98),
  DemoGrade(courseCode: '08.940-1', courseName: 'Séries e Equações Diferenciais', firstAssessment: 6.8, secondAssessment: 7.6, partialAverage: 7.2, attendance: 88),
  DemoGrade(courseCode: '08.920-6', courseName: 'Cálculo 2', firstAssessment: 7.3, secondAssessment: 8.0, partialAverage: 7.7, attendance: 90),
];
