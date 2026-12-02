# UFSCar Vida Acadêmica

Aplicativo Flutter nativo para Android e Web, com início, disciplinas, horários, notas, documentos e perfil.

> **Protótipo demonstrativo.** A grade pessoal e o boletim de exemplo foram preenchidos para demonstração, conforme solicitado. Não são informações emitidas pela UFSCar nem registros reais do SIGA. As salas e laboratórios são nomes fictícios.

## Curso e perfil curricular

Dados oficiais da ProGrad para o Bacharelado em Química — Campus São Carlos: presencial, turno integral, duração de 8 semestres e carga horária total de 2.910 horas.

O projeto pedagógico publicado pela ProGrad descreve seis componentes no perfil curricular 02, totalizando 24 créditos:

| Código | Disciplina | Créditos | Pré-requisito |
|---|---|---:|---|
| 07.232-0 | Química Orgânica I | 4 teóricos | 07.022-0 — Química Geral |
| 07.121-8 | Química Inorgânica dos Elementos | 4 teóricos | 07.022-0 — Química Geral |
| 07.408-0 | Química Analítica Clássica Experimental | 4 práticos | 07.406-3 — Química Analítica Geral |
| 07.107-2 | Química Inorgânica Experimental | 4 práticos | 07.018-1 — Química Experimental Geral |
| 08.940-1 | Séries e Equações Diferenciais | 3 teóricos + 1 prático | 08.910-9 — Cálculo 1 |
| 08.920-6 | Cálculo 2 | 3 teóricos + 1 prático | 08.910-9 — Cálculo 1 |

## Grade semanal simulada

Distribuída nos horários informados pelo estudante. Cada componente ocupa dois blocos de duas horas, totalizando 4 horas semanais por disciplina e 24 horas semanais de aula. Os demais períodos ficam reservados para estudo independente.

| Dia | Horário | Atividade |
|---|---|---|
| Segunda | 08:00–10:00 | Química Inorgânica dos Elementos |
| Segunda | 10:00–12:00 | Química Orgânica I |
| Segunda | 14:00–16:00 | Cálculo 2 |
| Segunda | 16:00–18:00 | Estudo independente |
| Terça | 08:00–10:00 | Química Inorgânica Experimental |
| Terça | 10:00–12:00 | Química Inorgânica Experimental — bloco duplo |
| Terça | 14:00–16:00 | Séries e Equações Diferenciais |
| Terça | 16:00–18:00 | Química Inorgânica dos Elementos |
| Quarta | 08:00–10:00 | Química Analítica Clássica Experimental |
| Quarta | 10:00–12:00 | Química Analítica Clássica Experimental — bloco duplo |
| Quarta | 14:00–16:00 | Química Orgânica I |
| Quarta | 16:00–18:00 | Estudo independente |
| Quinta | 08:00–10:00 | Cálculo 2 |
| Quinta | 10:00–12:00 | Séries e Equações Diferenciais |
| Quinta | 14:00–16:00 | Estudo independente |
| Quinta | 16:00–18:00 | Estudo independente |
| Sexta | 14:00–16:00 | Estudo independente |
| Sexta | 16:00–18:00 | Estudo independente |

Os nomes DQ-01, DQ-02, DM-01, DQ-L1 e DQ-L2 são apenas exemplos de local, não salas reais confirmadas do campus. Docente, turma, número de matrícula e sala definitiva precisam ser importados do SIGA com autorização institucional.

## Notas e frequência

A tela de boletim possui exemplos de P1, P2, média parcial e frequência para as seis disciplinas. Todos os números são **fictícios**, criados exclusivamente para demonstrar a interface; não representam notas do estudante e não devem ser usados como histórico acadêmico.

## Perfil do estudante

O formulário permite salvar nome e RA localmente no aparelho. Isso não cria uma conta institucional, não registra matrícula na UFSCar e não conecta ao SIGA. Não armazene a senha do SIGA no app.

## Fontes oficiais

- [Curso de Química — ProGrad](https://www.prograd.ufscar.br/pt-br/cursos/cursos-oferecidos/quimica/sao-carlos)
- [Projeto Pedagógico do Bacharelado em Química — ProGrad (Apêndice A, perfil 02)](https://www.prograd.ufscar.br/pt-br/assets/arquivos/cursos/cursos-oferecidos/quimica/quimica-bacharelado-sao-carlos-projeto-pedagogico.pdf/@@download/file/Qu%C3%ADmica%20Bacharelado%20S%C3%A3o%20Carlos%20Projeto%20Pedag%C3%B3gico.pdf)
- [Matriz curricular — ProGrad](https://www.prograd.ufscar.br/pt-br/assets/arquivos/cursos/cursos-oferecidos/quimica/Quimica%20Sao%20Carlos%20Bacharelado%20Matriz%20Curricular.pdf)
- [Calendário acadêmico 2026 — ProGrad](https://www.prograd.ufscar.br/pt-br/assets/arquivos/estudantes/calendarios/2026/academicos/calendario-2026-cursos-semestrais.pdf/@@download/file/Calend%C3%A1rio%202026%20-%20Cursos%20Semestrais.pdf)
- [SIGA](https://sistemas.ufscar.br/siga)
- [Identidade visual UFSCar — CCS](https://www.ccs.ufscar.br/)

## Desenvolvimento

```bash
flutter pub get
dart analyze
flutter test
flutter run
flutter build apk --release
flutter build web --release
```

A versão Android é gerada pelo GitHub Actions. A integração de dados individuais com o SIGA depende de autorização e documentação técnica da Universidade.

Build do protótipo: Android APK e Web são produzidos pelo workflow do GitHub Actions na branch `main`.
