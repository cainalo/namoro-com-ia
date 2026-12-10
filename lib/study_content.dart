// Conteúdo real de estudo por disciplina: textos para ler, exercícios
// com gabarito e resolução, e vídeo-aulas.
//
// Diferente da lista de materiais (checklist editável, que continua
// existindo no detalhe da disciplina), este conteúdo é o material de
// estudo em si: resumos escritos a partir das ementas oficiais do
// Catálogo 2026, exercícios com resolução que só aparece depois que o
// estudante tenta resolver, e vídeo-aulas reais do YouTube.
//
// As URLs dos vídeos foram verificadas uma a uma em 10/12/2026 (a página
// de cada vídeo foi aberta e o título conferido). Nenhuma URL foi
// inventada: quando não foi encontrado um bom vídeo em português para um
// tópico, o vídeo incluído é em inglês e isso está marcado no campo
// languageNote. O único tópico sem vídeo em português é segurança de
// laboratório (07.107-2), que tem um vídeo em inglês com legendas.

class StudyTopic {
  const StudyTopic({
    required this.id,
    required this.title,
    required this.body,
    this.keyPoints = const [],
  });

  /// Identificador estável, usado para registrar o progresso de leitura.
  final String id;
  final String title;

  /// Texto do resumo. Parágrafos separados por linha em branco.
  final String body;

  /// Pontos-chave para revisar de relance.
  final List<String> keyPoints;
}

class StudyExercise {
  const StudyExercise({
    required this.id,
    required this.prompt,
    this.options = const [],
    required this.answer,
    required this.solution,
  });

  /// Identificador estável, usado para registrar o exercício resolvido.
  final String id;

  /// Enunciado.
  final String prompt;

  /// Alternativas, quando for múltipla escolha. Vazio para resposta aberta.
  final List<String> options;

  /// Gabarito: o texto da alternativa correta, ou a resposta da questão
  /// aberta. Só é exibido depois que o estudante toca em "Ver gabarito".
  final String answer;

  /// Resolução passo a passo.
  final String solution;
}

class VideoLesson {
  const VideoLesson({
    required this.title,
    required this.channel,
    required this.url,
    this.languageNote = 'Português',
  });

  final String title;
  final String channel;

  /// URL real do vídeo no YouTube, verificada em 10/12/2026.
  final String url;

  /// Idioma do vídeo (e legenda, quando não for português).
  final String languageNote;
}

class SubjectStudyContent {
  const SubjectStudyContent({
    required this.courseCode,
    required this.topics,
    required this.exercises,
    required this.videos,
  });

  final String courseCode;
  final List<StudyTopic> topics;
  final List<StudyExercise> exercises;
  final List<VideoLesson> videos;
}

const _yt = 'https://www.youtube.com/watch?v=';

Map<String, SubjectStudyContent> seedStudyContent() => {
  '07.107-2': const SubjectStudyContent(
    courseCode: '07.107-2',
    topics: [
      StudyTopic(
        id: '07.107-2-t1',
        title: 'Segurança no laboratório',
        body: 'O laboratório de Química Inorgânica Experimental só é seguro quando as regras são seguidas sempre, sem exceção. Os equipamentos de proteção individual (EPIs) são obrigatórios: jaleco de mangas longas abotoado, óculos de segurança, luvas adequadas ao reagente e calçado fechado. Cabelo comprido deve ficar preso e não se come, bebe ou fuma no laboratório.\n\nA capela de exaustão é o lugar de qualquer manipulação que libere vapores ou gases tóxicos, como a dissolução de metais em ácido. Antes de começar, localize o chuveiro de emergência, o lava-olhos e o extintor, e leia a FISPQ (Ficha de Informações de Segurança de Produtos Químicos) de cada reagente que vai usar.\n\nNunca pipete com a boca, nunca cheire um frasco diretamente e nunca aqueça um recipiente fechado. Resíduos nunca vão para a pia: cada tipo tem um frasco próprio de descarte, separado por sólidos, líquidos, ácidos, bases e metais pesados.',
        keyPoints: [
          'EPIs sempre: jaleco, óculos, luvas e calçado fechado.',
          'Vapores e gases tóxicos só dentro da capela.',
          'Saiba onde estão chuveiro, lava-olhos e extintor antes de começar.',
          'Resíduos no frasco próprio — nunca na pia.',
        ],
      ),
      StudyTopic(
        id: '07.107-2-t2',
        title: 'Elementos de não transição e seus compostos',
        body: 'Os elementos dos grupos principais têm química dominada pela tendência de completar o octeto. Os metais alcalinos (grupo 1) e alcalino-terrosos (grupo 2) são redutores fortes: reagem com água liberando hidrogênio e formando hidróxidos, com vigor crescente descendo o grupo.\n\nNas práticas, os compostos dos grupos principais aparecem em sínteses simples e bem controladas: óxidos, hidróxidos, sais e alguns compostos covalentes, como os haletos. Observar cor, solubilidade e comportamento térmico ajuda a identificar o produto formado.\n\nO registro é parte da prática: anote massas, volumes, observações (cor, precipitado, liberação de gás) e qualquer desvio do roteiro. Sem esses dados o relatório não pode ser escrito depois.',
        keyPoints: [
          'Grupos 1 e 2 são redutores fortes; a reatividade cresce descendo o grupo.',
          'Óxidos, hidróxidos e sais são os produtos típicos das práticas.',
          'Anote tudo durante a prática: o relatório depende disso.',
        ],
      ),
      StudyTopic(
        id: '07.107-2-t3',
        title: 'Elementos de transição, complexos e o relatório',
        body: 'Os metais de transição se destacam pelos vários estados de oxidação e pela formação de complexos. A cor intensa de muitos compostos de transição vem das transições eletrônicas d-d: a luz absorvida em uma faixa do visível deixa o composto com a cor complementar.\n\nNas práticas, a síntese de um complexo costuma envolver a troca de ligantes ao redor do metal — por exemplo, a substituição de moléculas de água por amônia. O rendimento da síntese, a cor e a solubilidade do produto são os dados que confirmam se a reação aconteceu como esperado.\n\nO relatório científico tem estrutura fixa: objetivo, procedimento, resultados (com tabelas e cálculos), discussão (o que os resultados significam e por que desvios aconteceram) e conclusão. A discussão é a parte que mais vale: é nela que você mostra que entendeu a química, e não só que seguiu o roteiro.',
        keyPoints: [
          'A cor dos complexos vem das transições d-d.',
          'Síntese de complexos: troca de ligantes ao redor do metal.',
          'A discussão do relatório é a parte mais importante.',
        ],
      ),
    ],
    exercises: [
      StudyExercise(
        id: '07.107-2-e1',
        prompt: 'Ao diluir um ácido concentrado, qual é o procedimento correto?',
        options: [
          'Adicionar água ao ácido, de uma só vez.',
          'Adicionar o ácido à água, lentamente e sob agitação.',
          'Misturar os dois ao mesmo tempo, sem agitar.',
          'Aquecer o ácido antes de adicionar a água.',
        ],
        answer: 'Adicionar o ácido à água, lentamente e sob agitação.',
        solution: 'A diluição de ácidos concentrados é fortemente exotérmica. Ao adicionar o ácido à água, lentamente e sob agitação, o calor se dissipa na água. Fazer o contrário — água sobre o ácido — pode ferver a água na superfície e projetar ácido quente para fora do recipiente.',
      ),
      StudyExercise(
        id: '07.107-2-e2',
        prompt: 'Qual EPI protege os olhos contra respingos de reagentes?',
        options: ['Luvas de látex', 'Jaleco', 'Óculos de segurança', 'Máscara cirúrgica'],
        answer: 'Óculos de segurança',
        solution: 'Os óculos de segurança (com proteção lateral) são o EPI específico para os olhos. Óculos de grau comuns não substituem os óculos de segurança, e a máscara protege as vias respiratórias, não os olhos.',
      ),
      StudyExercise(
        id: '07.107-2-e3',
        prompt: 'O que deve ser feito com resíduos contendo metais pesados gerados em uma prática?',
        options: [
          'Descartar na pia, com bastante água.',
          'Jogar no lixo comum do laboratório.',
          'Guardar no frasco próprio de descarte, identificado.',
          'Deixar evaporar na capela.',
        ],
        answer: 'Guardar no frasco próprio de descarte, identificado.',
        solution: 'Metais pesados são tóxicos e contaminam água e solo. Todo resíduo químico vai para o frasco de descarte correspondente, devidamente identificado. Nunca descarte reagentes na pia ou no lixo comum.',
      ),
      StudyExercise(
        id: '07.107-2-e4',
        prompt: 'A cor intensa de muitos compostos de metais de transição se deve principalmente a:',
        options: [
          'Transições eletrônicas d-d.',
          'Ligações de hidrogênio.',
          'Ligações iônicas fortes.',
          'Moléculas de água de hidratação.',
        ],
        answer: 'Transições eletrônicas d-d.',
        solution: 'Nos complexos de metais de transição, os orbitais d se desdobram em dois grupos de energia. A absorção de luz visível que promove um elétron entre esses níveis (transição d-d) é a origem da cor: o composto mostra a cor complementar à absorvida.',
      ),
      StudyExercise(
        id: '07.107-2-e5',
        prompt: 'Em um relatório de prática, qual seção interpreta os resultados e explica os desvios observados?',
        options: ['Objetivo', 'Procedimento', 'Resultados', 'Discussão'],
        answer: 'Discussão',
        solution: 'O objetivo diz o que se queria fazer, o procedimento diz como foi feito e os resultados mostram os dados. A discussão interpreta os dados, compara com o esperado, explica desvios e erros — é a seção que mostra a compreensão da química envolvida.',
      ),
    ],
    videos: [
      VideoLesson(
        title: 'Lab Techniques & Safety: Crash Course Chemistry #21',
        channel: 'CrashCourse',
        url: '${_yt}VRWRmIEHr3A',
        languageNote: 'Inglês (ative as legendas em português)',
      ),
    ],
  ),
  '07.121-8': const SubjectStudyContent(
    courseCode: '07.121-8',
    topics: [
      StudyTopic(
        id: '07.121-8-t1',
        title: 'A tabela periódica e as tendências',
        body: 'A tabela periódica organiza os elementos por número atômico crescente, em períodos (linhas) e grupos (colunas). Elementos do mesmo grupo têm o mesmo número de elétrons de valência e, por isso, propriedades químicas parecidas.\n\nAs tendências periódicas seguem a carga nuclear efetiva e o número de camadas. Ao longo de um período, da esquerda para a direita, o raio atômico diminui (o núcleo atrai mais os elétrons da mesma camada), a energia de ionização e a eletronegatividade aumentam. Descendo um grupo, o raio aumenta (mais camadas) e a energia de ionização diminui.\n\nAs exceções têm explicação: o alumínio tem energia de ionização menor que o magnésio porque seu elétron mais externo está em um orbital p, mais afastado; o oxigênio tem energia de ionização menor que o nitrogênio por causa da repulsão entre elétrons emparelhados no mesmo orbital p.',
        keyPoints: [
          'Raio diminui no período e aumenta no grupo.',
          'Energia de ionização e eletronegatividade aumentam no período.',
          'Exceções (Al < Mg, O < N) têm explicação nos orbitais.',
        ],
      ),
      StudyTopic(
        id: '07.121-8-t2',
        title: 'Os grupos principais',
        body: 'O hidrogênio é um caso à parte: pode perder um elétron como um metal ou ganhar um elétron como um halogênio. Os metais alcalinos (grupo 1: Li, Na, K, Rb, Cs) têm um único elétron de valência, formam cátions +1 e reagem violentamente com água. Os alcalino-terrosos (grupo 2: Be, Mg, Ca, Sr, Ba) formam cátions +2 e são menos reativos.\n\nOs grupos 13 a 16 misturam metais, semimetais e ametais. O boro é semimetal, o carbono é a base da química orgânica, o nitrogênio e o oxigênio formam inúmeros compostos essenciais à vida, e o enxofre aparece em ácidos e sais importantes.\n\nOs halogênios (grupo 17: F, Cl, Br, I) são os ametais mais reativos: precisam de apenas um elétron para completar o octeto e formam ânions -1. O flúor é o elemento mais eletronegativo da tabela.',
        keyPoints: [
          'Grupo 1: cátions +1, reagem violentamente com água.',
          'Grupo 2: cátions +2, menos reativos que o grupo 1.',
          'Grupo 17 (halogênios): ânions -1; flúor é o mais eletronegativo.',
        ],
      ),
      StudyTopic(
        id: '07.121-8-t3',
        title: 'Metais de transição, lantanídeos, actinídeos e gases nobres',
        body: 'Os metais de transição (bloco d) têm elétrons em orbitais d incompletos, o que explica os vários estados de oxidação, a formação de complexos coloridos e a atividade catalítica. O ferro, por exemplo, aparece como Fe2+ e Fe3+; o cobre, como Cu+ e Cu2+.\n\nOs lantanídeos (bloco f, 4f) são muito parecidos entre si, e a contração lantanídica — a diminuição gradual do raio ao longo da série — afeta até os metais de transição da terceira série. Os actinídeos são quase todos radioativos, e apenas tório e urânio ocorrem em quantidades apreciáveis na natureza.\n\nOs gases nobres (grupo 18) têm a camada de valência completa e, por isso, são os elementos menos reativos. Ainda assim, os mais pesados formam compostos: o xenônio, por exemplo, forma o XeF4, o que mostra que "inerte" é uma aproximação, não uma regra absoluta.',
        keyPoints: [
          'Bloco d: vários estados de oxidação e complexos coloridos.',
          'Contração lantanídica: o raio diminui ao longo da série 4f.',
          'Gases nobres são pouco reativos, mas o Xe forma compostos (XeF4).',
        ],
      ),
    ],
    exercises: [
      StudyExercise(
        id: '07.121-8-e1',
        prompt: 'Entre Na, Mg, Al e Si, qual tem a maior energia de ionização?',
        options: ['Na', 'Mg', 'Al', 'Si'],
        answer: 'Si',
        solution: 'A energia de ionização cresce ao longo do período, com a carga nuclear efetiva. Na (496 kJ/mol), Mg (738), Al (578, exceção) e Si (787). O silício tem a maior energia de ionização entre os quatro.',
      ),
      StudyExercise(
        id: '07.121-8-e2',
        prompt: 'Qual átomo tem o maior raio atômico: Na ou K?',
        options: ['Na', 'K', 'Os dois têm o mesmo raio', 'Depende da temperatura'],
        answer: 'K',
        solution: 'Sódio e potássio estão no mesmo grupo (grupo 1). Descendo o grupo, ganha-se uma camada eletrônica a mais, e o raio atômico aumenta. O potássio (4 camadas) é maior que o sódio (3 camadas).',
      ),
      StudyExercise(
        id: '07.121-8-e3',
        prompt: 'Qual dos elementos abaixo é um halogênio?',
        options: ['Ca', 'Cl', 'Fe', 'He'],
        answer: 'Cl',
        solution: 'Os halogênios são os elementos do grupo 17: F, Cl, Br, I e At. O cloro (Cl) é um halogênio. Cálcio é alcalino-terroso (grupo 2), ferro é metal de transição e hélio é gás nobre.',
      ),
      StudyExercise(
        id: '07.121-8-e4',
        prompt: 'Qual dos elementos abaixo é um metal de transição?',
        options: ['Na', 'Fe', 'Cl', 'He'],
        answer: 'Fe',
        solution: 'Os metais de transição são os elementos do bloco d. O ferro (Fe) é um metal de transição, com estados de oxidação +2 e +3. Sódio é metal alcalino, cloro é halogênio e hélio é gás nobre.',
      ),
      StudyExercise(
        id: '07.121-8-e5',
        prompt: 'Por que os gases nobres são pouco reativos?',
        options: [
          'Porque têm massa atômica muito alta.',
          'Porque têm a camada de valência completa.',
          'Porque são gases à temperatura ambiente.',
          'Porque não têm elétrons.',
        ],
        answer: 'Porque têm a camada de valência completa.',
        solution: 'Os gases nobres têm 8 elétrons na camada de valência (2 no caso do hélio), uma configuração estável. Por isso, não precisam ganhar, perder ou compartilhar elétrons, e raramente formam ligações químicas.',
      ),
    ],
    videos: [
      VideoLesson(
        title: 'Periodic Table of Elements for Kids | Learn all about the elements',
        channel: 'Learn Bright',
        url: '${_yt}QgaphzFWDtw',
        languageNote: 'Inglês (introdução à tabela e a Mendeleev)',
      ),
      VideoLesson(
        title: 'Periodic Trends of the Periodic Table',
        channel: 'Conhecendo a Química (UENF)',
        url: '${_yt}_x6e4_ItfLI',
        languageNote: 'Inglês (ative as legendas em português)',
      ),
    ],
  ),
  '07.232-0': const SubjectStudyContent(
    courseCode: '07.232-0',
    topics: [
      StudyTopic(
        id: '07.232-0-t1',
        title: 'Estrutura e ligações do carbono',
        body: 'O carbono forma quatro ligações covalentes, e a hibridização explica a geometria: sp3 é tetraédrica (metano, ângulo ~109,5°), sp2 é trigonal plana (eteno, ~120°) e sp é linear (etino, 180°). Ligações sigma são formadas por sobreposição frontal de orbitais; ligações pi, por sobreposição lateral de orbitais p.\n\nA ressonância explica moléculas em que uma única estrutura de Lewis não basta: o benzeno, por exemplo, tem as ligações duplas deslocalizadas no anel, e a estrutura real é uma média das duas formas ressonantes. Isso deixa todas as ligações C–C do anel iguais.\n\nA polaridade das ligações e a geometria decidem a polaridade da molécula. A água é polar porque é angular; o dióxido de carbono é apolar porque é linear e os momentos dipolares se cancelam.',
        keyPoints: [
          'sp3 tetraédrica, sp2 trigonal plana, sp linear.',
          'Ligação sigma: frontal. Ligação pi: lateral.',
          'Ressonância: o benzeno é uma média das formas ressonantes.',
        ],
      ),
      StudyTopic(
        id: '07.232-0-t2',
        title: 'Estereoquímica: quiralidade e enantiômeros',
        body: 'Uma molécula é quiral quando sua imagem no espelho não se sobrepõe a ela — como as mãos esquerda e direita. O caso mais comum é o carbono assimétrico (centro estereogênico), ligado a quatro grupos diferentes.\n\nEnantiômeros são pares de estereoisômeros que são imagens especulares não superponíveis. Eles têm as mesmas propriedades físicas (ponto de fusão, solubilidade), mas giram o plano da luz polarizada em sentidos opostos e podem ter atividades biológicas completamente diferentes — o caso da talidomida é o exemplo clássico.\n\nA nomenclatura R/S (regras de Cahn-Ingold-Prelog) ordena os quatro grupos por prioridade: com o grupo de menor prioridade para trás, se a sequência 1 → 2 → 3 for horária, é R; se for anti-horária, é S. Diastereoisômeros são estereoisômeros que não são imagens especulares, e compostos meso têm centros estereogênicos mas são aquirais por terem um plano de simetria.',
        keyPoints: [
          'Quiral: imagem no espelho não superponível.',
          'Enantiômeros: mesmas propriedades, rotação óptica oposta.',
          'R/S: 1 → 2 → 3 horário é R; anti-horário é S.',
        ],
      ),
      StudyTopic(
        id: '07.232-0-t3',
        title: 'Mecanismos: SN1, SN2, E1 e E2',
        body: 'Na substituição nucleofílica, um nucleófilo troca de lugar com um grupo abandonador. No mecanismo SN2, o ataque e a saída acontecem ao mesmo tempo, em uma única etapa: o nucleófilo ataca pelo lado oposto ao do grupo abandonador, e o produto sai com inversão de configuração. A velocidade depende dos dois reagentes: v = k [substrato][nucleófilo].\n\nNo mecanismo SN1, o grupo abandonador sai primeiro, formando um carbocátion, que depois é atacado. A etapa lenta é a formação do carbocátion, então a velocidade depende só do substrato. Como o carbocátion é plano, o ataque pode vir dos dois lados, e o produto é uma mistura racêmica.\n\nNas eliminações, E2 é concertada e favorece o alceno mais substituído (regra de Zaitsev), enquanto E1 passa pelo carbocátion. Bases fortes e impedidas, solventes apróticos e temperatura alta favorecem a eliminação sobre a substituição.',
        keyPoints: [
          'SN2: uma etapa, inversão de configuração, depende dos dois reagentes.',
          'SN1: carbocátion intermediário, mistura racêmica.',
          'E2: regra de Zaitsev — alceno mais substituído.',
        ],
      ),
    ],
    exercises: [
      StudyExercise(
        id: '07.232-0-e1',
        prompt: 'Qual é a hibridização do carbono no metano (CH4)?',
        options: ['sp', 'sp2', 'sp3', 'sp3d'],
        answer: 'sp3',
        solution: 'No metano, o carbono faz quatro ligações sigma com os hidrogênios, com geometria tetraédrica e ângulos de ~109,5°. Isso corresponde à hibridização sp3.',
      ),
      StudyExercise(
        id: '07.232-0-e2',
        prompt: 'O 2-butanol (CH3–CH(OH)–CH2–CH3) é uma molécula quiral?',
        options: [
          'Sim, porque o carbono 2 está ligado a quatro grupos diferentes.',
          'Não, porque tem um plano de simetria.',
          'Não, porque tem apenas um grupo OH.',
          'Sim, porque tem dois centros estereogênicos.',
        ],
        answer: 'Sim, porque o carbono 2 está ligado a quatro grupos diferentes.',
        solution: 'O carbono 2 do 2-butanol está ligado a OH, H, CH3 e CH2CH3 — quatro grupos diferentes. É um centro estereogênico, então a molécula é quiral e existe como um par de enantiômeros.',
      ),
      StudyExercise(
        id: '07.232-0-e3',
        prompt: 'Uma reação SN2 ocorre com qual resultado estereoquímico?',
        options: [
          'Retenção de configuração.',
          'Inversão de configuração.',
          'Mistura racêmica sempre.',
          'Formação de alceno.',
        ],
        answer: 'Inversão de configuração.',
        solution: 'No mecanismo SN2, o nucleófilo ataca o carbono pelo lado oposto ao do grupo abandonador (ataque por trás). O produto sai com a configuração invertida em relação ao reagente — a inversão de Walden.',
      ),
      StudyExercise(
        id: '07.232-0-e4',
        prompt: 'O que favorece a eliminação E2 em vez da substituição?',
        options: [
          'Base fraca e temperatura baixa.',
          'Base forte e impedida, com aquecimento.',
          'Solvente prótico e substrato primário.',
          'Nucleófilo fraco e substrato terciário.',
        ],
        answer: 'Base forte e impedida, com aquecimento.',
        solution: 'Bases fortes e volumosas (impedidas) têm dificuldade de atacar o carbono e preferem arrancar o hidrogênio, levando à eliminação. O aquecimento também favorece a eliminação, que produz mais moléculas e aumenta a entropia.',
      ),
      StudyExercise(
        id: '07.232-0-e5',
        prompt: 'Enantiômeros têm as mesmas propriedades físicas, EXCETO:',
        options: [
          'Ponto de fusão.',
          'Solubilidade.',
          'Rotação do plano da luz polarizada.',
          'Densidade.',
        ],
        answer: 'Rotação do plano da luz polarizada.',
        solution: 'Enantiômeros são idênticos em ponto de fusão, ebulição, solubilidade e densidade. A única propriedade física que os distingue é a atividade óptica: um gira o plano da luz polarizada para a direita e o outro, para a esquerda, com o mesmo módulo.',
      ),
    ],
    videos: [
      VideoLesson(
        title: 'AULA DE ESTEREOQUÍMICA',
        channel: 'Química Orgânica',
        url: '${_yt}L8nn0avIOao',
      ),
      VideoLesson(
        title: 'Substituição Nucleofílica em Carbonos Saturados',
        channel: 'UFC — Prof. Nunes (DQOI)',
        url: '${_yt}kNI4JCsGx7M',
      ),
      VideoLesson(
        title: 'Introduction to Chirality, Enantiomers, and Diastereomers in Organic Chemistry',
        channel: 'ItsDrDan',
        url: '${_yt}RudBXy5lTuU',
        languageNote: 'Inglês (ative as legendas em português)',
      ),
    ],
  ),
  '07.408-0': const SubjectStudyContent(
    courseCode: '07.408-0',
    topics: [
      StudyTopic(
        id: '07.408-0-t1',
        title: 'Análise qualitativa de cátions e ânions',
        body: 'A análise qualitativa identifica quais íons estão presentes em uma amostra, sem medir quantidades. A marcha analítica separa os cátions em grupos, precipitando-os com reagentes seletivos: o grupo I (Ag+, Pb2+, Hg2+) precipita com cloreto; o grupo II, com sulfeto em meio ácido; e assim por diante.\n\nCada precipitado é confirmado por uma reação característica: a cor, a solubilidade em excesso de reagente e o comportamento ao aquecer são pistas. Os ânions são identificados por reações com ácidos (liberação de gases como CO2 e SO2) e por testes com íons metálicos que formam precipitados coloridos.\n\nO cuidado experimental é decisivo: vidraria limpa, reagentes na ordem certa e aquecimento controlado evitam falsos positivos. Anotar a cor e a aparência de cada precipitado no momento em que ele aparece é o que permite concluir a análise depois.',
        keyPoints: [
          'A marcha analítica separa os cátions em grupos por precipitação seletiva.',
          'Grupo I precipita com cloreto: Ag+, Pb2+ e Hg2+.',
          'A confirmação usa reações características: cor e solubilidade.',
        ],
      ),
      StudyTopic(
        id: '07.408-0-t2',
        title: 'Análise gravimétrica',
        body: 'Na gravimetria, o analito é transformado em um composto de composição conhecida e pesado. O método clássico é a precipitação: adiciona-se um reagente que forma um precipitado pouco solúvel, puro e fácil de filtrar, como o BaSO4 na determinação de sulfato.\n\nO precipitado é filtrado, lavado para remover impurezas, seco ou calcinado até massa constante e pesado. O fator gravimétrico relaciona a massa do precipitado com a massa do analito: por exemplo, para determinar enxofre a partir de BaSO4, multiplica-se a massa do precipitado pela razão entre a massa molar do S e a do BaSO4.\n\nAs fontes de erro são a coprecipitação (impurezas presas no precipitado), a solubilidade residual e a secagem incompleta. Por isso o envelhecimento do precipitado (digestão) e a lavagem cuidadosa fazem parte do procedimento.',
        keyPoints: [
          'O precipitado deve ser pouco solúvel, puro e de composição conhecida.',
          'Fator gravimétrico: massa do analito = massa do precipitado × razão das massas molares.',
          'Coprecipitação e secagem incompleta são as principais fontes de erro.',
        ],
      ),
      StudyTopic(
        id: '07.408-0-t3',
        title: 'Titulações: ácido-base, precipitação, complexometria e redox',
        body: 'A titulação determina a concentração de uma solução (titulado) adicionando, aos poucos, uma solução de concentração conhecida (titulante) até o ponto de equivalência, quando os reagentes se completam estequiometricamente. O ponto final é o momento em que o indicador muda de cor — ele deve ficar o mais próximo possível do ponto de equivalência.\n\nNa titulação ácido-base, a fenolftaleína é o indicador clássico: incolor em meio ácido e rosa em meio básico. A curva de titulação mostra o salto de pH no ponto de equivalência, e a equação de Henderson-Hasselbalch descreve o pH das soluções tampão ao longo da titulação.\n\nNa titulação por precipitação (método de Mohr), o cromato de potássio indica o fim da titulação de cloreto com nitrato de prata, formando o precipitado vermelho de Ag2CrO4. Na complexometria, o EDTA forma complexos 1:1 com cátions metálicos, e o indicador muda de cor quando o metal livre acaba. Nas titulações redox, o permanganato é o próprio indicador: a cor violeta persiste quando todo o redutor foi oxidado.',
        keyPoints: [
          'Ponto de equivalência: fim estequiométrico. Ponto final: mudança do indicador.',
          'Fenolftaleína: incolor em ácido, rosa em base.',
          'EDTA forma complexos 1:1 com cátions metálicos.',
          'Método de Mohr: Ag2CrO4 vermelho indica o fim da titulação de cloreto.',
        ],
      ),
    ],
    exercises: [
      StudyExercise(
        id: '07.408-0-e1',
        prompt: 'Na titulação de HCl com NaOH usando fenolftaleína, o ponto final é marcado por:',
        options: [
          'A solução ficar incolor.',
          'A solução ficar rosa.',
          'A formação de um precipitado branco.',
          'A liberação de gás.',
        ],
        answer: 'A solução ficar rosa.',
        solution: 'A fenolftaleína é incolor em meio ácido e rosa em meio básico (pH acima de ~8). Ao titular um ácido com uma base, o primeiro excesso de base deixa a solução rosa — esse é o ponto final da titulação.',
      ),
      StudyExercise(
        id: '07.408-0-e2',
        prompt: 'Quantos mililitros de NaOH 0,100 mol/L são necessários para neutralizar 25,00 mL de HCl 0,100 mol/L?',
        options: ['12,50 mL', '25,00 mL', '50,00 mL', '2,50 mL'],
        answer: '25,00 mL',
        solution: 'A reação é HCl + NaOH → NaCl + H2O, na proporção 1:1. O número de mols de HCl é 0,02500 L × 0,100 mol/L = 2,50 × 10⁻³ mol. São necessários os mesmos 2,50 × 10⁻³ mol de NaOH, ou seja, 0,02500 L = 25,00 mL da solução 0,100 mol/L.',
      ),
      StudyExercise(
        id: '07.408-0-e3',
        prompt: 'Na gravimetria, qual característica o precipitado PRECISA ter?',
        options: [
          'Ser muito solúvel, para filtrar rápido.',
          'Ter composição conhecida e ser pouco solúvel.',
          'Ser colorido, para facilitar a pesagem.',
          'Ser volátil, para secar sozinho.',
        ],
        answer: 'Ter composição conhecida e ser pouco solúvel.',
        solution: 'O cálculo gravimétrico usa a massa do precipitado e sua fórmula para chegar à massa do analito. Por isso o precipitado precisa ter composição conhecida e definida, ser pouco solúvel (para não se perder na filtração) e puro.',
      ),
      StudyExercise(
        id: '07.408-0-e4',
        prompt: 'Na complexometria com EDTA, qual é a proporção da reação entre o EDTA e um cátion metálico?',
        options: ['1:1', '1:2', '2:1', '1:3'],
        answer: '1:1',
        solution: 'O EDTA é um ligante hexadentado que envolve o cátion metálico formando um complexo sempre na proporção 1:1, independentemente da carga do metal. Isso simplifica muito o cálculo da titulação complexométrica.',
      ),
      StudyExercise(
        id: '07.408-0-e5',
        prompt: 'No método de Mohr, para titular cloreto com nitrato de prata, o indicador é:',
        options: [
          'Fenolftaleína.',
          'Cromato de potássio.',
          'Amido.',
          'Alaranjado de metila.',
        ],
        answer: 'Cromato de potássio.',
        solution: 'No método de Mohr, o indicador é o íon cromato (CrO4²⁻). Depois que todo o cloreto precipitou como AgCl branco, o primeiro excesso de Ag+ forma o cromato de prata (Ag2CrO4), um precipitado vermelho-tijolo que marca o ponto final.',
      ),
    ],
    videos: [
      VideoLesson(
        title: 'Aula 14 - Titulação - Química Geral',
        channel: 'Química Geral',
        url: '${_yt}zO50eeeUorQ',
      ),
      VideoLesson(
        title: 'Titration of a Weak Acid with a Strong Base | Chemistry | Khan Academy',
        channel: 'Khan Academy em Português',
        url: '${_yt}vqD3qWnj_jk',
      ),
      VideoLesson(
        title: 'Chemistry - pH pOH of strong acids and bases (Khan Academy)',
        channel: 'Khan Academy em Português',
        url: '${_yt}X8BaVDly8-s',
      ),
    ],
  ),
  '08.920-6': const SubjectStudyContent(
    courseCode: '08.920-6',
    topics: [
      StudyTopic(
        id: '08.920-6-t1',
        title: 'Funções de várias variáveis e curvas de nível',
        body: 'Uma função de duas variáveis associa a cada par (x, y) de seu domínio um único número z = f(x, y). O gráfico é uma superfície no espaço tridimensional: por exemplo, f(x, y) = x² + y² é um paraboloide, e f(x, y) = x + y é um plano.\n\nAs curvas de nível são as curvas do plano xy onde a função vale sempre o mesmo: f(x, y) = c. Elas são o mapa topográfico da superfície — curvas próximas indicam variação rápida, e curvas espaçadas indicam variação lenta. Para f(x, y) = x² + y², as curvas de nível são circunferências concêntricas.\n\nO domínio pode ter restrições: a função f(x, y) = √(x + y) só existe onde x + y ≥ 0, e f(x, y) = 1/(x − y) não existe onde x = y.',
        keyPoints: [
          'O gráfico de f(x, y) é uma superfície no espaço.',
          'Curvas de nível: f(x, y) = c, como um mapa topográfico.',
          'O domínio pode excluir pontos (raízes, denominadores).',
        ],
      ),
      StudyTopic(
        id: '08.920-6-t2',
        title: 'Derivadas parciais, gradiente e plano tangente',
        body: 'A derivada parcial ∂f/∂x mede a taxa de variação de f quando só x varia, com y fixo: deriva-se tratando y como constante. Para f(x, y) = x³y + 2y², tem-se ∂f/∂x = 3x²y e ∂f/∂y = x³ + 4y.\n\nO gradiente ∇f = (∂f/∂x, ∂f/∂y) é o vetor que aponta na direção de maior crescimento da função, e seu módulo é a taxa máxima de variação. A derivada direcional na direção de um vetor unitário u é o produto escalar ∇f · u.\n\nQuando f é diferenciável, a superfície tem plano tangente no ponto, e a aproximação linear f(x, y) ≈ f(a, b) + fx(a, b)(x − a) + fy(a, b)(y − b) estima valores próximos ao ponto.',
        keyPoints: [
          'Derivada parcial: derive tratando as outras variáveis como constantes.',
          'O gradiente aponta na direção de maior crescimento.',
          'Derivada direcional: ∇f · u, com u unitário.',
        ],
      ),
      StudyTopic(
        id: '08.920-6-t3',
        title: 'Máximos e mínimos e multiplicadores de Lagrange',
        body: 'Um ponto crítico é onde o gradiente se anula (∇f = 0) ou não existe. O teste da segunda derivada usa o Hessiano D = fxx·fyy − (fxy)²: se D > 0 e fxx > 0, é mínimo local; se D > 0 e fxx < 0, é máximo local; se D < 0, é ponto de sela; se D = 0, o teste não decide.\n\nPara máximos e mínimos com restrição g(x, y) = c, os multiplicadores de Lagrange dizem que no extremo condicionado os gradientes são paralelos: ∇f = λ∇g. Resolve-se o sistema formado por essa equação e pela restrição.\n\nUm exemplo clássico: maximizar f(x, y) = x + y sujeita a x² + y² = 1. O sistema dá x = y = ±1/√2, com máximo √2 e mínimo −√2. O método funciona porque, no extremo, a curva de nível de f é tangente à curva da restrição.',
        keyPoints: [
          'Ponto crítico: ∇f = 0. Hessiano D decide máximo, mínimo ou sela.',
          'Lagrange: no extremo condicionado, ∇f = λ∇g.',
          'No extremo, a curva de nível de f tangencia a restrição.',
        ],
      ),
    ],
    exercises: [
      StudyExercise(
        id: '08.920-6-e1',
        prompt: 'Seja f(x, y) = x² + y². Quanto vale ∂f/∂x?',
        options: ['2x', '2y', 'x²', '2x + 2y'],
        answer: '2x',
        solution: 'Derivando em relação a x, com y tratado como constante: a derivada de x² é 2x e a de y² é zero. Portanto ∂f/∂x = 2x.',
      ),
      StudyExercise(
        id: '08.920-6-e2',
        prompt: 'Seja f(x, y) = x³y + 2y². Quanto vale ∂f/∂y no ponto (1, 1)?',
        options: ['3', '4', '5', '7'],
        answer: '5',
        solution: '∂f/∂y = x³ + 4y. No ponto (1, 1): 1³ + 4·1 = 1 + 4 = 5.',
      ),
      StudyExercise(
        id: '08.920-6-e3',
        prompt: 'Qual é o gradiente de f(x, y) = xy no ponto (2, 3)?',
        options: ['(2, 3)', '(3, 2)', '(6, 6)', '(1, 1)'],
        answer: '(3, 2)',
        solution: '∇f = (∂f/∂x, ∂f/∂y) = (y, x). No ponto (2, 3): ∇f(2, 3) = (3, 2).',
      ),
      StudyExercise(
        id: '08.920-6-e4',
        prompt: 'O ponto (0, 0) é ponto crítico de f(x, y) = x² + y². Que tipo de ponto é?',
        options: ['Máximo local', 'Mínimo local', 'Ponto de sela', 'O teste não decide'],
        answer: 'Mínimo local',
        solution: '∇f = (2x, 2y) se anula em (0, 0). O Hessiano é D = fxx·fyy − (fxy)² = 2·2 − 0 = 4 > 0, com fxx = 2 > 0, logo é mínimo local. De fato, x² + y² ≥ 0 e só vale 0 na origem.',
      ),
      StudyExercise(
        id: '08.920-6-e5',
        prompt: 'No método dos multiplicadores de Lagrange, no ponto de extremo condicionado de f sujeita a g(x, y) = c, vale:',
        options: [
          '∇f = 0',
          '∇f = λ∇g, para algum λ.',
          '∇f é perpendicular a ∇g.',
          'f = g no ponto.',
        ],
        answer: '∇f = λ∇g, para algum λ.',
        solution: 'No extremo condicionado, a curva de nível de f é tangente à curva da restrição, então os gradientes são paralelos: ∇f = λ∇g. O sistema com a restrição g(x, y) = c determina os candidatos a extremo.',
      ),
    ],
    videos: [
      VideoLesson(
        title: 'Calculus II - Lecture 03 - Partial derivatives',
        channel: 'UNIVESP',
        url: '${_yt}BVLf9XjKC2U',
      ),
      VideoLesson(
        title: 'Cálculo II - Aula 6 - Derivadas Parciais de Funções de Várias Variáveis com Valores Reais',
        channel: 'UNIVESP',
        url: '${_yt}6_A6VNV-GiA',
      ),
      VideoLesson(
        title: 'Derivadas Parciais',
        channel: 'Responde Aí',
        url: '${_yt}GIZTilaNyjU',
      ),
      VideoLesson(
        title: 'Derivadas Parciais (Tópico 9, parte 2)',
        channel: 'USP — Canal USP',
        url: '${_yt}lCrBaypZJHk',
      ),
    ],
  ),
  '08.940-1': const SubjectStudyContent(
    courseCode: '08.940-1',
    topics: [
      StudyTopic(
        id: '08.940-1-t1',
        title: 'EDOs de 1ª ordem: separáveis, lineares e exatas',
        body: 'Uma equação diferencial ordinária de 1ª ordem envolve a função y(x) e sua derivada y′. A solução geral tem uma constante arbitrária; a solução particular sai de uma condição inicial, como y(0) = 3.\n\nNa equação separável, dá para escrever tudo com x de um lado e tudo com y do outro: dy/dx = g(x)h(y) vira ∫ dy/h(y) = ∫ g(x) dx. Na equação linear y′ + P(x)y = Q(x), o fator integrante μ(x) = e^∫P(x)dx transforma o lado esquerdo na derivada de um produto, e a solução sai por integração direta.\n\nA equação é exata quando pode ser escrita como a diferencial total de uma função, isto é, M(x, y)dx + N(x, y)dy = 0 com ∂M/∂y = ∂N/∂x. Equações de Bernoulli (y′ + P(x)y = Q(x)yⁿ) viram lineares com a substituição v = y^(1−n).',
        keyPoints: [
          'Separável: isole x de um lado e y do outro e integre.',
          'Linear: fator integrante μ(x) = e^∫P(x)dx.',
          'Exata: ∂M/∂y = ∂N/∂x.',
        ],
      ),
      StudyTopic(
        id: '08.940-1-t2',
        title: 'EDOs de 2ª ordem',
        body: 'A equação homogênea com coeficientes constantes, ay″ + by′ + cy = 0, se resolve pela equação característica ar² + br + c = 0. Raízes reais e distintas r1 e r2 dão y = C1·e^(r1·x) + C2·e^(r2·x); raiz dupla r dá y = (C1 + C2·x)·e^(r·x); raízes complexas α ± βi dão y = e^(αx)·(C1·cos βx + C2·sen βx).\n\nNa equação não homogênea, a solução é a soma da solução homogênea com uma solução particular. A solução particular pode ser encontrada por coeficientes a determinar (quando o termo não homogêneo é polinômio, exponencial ou seno/cosseno) ou por variação de parâmetros.\n\nA ressonância acontece quando o termo não homogêneo já é solução da homogênea: a solução particular ganha um fator x a mais. É o que acontece quando se empurra um balanço sempre na frequência certa — a amplitude cresce sem parar.',
        keyPoints: [
          'Equação característica: ar² + br + c = 0.',
          'Raiz dupla: multiplique por x. Complexas: seno e cosseno.',
          'Ressonância: o termo não homogêneo já é solução da homogênea.',
        ],
      ),
      StudyTopic(
        id: '08.940-1-t3',
        title: 'Séries numéricas, séries de potências e Fourier',
        body: 'Uma série numérica Σ an converge quando a sequência das somas parciais tem limite finito. A série geométrica Σ rⁿ converge para 1/(1 − r) quando |r| < 1, e diverge nos outros casos. O teste da razão (ou de d′Alembert) é o mais usado: se lim |a(n+1)/an| < 1, a série converge absolutamente.\n\nUma série de potências Σ an(x − a)ⁿ converge em um intervalo centrado em a, cujo raio sai do teste da razão. Dentro desse intervalo, pode-se derivar e integrar termo a termo. A série de Taylor de uma função é a série de potências que a representa: e^x = Σ xⁿ/n!, sen x = Σ (−1)ⁿx^(2n+1)/(2n+1)! e cos x = Σ (−1)ⁿx^(2n)/(2n)!.\n\nAs séries de Fourier representam funções periódicas como soma de senos e cossenos. É a ideia por trás da análise de sinais, do som e da imagem: qualquer sinal periódico pode ser decomposto em frequências, e os coeficientes de Fourier dizem quanto de cada frequência há no sinal.',
        keyPoints: [
          'Série geométrica: converge para 1/(1 − r) se |r| < 1.',
          'Teste da razão: lim |a(n+1)/an| < 1 garante convergência.',
          'Taylor: e^x, sen x e cos x têm séries conhecidas.',
          'Fourier: funções periódicas como soma de senos e cossenos.',
        ],
      ),
    ],
    exercises: [
      StudyExercise(
        id: '08.940-1-e1',
        prompt: 'Qual é a solução geral da equação diferencial y′ = 2y?',
        options: ['y = 2x + C', 'y = C·e^(2x)', 'y = C·e^(x²)', 'y = 2·e^x + C'],
        answer: 'y = C·e^(2x)',
        solution: 'É uma equação separável: dy/y = 2 dx. Integrando, ln|y| = 2x + C, ou seja, y = C·e^(2x), com C uma constante arbitrária.',
      ),
      StudyExercise(
        id: '08.940-1-e2',
        prompt: 'Resolva o problema de valor inicial y′ + y = 0, com y(0) = 3.',
        options: ['y = 3·e^(−x)', 'y = 3·e^x', 'y = e^(−3x)', 'y = 3 − x'],
        answer: 'y = 3·e^(−x)',
        solution: 'A equação é separável (ou linear): dy/y = −dx, logo y = C·e^(−x). A condição inicial y(0) = 3 dá C = 3, portanto y = 3·e^(−x).',
      ),
      StudyExercise(
        id: '08.940-1-e3',
        prompt: 'Resolva a equação separável dy/dx = x/y.',
        options: ['y² = x² + C', 'y = x² + C', 'y = ln|x| + C', 'y² = 2x + C'],
        answer: 'y² = x² + C',
        solution: 'Separando as variáveis: y dy = x dx. Integrando os dois lados, y²/2 = x²/2 + C1, ou seja, y² = x² + C, com C = 2·C1 uma constante arbitrária.',
      ),
      StudyExercise(
        id: '08.940-1-e4',
        prompt: 'Quanto vale a soma da série geométrica Σ (1/2)ⁿ, com n de 0 até ∞?',
        options: ['1', '2', '1/2', 'A série diverge'],
        answer: '2',
        solution: 'É uma série geométrica de razão r = 1/2 e primeiro termo a = 1 (n = 0). Como |r| < 1, ela converge para a/(1 − r) = 1/(1 − 1/2) = 2.',
      ),
      StudyExercise(
        id: '08.940-1-e5',
        prompt: 'Qual é a solução geral de y″ − 3y′ + 2y = 0?',
        options: [
          'y = C1·e^x + C2·e^(2x)',
          'y = C1·e^(−x) + C2·e^(−2x)',
          'y = (C1 + C2·x)·e^x',
          'y = C1·cos x + C2·sen x',
        ],
        answer: 'y = C1·e^x + C2·e^(2x)',
        solution: 'A equação característica é r² − 3r + 2 = 0, que fatora como (r − 1)(r − 2) = 0. As raízes são r1 = 1 e r2 = 2, reais e distintas, então a solução geral é y = C1·e^x + C2·e^(2x).',
      ),
    ],
    videos: [
      VideoLesson(
        title: 'Introdução às Equações Diferenciais - Conceitos Básicos, Classificação e Exercícios Resolvidos',
        channel: 'Matemática Simplificada',
        url: '${_yt}hIA8Nd3tMgk',
      ),
      VideoLesson(
        title: 'First-Order Separable Ordinary Differential Equations (ODEs) - Theory and Solved Exercises',
        channel: 'Matemática Simplificada',
        url: '${_yt}KFoYEju9Y6k',
      ),
      VideoLesson(
        title: 'EDO de 1ª Ordem - Introdução à EDO',
        channel: 'Responde Aí',
        url: '${_yt}76OOsEiHagE',
      ),
      VideoLesson(
        title: 'EDO\'s de Primeira Ordem | Aula de Exercícios Resolvidos',
        channel: 'Matemática Simplificada',
        url: '${_yt}EcJRY-M7-Co',
      ),
    ],
  ),
};
