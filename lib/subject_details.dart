import 'academic_data.dart';

// Detalhes por disciplina: local de aula, ementa, materiais de estudo e
// notas simuladas parciais.
//
// Os dados de grade (dias e horários) continuam sendo os reais do catálogo
// e não são tocados aqui. O que este arquivo acrescenta é:
// - local habitual de aula, com link para o Google Maps (fontes oficiais;
//   o catálogo informa o departamento, não a sala de cada turma, por isso
//   o local é marcado como habitual e pode ser editado pelo estudante);
// - ementa oficial resumida do Catálogo 2026 do Bacharelado em Química;
// - materiais de estudo e atividades, como se o professor tivesse
//   adicionado, editáveis pelo estudante;
// - notas SIMULADAS e PARCIAIS: o 2º semestre de 2026 vai de 17/08 a
//   19/12/2026 e a consolidação de notas só ocorre de 14/12/2026 a
//   09/01/2027, então em 10/12/2026 não há média final. As avaliações
//   abaixo foram inventadas a pedido do estudante, só com provas e
//   trabalhos já realizados até 10/12, e são marcadas como simuladas em
//   todo lugar onde aparecem. Elas são editáveis e apagáveis.

const syllabusSource = 'Ementa: Catálogo de Informações do Curso de Bacharelado em Química 2026, DQ/UFSCar.';
const semesterEndNote = 'Semestre 2026/2 em andamento até 19/12/2026. As médias abaixo são parciais e simuladas: a consolidação das notas só começa em 14/12/2026.';
const simulatedBadge = 'Simulada — edite com suas notas reais';
const habitualLocationNote = 'Local habitual — confirme no SIGA';
const ppcBibliographyUrl = 'https://www.dq.ufscar.br/projeto-pedagogicobqbqtf-atualizado-2024-final.pdf';

class SubjectLocation {
  const SubjectLocation({
    required this.building,
    required this.room,
    required this.address,
    required this.mapsUrl,
    this.note = habitualLocationNote,
  });

  final String building;
  final String room;
  final String address;
  final String mapsUrl;
  final String note;

  Map<String, dynamic> toJson() => {
    'building': building,
    'room': room,
    'address': address,
    'mapsUrl': mapsUrl,
    'note': note,
  };

  factory SubjectLocation.fromJson(Map<String, dynamic> json) => SubjectLocation(
    building: json['building']?.toString() ?? '',
    room: json['room']?.toString() ?? '',
    address: json['address']?.toString() ?? '',
    mapsUrl: json['mapsUrl']?.toString() ?? '',
    note: json['note']?.toString() ?? habitualLocationNote,
  );

  SubjectLocation copyWith({String? building, String? room, String? address, String? mapsUrl, String? note}) {
    return SubjectLocation(
      building: building ?? this.building,
      room: room ?? this.room,
      address: address ?? this.address,
      mapsUrl: mapsUrl ?? this.mapsUrl,
      note: note ?? this.note,
    );
  }
}

class Syllabus {
  const Syllabus({required this.text, required this.source});
  final String text;
  final String source;

  Map<String, dynamic> toJson() => {'text': text, 'source': source};

  factory Syllabus.fromJson(Map<String, dynamic> json) => Syllabus(
    text: json['text']?.toString() ?? '',
    source: json['source']?.toString() ?? syllabusSource,
  );
}

class StudyMaterial {
  const StudyMaterial({
    required this.id,
    required this.title,
    required this.kind,
    this.detail = '',
    this.link,
    this.done = false,
  });

  final String id;
  final String title;
  final String kind;
  final String detail;
  final String? link;
  final bool done;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'kind': kind,
    'detail': detail,
    'link': link,
    'done': done,
  };

  factory StudyMaterial.fromJson(Map<String, dynamic> json) => StudyMaterial(
    id: json['id']?.toString() ?? DateTime.now().microsecondsSinceEpoch.toString(),
    title: json['title']?.toString() ?? '',
    kind: json['kind']?.toString() ?? 'Material',
    detail: json['detail']?.toString() ?? '',
    link: json['link']?.toString(),
    done: json['done'] as bool? ?? false,
  );

  StudyMaterial copyWith({String? title, String? kind, String? detail, String? link, bool? done}) {
    return StudyMaterial(
      id: id,
      title: title ?? this.title,
      kind: kind ?? this.kind,
      detail: detail ?? this.detail,
      link: link ?? this.link,
      done: done ?? this.done,
    );
  }
}

class AssessmentScore {
  const AssessmentScore({required this.title, required this.score, this.dateLabel = ''});
  final String title;
  final double score;
  final String dateLabel;

  Map<String, dynamic> toJson() => {'title': title, 'score': score, 'dateLabel': dateLabel};

  factory AssessmentScore.fromJson(Map<String, dynamic> json) => AssessmentScore(
    title: json['title']?.toString() ?? '',
    score: (json['score'] as num?)?.toDouble() ?? 0,
    dateLabel: json['dateLabel']?.toString() ?? '',
  );

  AssessmentScore copyWith({String? title, double? score, String? dateLabel}) {
    return AssessmentScore(
      title: title ?? this.title,
      score: score ?? this.score,
      dateLabel: dateLabel ?? this.dateLabel,
    );
  }
}

class SimulatedGrades {
  const SimulatedGrades({required this.courseCode, required this.assessments, this.simulated = true});

  final String courseCode;
  final List<AssessmentScore> assessments;

  /// Verdadeiro sempre para estes dados: são notas inventadas a pedido do
  /// estudante, parciais até 10/12/2026, e devem ser exibidas com o selo
  /// de simulação.
  final bool simulated;

  double get partialAverage {
    if (assessments.isEmpty) return 0;
    return assessments.fold<double>(0, (sum, item) => sum + item.score) / assessments.length;
  }

  Map<String, dynamic> toJson() => {
    'courseCode': courseCode,
    'assessments': assessments.map((item) => item.toJson()).toList(),
    'simulated': simulated,
  };

  factory SimulatedGrades.fromJson(Map<String, dynamic> json) {
    final raw = json['assessments'];
    final items = raw is List
        ? raw.whereType<Map>().map((entry) => AssessmentScore.fromJson(Map<String, dynamic>.from(entry))).toList()
        : <AssessmentScore>[];
    return SimulatedGrades(
      courseCode: json['courseCode']?.toString() ?? '',
      assessments: items,
      simulated: json['simulated'] as bool? ?? true,
    );
  }

  SimulatedGrades copyWith({List<AssessmentScore>? assessments, bool? simulated}) {
    return SimulatedGrades(
      courseCode: courseCode,
      assessments: assessments ?? this.assessments,
      simulated: simulated ?? this.simulated,
    );
  }
}

class SubjectDetail {
  const SubjectDetail({
    required this.courseCode,
    required this.location,
    required this.syllabus,
    required this.materials,
    this.grades,
  });

  final String courseCode;
  final SubjectLocation location;
  final Syllabus syllabus;
  final List<StudyMaterial> materials;
  final SimulatedGrades? grades;
}

/// Local habitual das disciplinas do DQ: o Departamento de Química, nas
/// coordenadas oficiais do DQ (-21.983747, -47.879879).
const dqMapsUrl = 'https://www.google.com/maps/search/?api=1&query=-21.983747%2C-47.879879';

/// Local habitual das disciplinas do DM: blocos de salas de aula AT1–AT10.
/// Sem coordenada inventada: o link é uma busca pelo nome no Google Maps.
const atMapsUrl = 'https://www.google.com/maps/search/?api=1&query=Salas+de+Aula+AT1+UFSCar+S%C3%A3o+Carlos';
const dmMapsUrl = 'https://www.google.com/maps/search/?api=1&query=Departamento+de+Matem%C3%A1tica+UFSCar+S%C3%A3o+Carlos';

Map<String, SubjectLocation> seedLocations() => {
  '07.107-2': const SubjectLocation(
    building: 'Departamento de Química (DQ)',
    room: 'Laboratórios de ensino do DQ',
    address: departmentAddress,
    mapsUrl: dqMapsUrl,
  ),
  '07.121-8': const SubjectLocation(
    building: 'Departamento de Química (DQ)',
    room: 'Salas de aula do DQ',
    address: departmentAddress,
    mapsUrl: dqMapsUrl,
  ),
  '07.232-0': const SubjectLocation(
    building: 'Departamento de Química (DQ)',
    room: 'Salas de aula do DQ',
    address: departmentAddress,
    mapsUrl: dqMapsUrl,
  ),
  '07.408-0': const SubjectLocation(
    building: 'Departamento de Química (DQ)',
    room: 'Laboratórios de ensino do DQ',
    address: departmentAddress,
    mapsUrl: dqMapsUrl,
  ),
  '08.920-6': const SubjectLocation(
    building: 'Salas de Aula AT (blocos AT1–AT10)',
    room: 'AT1 — Babilônia I',
    address: 'Campus São Carlos — Rodovia Washington Luís, km 235, São Carlos - SP',
    mapsUrl: atMapsUrl,
  ),
  '08.940-1': const SubjectLocation(
    building: 'Salas de Aula AT (blocos AT1–AT10)',
    room: 'AT2 — Babilônia II',
    address: 'Campus São Carlos — Rodovia Washington Luís, km 235, São Carlos - SP',
    mapsUrl: dmMapsUrl,
  ),
};

Map<String, Syllabus> seedSyllabi() => {
  '07.107-2': const Syllabus(
    text: 'Segurança de laboratório de Química Inorgânica. Elementos de não transição e seus compostos. Elementos de transição e seus compostos. Noções de Química Inorgânica Aplicada.',
    source: syllabusSource,
  ),
  '07.121-8': const Syllabus(
    text: 'Introdução. Elementos do grupo principal: ocorrência e obtenção; hidrogênio e seus compostos; metais alcalinos e alcalinos terrosos; química dos elementos dos grupos do boro, do carbono, do nitrogênio, do oxigênio e dos halogênios. Elementos de transição: ocorrência, obtenção e propriedades comuns; tendências dos estados de oxidação; lantanídeos e actinídeos. Gases nobres: ocorrência, obtenção e reatividade. Aplicações de compostos inorgânicos simples.',
    source: syllabusSource,
  ),
  '07.232-0': const Syllabus(
    text: 'Estrutura e ligações dos compostos de carbono. Estereoquímica. Entendendo reações orgânicas. Mecanismos das reações orgânicas.',
    source: syllabusSource,
  ),
  '07.408-0': const Syllabus(
    text: 'Noções de segurança em laboratório analítico. Análise qualitativa de cátions e ânions. Análise gravimétrica. Titulação ácido-base. Titulação com formação de precipitado. Titulação complexométrica. Titulação de óxido-redução.',
    source: syllabusSource,
  ),
  '08.920-6': const Syllabus(
    text: 'Curvas e superfícies. Funções reais de várias variáveis. Diferenciabilidade de funções de várias variáveis. Fórmula de Taylor. Máximos e mínimos. Multiplicadores de Lagrange. Derivação implícita e aplicações.',
    source: syllabusSource,
  ),
  '08.940-1': const Syllabus(
    text: 'Equações diferenciais de 1ª ordem. Equações diferenciais de 2ª ordem. Séries numéricas. Séries de potências. Noções sobre séries de Fourier. Soluções de equações diferenciais por séries de potências.',
    source: syllabusSource,
  ),
};

Map<String, List<StudyMaterial>> seedMaterials() => {
  '07.107-2': const [
    StudyMaterial(id: '07.107-2-mat-1', title: 'Roteiro: segurança no laboratório', kind: 'Roteiro', detail: 'EPIs, vidraria e procedimentos de emergência.'),
    StudyMaterial(id: '07.107-2-mat-2', title: 'Modelo de relatório de prática', kind: 'Material', detail: 'Estrutura do relatório: objetivo, procedimento, resultados e conclusão.'),
    StudyMaterial(id: '07.107-2-mat-3', title: 'Lista: descarte de resíduos', kind: 'Lista', detail: 'Separação e descarte correto dos resíduos gerados nas práticas.'),
  ],
  '07.121-8': const [
    StudyMaterial(id: '07.121-8-mat-1', title: 'Lista de exercícios: grupos principais', kind: 'Lista', detail: 'Ocorrência, obtenção e tendências dos grupos principais.'),
    StudyMaterial(id: '07.121-8-mat-2', title: 'Resumo: tabela periódica e tendências', kind: 'Resumo', detail: 'Raio atômico, energia de ionização e eletronegatividade.'),
    StudyMaterial(id: '07.121-8-mat-3', title: 'Atividade: ficha de elementos', kind: 'Atividade', detail: 'Preencha a ficha de um elemento sorteado com ocorrência e aplicações.'),
  ],
  '07.232-0': const [
    StudyMaterial(id: '07.232-0-mat-1', title: 'Lista: estereoquímica', kind: 'Lista', detail: 'Quiralidade, enantiômeros e projeções de Fischer.'),
    StudyMaterial(id: '07.232-0-mat-2', title: 'Flashcards: mecanismos', kind: 'Flashcards', detail: 'Substituição, eliminação e adição: reagentes e produtos.'),
    StudyMaterial(id: '07.232-0-mat-3', title: 'Resumo: ligações do carbono', kind: 'Resumo', detail: 'Hibridização, geometria molecular e polaridade.'),
  ],
  '07.408-0': const [
    StudyMaterial(id: '07.408-0-mat-1', title: 'Roteiro: titulação ácido-base', kind: 'Roteiro', detail: 'Preparo de soluções, indicadores e ponto de equivalência.'),
    StudyMaterial(id: '07.408-0-mat-2', title: 'Tabela: identificação de cátions', kind: 'Material', detail: 'Marcha analítica e reações características dos cátions.'),
    StudyMaterial(id: '07.408-0-mat-3', title: 'Modelo de relatório de prática', kind: 'Material', detail: 'Estrutura do relatório: objetivo, procedimento, resultados e conclusão.'),
  ],
  '08.920-6': const [
    StudyMaterial(id: '08.920-6-mat-1', title: 'Lista: máximos e mínimos / Lagrange', kind: 'Lista', detail: 'Pontos críticos e multiplicadores de Lagrange.'),
    StudyMaterial(id: '08.920-6-mat-2', title: 'Resumo: funções de várias variáveis', kind: 'Resumo', detail: 'Domínio, curvas de nível e derivadas parciais.'),
    StudyMaterial(id: '08.920-6-mat-3', title: 'Exercícios: derivação implícita', kind: 'Lista', detail: 'Aplicações de derivação implícita em superfícies.'),
  ],
  '08.940-1': const [
    StudyMaterial(id: '08.940-1-mat-1', title: 'Lista: EDOs de 1ª e 2ª ordem', kind: 'Lista', detail: 'Métodos de resolução e problemas de valor inicial.'),
    StudyMaterial(id: '08.940-1-mat-2', title: 'Tutorial: séries de potências', kind: 'Tutorial', detail: 'Convergência e expansão em série de funções.'),
    StudyMaterial(id: '08.940-1-mat-3', title: 'Atividade: modelagem com MAPLE', kind: 'Atividade', detail: 'Resolução de equações diferenciais com o software MAPLE.'),
  ],
};

List<SimulatedGrades> seedSimulatedGrades() => const [
  SimulatedGrades(
    courseCode: '07.121-8',
    assessments: [
      AssessmentScore(title: 'Prova 1', score: 7.5, dateLabel: '16/09/2026'),
      AssessmentScore(title: 'Prova 2', score: 8.0, dateLabel: '11/11/2026'),
      AssessmentScore(title: 'Trabalho', score: 8.5, dateLabel: '26/11/2026'),
    ],
  ),
  SimulatedGrades(
    courseCode: '07.107-2',
    assessments: [
      AssessmentScore(title: 'Relatório 1', score: 8.0),
      AssessmentScore(title: 'Relatório 2', score: 7.5),
      AssessmentScore(title: 'Relatório 3', score: 9.0),
      AssessmentScore(title: 'Relatório 4', score: 8.5),
    ],
  ),
  SimulatedGrades(
    courseCode: '07.232-0',
    assessments: [
      AssessmentScore(title: 'Prova 1', score: 6.5, dateLabel: '22/09/2026'),
      AssessmentScore(title: 'Prova 2', score: 7.0, dateLabel: '10/11/2026'),
      AssessmentScore(title: 'Lista de exercícios', score: 7.5),
    ],
  ),
  SimulatedGrades(
    courseCode: '07.408-0',
    assessments: [
      AssessmentScore(title: 'Relatório 1', score: 7.0),
      AssessmentScore(title: 'Relatório 2', score: 8.0),
      AssessmentScore(title: 'Relatório 3', score: 7.5),
      AssessmentScore(title: 'Relatório 4', score: 8.0),
      AssessmentScore(title: 'Avaliação prática', score: 8.5),
    ],
  ),
  SimulatedGrades(
    courseCode: '08.920-6',
    assessments: [
      AssessmentScore(title: 'Prova 1', score: 6.0, dateLabel: '25/09/2026'),
      AssessmentScore(title: 'Prova 2', score: 7.5, dateLabel: '13/11/2026'),
      AssessmentScore(title: 'Listas de exercícios', score: 8.0),
    ],
  ),
  SimulatedGrades(
    courseCode: '08.940-1',
    assessments: [
      AssessmentScore(title: 'Prova 1', score: 7.0, dateLabel: '29/09/2026'),
      AssessmentScore(title: 'Prova 2', score: 8.5, dateLabel: '17/11/2026'),
      AssessmentScore(title: 'Trabalho com MAPLE', score: 9.0),
    ],
  ),
];

/// Média parcial simulada do semestre (média das parciais das 6 matérias).
double semesterSimulatedAverage(List<SimulatedGrades> grades) {
  final partials = grades.where((item) => item.assessments.isNotEmpty).map((item) => item.partialAverage).toList();
  if (partials.isEmpty) return 0;
  return partials.fold<double>(0, (sum, value) => sum + value) / partials.length;
}

Map<String, SubjectDetail> seedSubjectDetails() {
  final locations = seedLocations();
  final syllabi = seedSyllabi();
  final materials = seedMaterials();
  final grades = {for (final item in seedSimulatedGrades()) item.courseCode: item};
  return {
    for (final unit in secondProfileUnits)
      unit.code: SubjectDetail(
        courseCode: unit.code,
        location: locations[unit.code]!,
        syllabus: syllabi[unit.code]!,
        materials: materials[unit.code] ?? const [],
        grades: grades[unit.code],
      ),
  };
}
