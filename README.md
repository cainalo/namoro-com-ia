# UFSCar Vida Acadêmica

Aplicativo Flutter para organizar informações acadêmicas de estudantes da Universidade Federal de São Carlos.

## Escopo desta reconstrução

- Aplicativo Android nativo e versão Web.
- Navegação: visão geral, disciplinas, horários, notas, documentos e perfil.
- Dados curriculares públicos do Bacharelado em Química — Campus São Carlos.
- Perfil local: RA e nome opcionais armazenados somente no dispositivo.
- Atalhos para SIGA, ProGrad, catálogo do Departamento de Química e calendário acadêmico.
- Logotipo positivo disponibilizado pela Coordenadoria de Comunicação Social da UFSCar.

## Segundo perfil curricular — Bacharelado em Química

O catálogo oficial do Departamento de Química (2026) apresenta o currículo de referência aprovado em 2006. No segundo perfil constam seis componentes, com 24 créditos e 360 horas curriculares:

| Código | Disciplina | Créditos | Pré-requisito |
|---|---|---:|---|
| 07.107-2 | Química Inorgânica Experimental | 4 práticos | 07.018-1 |
| 07.121-8 | Química Inorgânica dos Elementos | 4 teóricos | 07.022-0 |
| 07.232-0 | Química Orgânica I | 4 teóricos | 07.022-0 |
| 07.408-0 | Química Analítica Clássica Experimental | 4 práticos | 07.406-3 |
| 08.920-6 | Cálculo 2 | 3 teóricos + 1 prático | 08.910-9 |
| 08.940-0 | Séries e Equações Diferenciais | 3 teóricos + 1 prático | 08.910-9 |

Quatro créditos equivalem a 60 horas no semestre conforme a sistemática do catálogo. O catálogo publica ainda horários de referência: 07.107-2 (TER 08/10, QUA 08/10, QUI 08/10); 07.121-8 (TER 14, SEX 08); 07.232-0 (SEG 10, QUI 16); 07.408-0 (TER 08/10, QUA 08/10, QUI 08/10); 08.920-6 (SEG 14, QUA 16); 08.940-0 (TER 16, QUI 14). A grade no app reproduz esses códigos sem convertê-los em horas de relógio. Eles são referências curriculares do catálogo, não confirmação de inscrição individual em turma; o documento não informa a sala do aluno. Turma, professor, sala e horário definitivo devem ser confirmados no SIGA.

## Limites explícitos

O número UFSCar não permite, isoladamente, consultar ou criar um cadastro institucional. O app não acessa nem automatiza o login no SIGA, e esta versão não exibe notas, frequência, salas, professores ou turmas pessoais fictícias.

O perfil é local: RA e nome são salvos nas preferências do dispositivo. Isso não cria conta institucional, não altera matrícula e não sincroniza entre aparelhos. Não grave senhas do SIGA no aplicativo.

Para apresentar dados individuais em produção é necessário acordo formal com a UFSCar e integração autorizada ao SIGA: documentação técnica, autenticação institucional, ambiente de homologação, escopo de dados e regras de proteção de dados.

## Fontes oficiais

- [Curso de Química — ProGrad](https://www.prograd.ufscar.br/pt-br/cursos/cursos-oferecidos/quimica/sao-carlos)
- [Catálogo do Bacharelado em Química — 2026 (Departamento de Química)](https://www.dq.ufscar.br/catalogo_bacharelado-qubd-2026.pdf)
- [Matriz curricular — ProGrad](https://www.prograd.ufscar.br/pt-br/assets/arquivos/cursos/cursos-oferecidos/quimica/Quimica%20Sao%20Carlos%20Bacharelado%20Matriz%20Curricular.pdf)
- [Calendário acadêmico 2026 — ProGrad](https://www.prograd.ufscar.br/pt-br/assets/arquivos/estudantes/calendarios/2026/academicos/calendario-2026-cursos-semestrais.pdf/@@download/file/Calend%C3%A1rio%202026%20-%20Cursos%20Semestrais.pdf)
- [SIGA](https://sistemas.ufscar.br/siga)
- [Documentos acadêmicos — ProGrad](https://www.prograd.ufscar.br/pt-br/estudantes/documentos-academicos)
- [Identidade visual UFSCar — CCS](https://www.ccs.ufscar.br/front-page)

## Desenvolvimento

Requisitos: Flutter stable e Android SDK.

```bash
flutter pub get
dart analyze
flutter test
flutter run
flutter build apk --release
flutter build web --release
```

O workflow verifica o certificado persistente já configurado no repositório. Para distribuição institucional definitiva, substitua-o por uma chave de release sob controle da UFSCar, mantida em segredos protegidos do CI.

## Identidade institucional

O projeto usa a imagem positiva do logotipo publicada pela CCS. A publicação oficial, o nome e a distribuição do aplicativo devem ser validados pela UFSCar, pela área de TI e pela CCS antes de uso institucional.

---

Status: base inicial reconstruída; integração com sistemas institucionais não configurada.

O wrapper Android utiliza a distribuição Gradle 9.5.0 por HTTPS direto.
