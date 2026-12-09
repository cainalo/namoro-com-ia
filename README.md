# UFSCar Planner

Aplicativo Flutter para organização da vida acadêmica, com versões Android e Web.

## Áreas do aplicativo

- **Início:** visão geral do percurso curricular, da agenda e da semana.
- **Agenda:** cadastro, edição, conclusão e exclusão de provas, trabalhos, leituras e tarefas.
- **Disciplinas:** componentes curriculares, créditos, carga horária e pré-requisitos.
- **Horários:** montagem e edição da grade semanal, com disciplina, dia, horário e sala.
- **Notas e avaliações:** registro de avaliações por disciplina e cálculo das médias a partir das notas inseridas.
- **Central acadêmica:** atalhos internos para as áreas do aplicativo e dados de contato da coordenação.
- **Meu perfil:** identificação do estudante e contexto acadêmico.

## Organização dos dados

O perfil, a agenda, os horários e as avaliações são persistidos no dispositivo por meio de `shared_preferences`. A navegação é responsiva: no celular, as quatro áreas principais ficam na barra inferior e as demais opções são agrupadas no menu **Mais**; em telas largas, todas ficam disponíveis na navegação lateral.

## Contexto curricular configurado

A configuração curricular inicial corresponde ao Bacharelado em Química — Campus São Carlos, 2º perfil curricular. A estrutura de disciplinas está concentrada em `lib/academic_data.dart`, facilitando a inclusão de outros cursos, campi e perfis curriculares.

## Desenvolvimento

Requisitos: Flutter stable e Dart compatível com o SDK declarado em `pubspec.yaml`.

    flutter pub get
    dart analyze
    flutter test
    flutter run
    flutter build apk --release
    flutter build web --release

O workflow do GitHub Actions executa análise estática, testes e builds Web/Android na branch `main`.
