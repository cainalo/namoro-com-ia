# Roadmap do Morados

Atualizado em 1º de dezembro de 2026. A auditoria e a direção inicial da transformação estão em [docs/TRANSFORMACAO_MORADOS.md](docs/TRANSFORMACAO_MORADOS.md).

## Transformação do produto

- [x] Auditar módulos, estrutura, estilos, testes e pendências conhecidas.
- [x] Documentar direção de produto e critérios de qualidade.
- [ ] Definir e aprovar a identidade visual autoral do Morados.
- [ ] Construir tokens e documentação do design system.
- [ ] Mapear e organizar a cascata CSS sem alterar o resultado visual por acidente.
- [ ] Adicionar testes de interface e regressão para Feed, Conversa, Memórias, Planos e Casa.
- [x] Implementar pilotos visuais próprios para Feed e Memórias, preservando seus fluxos; validação visual no navegador e Android pendente.
- [x] Implementar o piloto visual próprio da Conversa, preservando o cabeçalho de ícones e as preferências do casal.
- [x] Implementar o piloto visual de Planos como agenda responsiva, mantendo calendário, filtros, privacidade e operações existentes; validação visual em navegador e Android pendente.
- [x] Preparar acesso antecipado do criador a Feed e Conversa em casal pendente; a aplicação da migration no Supabase ainda precisa ser confirmada.
- [ ] Transformar os demais módulos gradualmente, preservando suas funções e dando a cada um uma linguagem própria.
- [x] Implementar o piloto visual de Jogos: biblioteca, briefings individuais, escolha de modalidade e pausa; revisão de cada experiência e suas telas de resultado continua pendente.
- [x] Documentar o padrão permanente de qualidade para design, programação, acessibilidade, testes e playtests de todos os jogos em `docs/PADRAO_QUALIDADE_JOGOS.md`.
- [ ] Fazer uma revisão completa de cada jogo com ficha de design, teste de usabilidade e validação dos modos.
- [x] Concluir a revisão funcional automatizada do Lig 4 local: resultados em tela inteira para vitória, derrota e empate; reinício e retorno à biblioteca; empate validado com uma sequência legal de 42 jogadas sem vencedor. Playtest manual ainda pendente.
- [x] Concluir o piloto do resultado online do Lig 4: vitória/derrota/empate em tela inteira, revisão do tabuleiro, retorno à partida em andamento e nova partida sem apagar o histórico.
- [x] Revisar Damas brasileiras nos modos individual, presencial e online: tela integral de resultado, identificação correta de modalidade, histórico do motor sincronizado e empates regulamentares.
- [x] Revisar Isto ou aquilo? nas modalidades individual, presencial e online: perfil de preferências solo consistente; resultado em tela inteira com pontuação e revisão das respostas; passagem do aparelho sem revelar a escolha anterior; validação automática para exigir as duas respostas em todas as perguntas.
- [x] Ampliar o Desafio do dia local/individual para 20 missões com objetivo e duração sugerida, com encerramento em tela inteira; no online, manter histórico/realtime e apresentar resultado integral quando ambos concluem.
- [x] Validar automaticamente a conclusão do Desafio do dia nas modalidades local, individual e online, incluindo chegada da confirmação do parceiro por realtime.
- [ ] Executar playtest manual do Lig 4 solo e presencial, avaliando clareza, equilíbrio, ritmo e controles em tela pequena.
- [ ] Executar playtest manual das três modalidades do Desafio do dia em dois aparelhos e avaliar clareza das instruções e ritmo das missões.

## Confiabilidade e funcionalidades

- [x] Criar um atualizador Android nativo exclusivo do canal Morados, com SHA-256 antes da instalação e filtro que ignora releases do Fides et Oratio.
- [x] Separar a lógica de seleção de releases e cobrir com testes a distinção entre canais Morados/Fides.
- [x] Preservar o `applicationId` Android `com.morados.app.capacitor` e exigir a chave de assinatura persistente no workflow dedicado.
- [ ] Executar o workflow dedicado a partir de `prod`, confirmar a recuperação da chave original e revisar a release gerada.
- [ ] Instalar a nova build sobre a instalação existente em aparelho físico e confirmar a atualização sem desinstalar.

- [ ] Verificar a aplicação da migration `20261114000000` no Supabase e validar as RPCs relacionadas.
- [ ] Validar cadastro, pareamento e recuperação de estado com duas contas.
- [ ] Revisar exclusão segura de conta, perfil, publicações e mídia.
- [ ] Testar sincronização online de cada jogo, individualmente, com duas contas e dois aparelhos.
- [x] Implementar no código a negociação de chamadas de áudio/vídeo com `RTCPeerConnection`, sinalização privada por Supabase Realtime e obtenção de servidores ICE por Edge Function autenticada.
- [ ] Validar chamadas reais entre duas contas e aparelhos (convite, resposta, recusa, encerramento, permissões, reconexão e redes restritivas); confirmar a aplicação da migration `20261117120000_private_couple_call_signaling.sql`, as políticas Realtime e a configuração TURN no projeto de produção.
- [ ] Implementar notificações push para chamadas recebidas quando a conversa não estiver aberta ou o aplicativo estiver em segundo plano/fechado.
- [ ] Adicionar testes E2E para os fluxos críticos.
- [ ] Validar acessibilidade, desempenho e comportamento em telas pequenas, tablets e desktop.
- [ ] Testar a versão Android em dispositivo físico antes de declarar uma entrega validada em aparelho.

## Entregas já existentes

- [x] Aplicativo React/TypeScript com Supabase próprio e empacotamento Capacitor Android.
- [x] Navegação principal e módulos Feed, Conversa, Memórias, Planos, Casa, Perfil e Jogos.
- [x] Catálogo com 14 jogos e fluxo de entrada individual.
- [x] APK Android build 379 (versão 1.4.4), com assinatura verificada no workflow; release publicada em 22 de novembro de 2026.
