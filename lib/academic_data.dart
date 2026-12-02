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
    code: '08.940-0',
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
