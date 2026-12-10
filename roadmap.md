# Roadmap — UFSCar Planner

## Protótipo atual

- [x] Aplicativo Flutter para Android e Web.
- [x] Identidade e textos do produto atualizados para UFSCar Planner.
- [x] Planejador pessoal de provas, trabalhos, leituras e tarefas.
- [x] Edição, conclusão, exclusão e ordenação por prazo.
- [x] Persistência local das atividades no dispositivo.
- [x] Associação opcional das atividades às disciplinas do curso.
- [x] Dados curriculares oficiais do perfil 02 de Bacharelado em Química.
- [x] Grade semanal com os dias e horários reais das disciplinas do perfil 02; as salas são informadas pelo estudante em cada aula.
- [x] Notas e médias calculadas a partir das avaliações registradas.
- [x] Perfil local do estudante.
- [x] Links para SIGA, ProGrad, matriz e calendário.
- [x] Visual com as cores oficiais da UFSCar e marca tipográfica do aplicativo.
- [x] Código organizado em módulos (tema, telas, widgets e serviços).
- [x] Calendário mensal com as atividades da agenda.
- [x] Exportação e importação dos dados pessoais em JSON (backup).
- [x] Painel de progresso por disciplina e semestre.
- [x] Lembretes locais de provas, trabalhos e prazos.
- [x] Escolha de campus, curso, grau e perfil curricular.

## Próximas etapas do produto

- [x] Permitir escolher campus, curso, grau e perfil curricular.
- [x] Criar lembretes e notificações locais.
- [x] Incluir painel de progresso por disciplina e semestre.
- [x] Modo imersivo (barras do Android recolhem com gesto).
- [x] Materiais reais de estudo por disciplina (textos, exercícios, vídeo-aulas).
- [x] Controle de faltas por disciplina com o limite de 25% da UFSCar e alerta de risco.
- [x] Grade semanal visual com blocos por disciplina e marcador do horário atual.
- [x] Próxima aula com contagem regressiva na visão geral.
- [x] Simulador de média final (quanto falta para 6,0, com cenários).
- [x] Resumo do semestre em texto para copiar e compartilhar.

## Backlog — próximas fases

Ordenado por valor para o estudante, sem depender de integração institucional:

- [ ] Exportar o relatório do semestre em PDF (médias, faltas, tarefas e grade).
- [ ] Modo escuro: exige refatorar as cores fixas dos widgets para cores do tema antes de ativar, para não quebrar o visual.
- [ ] Calendário do semestre com os marcos oficiais (início/fim do período, consolidação de notas) e provas marcadas na agenda.
- [ ] Estatísticas de estudo: tempo e sequência de dias estudando por disciplina.
- [ ] Catálogo de outros cursos, campi e perfis da UFSCar (hoje só o 2º perfil de Bacharelado em Química, São Carlos, tem o catálogo carregado).
- [ ] Lembrete de aula: aviso antes da próxima aula com sala e local.
- [ ] Busca global no aplicativo (disciplinas, materiais, tarefas e vídeos).
- [ ] Widget de atalho na tela inicial do Android (próxima aula e próximos prazos).

## Integração institucional — depende de autorização

- [ ] Obter autorização e documentação técnica para integração com o SIGA.
- [ ] Definir autenticação institucional oficial.
- [ ] Importar matrícula, vínculo, curso e perfil curricular.
- [ ] Importar turmas, horários, professores, salas e locais reais.
- [ ] Importar notas, frequência e histórico.
- [ ] Implementar backend seguro, sincronização e trilha de auditoria.
- [ ] Homologar identidade visual e distribuição com a UFSCar.
