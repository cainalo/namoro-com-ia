# UFSCar Planner

Aplicativo Flutter para organizar a rotina universitária de estudantes da Universidade Federal de São Carlos, com versões Android e Web.

## Funcionalidades atuais

- **Visão geral:** resumo do percurso acadêmico e atalhos para serviços oficiais.
- **Planejador:** cadastro, edição, conclusão e exclusão de provas, trabalhos, leituras e tarefas; prazo com data e hora; associação opcional a uma disciplina.
- **Disciplinas:** consulta a componentes e pré-requisitos do perfil curricular demonstrativo.
- **Horários:** visualização de uma grade semanal de referência.
- **Notas:** área demonstrativa para visualizar o formato de um boletim.
- **Documentos:** atalhos para SIGA, matriz curricular, catálogo e calendário acadêmico.
- **Perfil:** identificação local no dispositivo.

## Armazenamento e limites

As atividades do Planejador e os dados do perfil são armazenados localmente no aparelho usando shared_preferences. Ainda não existe sincronização entre dispositivos, conta própria do aplicativo ou integração técnica com o SIGA.

O app não deve solicitar nem armazenar a senha institucional. A autenticação e a consulta de registros oficiais devem acontecer nos ambientes da UFSCar. Uma integração de dados individuais depende de autorização institucional e documentação técnica.

## Conteúdo demonstrativo

A versão atual usa como exemplo o Bacharelado em Química — Campus São Carlos, perfil curricular 02. A grade semanal, as salas e os valores de notas/frequência são ilustrativos; não representam matrícula, turmas, boletim ou histórico reais. O curso de exemplo precisará ser substituído por seleção de curso e perfil curricular antes de uma distribuição ampla para estudantes de toda a Universidade.

## Fontes oficiais

- [Curso de Química — ProGrad](https://www.prograd.ufscar.br/pt-br/cursos/cursos-oferecidos/quimica/sao-carlos)
- [Projeto Pedagógico do Bacharelado em Química — ProGrad](https://www.prograd.ufscar.br/pt-br/assets/arquivos/cursos/cursos-oferecidos/quimica/quimica-bacharelado-sao-carlos-projeto-pedagogico.pdf/@@download/file/Qu%C3%ADmica%20Bacharelado%20S%C3%A3o%20Carlos%20Projeto%20Pedag%C3%B3gico.pdf)
- [Matriz curricular — ProGrad](https://www.prograd.ufscar.br/pt-br/assets/arquivos/cursos/cursos-oferecidos/quimica/Quimica%20Sao%20Carlos%20Bacharelado%20Matriz%20Curricular.pdf)
- [Calendário acadêmico 2026 — ProGrad](https://www.prograd.ufscar.br/pt-br/assets/arquivos/estudantes/calendarios/2026/academicos/calendario-2026-cursos-semestrais.pdf/@@download/file/Calend%C3%A1rio%202026%20-%20Cursos%20Semestrais.pdf)
- [SIGA](https://sistemas.ufscar.br/siga)
- [Identidade visual UFSCar — CCS](https://www.ccs.ufscar.br/)

## Desenvolvimento

Requisitos: Flutter stable e Dart compatível com o SDK declarado no pubspec.yaml.

    flutter pub get
    dart analyze
    flutter test
    flutter run
    flutter build apk --release
    flutter build web --release

O workflow do GitHub Actions executa análise estática, testes e builds Web/Android na branch main.
