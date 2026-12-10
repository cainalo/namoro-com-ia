# UFSCar Planner

Aplicativo Flutter para organização da vida acadêmica, com versões Android e Web.

## Áreas do aplicativo

- **Início:** visão geral do percurso curricular, da agenda e da semana.
- **Agenda:** cadastro, edição, conclusão e exclusão de provas, trabalhos, leituras e tarefas, com calendário mensal dos prazos.
- **Disciplinas:** componentes curriculares, créditos, carga horária e pré-requisitos.
- **Horários:** grade semanal com os dias e horários reais das disciplinas do perfil 02, com edição de aulas e salas.
- **Notas e avaliações:** registro de avaliações por disciplina e cálculo das médias a partir das notas inseridas.
- **Progresso do semestre:** médias por disciplina, tarefas concluídas, carga do semestre e próximos prazos, tudo calculado a partir dos dados registrados.
- **Lembretes:** avisos locais no dia do prazo ou um dia antes, no horário escolhido para cada atividade (funcionam no aplicativo Android).
- **Central acadêmica:** atalhos internos para as áreas do aplicativo e dados de contato da coordenação.
- **Meu perfil:** identificação do estudante e contexto acadêmico, com exportação e importação dos dados (backup em JSON), escolha de campus, curso, grau e perfil curricular, e controle dos lembretes.

## Organização dos dados

O perfil, a agenda, os horários e as avaliações são persistidos no dispositivo por meio de `shared_preferences`. O backup em JSON (em **Meu perfil**) exporta e importa esses mesmos dados, e fica só com o usuário: o aplicativo não envia os dados para nenhum servidor. A navegação é responsiva: no celular, as quatro áreas principais ficam na barra inferior e as demais opções são agrupadas no menu **Mais**; em telas largas, todas ficam disponíveis na navegação lateral.

## Identidade visual

As cores do aplicativo são as do site oficial da UFSCar: azul-petróleo `#004666`, azul `#007BB3` e laranja `#FF6C29`, com vermelho `#C4183C` apenas em detalhes. A marca do aplicativo é tipográfica ("UFSCar Planner") nessas cores: o arquivo oficial da logo da universidade não é copiado para este aplicativo independente, e a homologação da identidade visual com a UFSCar segue como item do roadmap.

## Contexto curricular configurado

A configuração curricular inicial corresponde ao Bacharelado em Química — Campus São Carlos, 2º perfil curricular. O catálogo carregado no aplicativo é só esse: em **Meu perfil** é possível escolher outro campus, curso, grau e perfil curricular, mas outros cursos não têm disciplinas carregadas — a grade começa vazia e o estudante monta a própria grade. A estrutura de disciplinas está concentrada em `lib/academic_data.dart`, facilitando a inclusão de outros cursos, campi e perfis curriculares.

## Organização do código

- `lib/main.dart` — ponto de entrada do aplicativo.
- `lib/theme.dart` — cores da UFSCar e tema do aplicativo.
- `lib/academic_data.dart` — dados curriculares do curso.
- `lib/curriculum.dart` — configuração de campus, curso, grau e perfil curricular.
- `lib/progress.dart` — cálculo do progresso por disciplina e semestre.
- `lib/planner_data.dart` — modelo das atividades da agenda.
- `lib/planner_entries.dart` — modelos da grade semanal e das avaliações.
- `lib/format.dart` — formatação de datas, horas e disciplinas.
- `lib/services/backup.dart` — exportação e importação dos dados em JSON.
- `lib/services/reminders.dart` — lembretes locais das atividades da agenda.
- `lib/screens/student_home.dart` — tela principal e navegação.
- `lib/screens/calendar_screen.dart` — calendário mensal da agenda.
- `lib/screens/progress_screen.dart` — painel de progresso do semestre.
- `lib/widgets/` — cartões, diálogos e componentes compartilhados.

## Desenvolvimento

Requisitos: Flutter stable e Dart compatível com o SDK declarado em `pubspec.yaml`.

    flutter pub get
    dart analyze
    flutter test
    flutter run
    flutter build apk --release
    flutter build web --release

O workflow do GitHub Actions executa análise estática, testes e builds Web/Android na branch `main`.
