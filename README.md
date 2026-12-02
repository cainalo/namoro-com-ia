# UFSCar Vida Acadêmica

Aplicativo Flutter de apoio à vida acadêmica na Universidade Federal de São Carlos.

## Perfil demonstrativo configurado

- Curso: Bacharelado em Química — Campus São Carlos.
- Perfil curricular: segundo perfil.
- Modalidade: presencial e integral.
- Grade semanal sugerida: 24 horas/aula, distribuídas nos horários informados pelo estudante.
- Aulas práticas experimentais organizadas em dois blocos consecutivos de duas horas.
- Os demais períodos informados aparecem como horários livres.

**Aviso:** a grade semanal é uma simulação feita para prototipagem com os intervalos indicados pelo usuário. Não é uma oferta oficial de turmas e não comprova inscrição, professor, sala ou laboratório. Esses dados devem ser confirmados no SIGA.

## Segundo perfil curricular — Bacharelado em Química

O catálogo oficial do Departamento de Química (2026) apresenta o currículo de referência aprovado em 2006. No segundo perfil constam seis componentes:

| Código | Disciplina | Créditos | Pré-requisito |
|---|---|---:|---|
| 07.107-2 | Química Inorgânica Experimental | 4 práticos | 07.018-1 |
| 07.121-8 | Química Inorgânica dos Elementos | 4 teóricos | 07.022-0 |
| 07.232-0 | Química Orgânica I | 4 teóricos | 07.022-0 |
| 07.408-0 | Química Analítica Clássica Experimental | 4 práticos | 07.406-3 |
| 08.920-6 | Cálculo 2 | 3 teóricos + 1 prático | 08.910-9 |
| 08.940-0 | Séries e Equações Diferenciais | 3 teóricos + 1 prático | 08.910-9 |

A grade sugerida usa 12 blocos de duas horas por semana (24 horas/semana) para representar os 24 créditos do perfil. A alocação de horários é fictícia/demonstrativa e não substitui a grade oficial de matrícula.

## Limites dos dados individuais

O número UFSCar não permite, isoladamente, consultar ou criar um cadastro institucional. O aplicativo não acessa nem automatiza o login no SIGA. Portanto, não são inventadas notas, frequência, salas, professores ou situação de matrícula. O RA informado pelo estudante deve ser inserido no formulário local do dispositivo e não é embutido no código-fonte público.

Para apresentar dados pessoais reais em produção é necessário integração formal com a UFSCar: documentação técnica do SIGA, autenticação institucional, ambiente de homologação, escopo de dados e regras de proteção de dados.

## Fontes oficiais

- [Curso de Química — ProGrad](https://www.prograd.ufscar.br/pt-br/cursos/cursos-oferecidos/quimica/sao-carlos)
- [Catálogo do Bacharelado em Química — 2026 (Departamento de Química)](https://www.dq.ufscar.br/catalogo_bacharelado-qubd-2026.pdf)
- [Matriz curricular — ProGrad](https://www.prograd.ufscar.br/pt-br/assets/arquivos/cursos/cursos-oferecidos/quimica/Quimica%20Sao%20Carlos%20Bacharelado%20Matriz%20Curricular.pdf)
- [Calendário acadêmico 2026 — ProGrad](https://www.prograd.ufscar.br/pt-br/assets/arquivos/estudantes/calendarios/2026/academicos/calendario-2026-cursos-semestrais.pdf/@@download/file/Calend%C3%A1rio%202026%20-%20Cursos%20Semestrais.pdf)
- [SIGA](https://sistemas.ufscar.br/siga)
- [Documentos acadêmicos — ProGrad](https://www.prograd.ufscar.br/pt-br/estudantes/documentos-academicos)
- [Identidade visual — CCS/UFSCar](https://www.ccs.ufscar.br/front-page)

## Desenvolvimento

```bash
flutter pub get
dart analyze
flutter test
flutter build apk --release
flutter build web --release
```

Grade semanal: 24 horas em 12 blocos de duas horas; intervalos não utilizados estão marcados como livres.
