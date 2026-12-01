# Roadmap — Fides et Oratio

Atualizado em 1º de dezembro de 2026.

## Produto

- [x] Definir o novo posicionamento: formação católica e oração.
- [x] Definir identidade Fides et Oratio e linguagem visual própria.
- [x] Substituir a página inicial do casal por uma experiência individual.
- [x] Criar autenticação individual com e-mail e senha.
- [x] Adicionar recuperação de senha.
- [x] Organizar a navegação em Hoje, Estudar, Rezar e Jornada.
- [x] Criar uma biblioteca inicial de estudos com referências do Catecismo.
- [x] Criar uma biblioteca inicial de orações tradicionais.
- [x] Criar leitura detalhada, marcação de conclusão e favoritos.
- [x] Criar armazenamento pessoal local e sincronização de progresso no Supabase.
- [x] Atualizar identidade PWA e rótulos Android.
- [x] Preservar o código e as tabelas históricas do produto anterior sem carregá-los na experiência principal.

## Validação antes da publicação

- [ ] Executar `bun run lint`.
- [x] Executar `bun run test` — GitHub Actions, PR #49.
- [x] Executar `bun run build` — GitHub Actions, PR #49.
- [x] Executar `bun run build:android-web` — GitHub Actions, PR #49.
- [x] Executar `bun run cap:sync` e validar o APK Android nativo — workflow 46642308154, build 436.
- [ ] Validar cadastro individual, confirmação de e-mail, login e recuperação de senha no Supabase.
- [ ] Confirmar o deploy da migration `20261130120000_create_fides_user_progress.sql` na branch `prod` (workflow Supabase). A execução 46446802595 falhou em `supabase db push` porque o runner não alcança o banco por IPv6; é necessário configurar a URL de conexão pooler IPv4 no fluxo de deploy.
- [ ] Testar isolamento RLS com dois usuários independentes.
- [ ] Testar sincronização do progresso em dois dispositivos e fallback offline.
- [ ] Revisar as fórmulas de oração e as referências doutrinais antes de ampliar a biblioteca.
- [ ] Validar navegação, contraste, leitura e teclado em Android físico e navegador.
- [x] Gerar APK 2.0.0 build 436; o CI confirmou `applicationId` `com.morados.app.capacitor`, certificado persistente e SHA-256 do artefato.
- [ ] Instalar o build 436 sobre a instalação anterior em um Android físico e confirmar a atualização sem desinstalar.

## Próximos conteúdos

- [ ] Percurso completo pelo Catecismo da Igreja Católica.
- [ ] Percursos de Sagrada Escritura, história da Igreja, concílios, Padres da Igreja e liturgia.
- [ ] Orações por intenção e tempos litúrgicos.
- [ ] Terço com mistérios, meditações e contagem de dezenas.
- [ ] Liturgia das Horas e calendário litúrgico, com fontes e datas verificáveis.
- [ ] Anotações pessoais vinculadas a estudos.
- [ ] Revisão espaçada e questionários de aprendizagem.

## Segurança e dados históricos

O fluxo ativo não utiliza pareamento, convites, mensagens ou dados compartilhados. Módulos, migrations e dados antigos permanecem apenas como histórico técnico; qualquer exclusão definitiva deve ser tratada em uma tarefa separada, com análise de dependências e autorização específica.
