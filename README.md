# Fides et Oratio

**Conhecer a fé. Aprender a rezar.**

Fides et Oratio é um aplicativo individual de formação católica e oração. Seu conteúdo é apresentado a partir da fé professada pela Igreja Católica, com referências ao Catecismo da Igreja Católica e, sempre que possível, links para fontes oficiais da Santa Sé.

## Experiência

- **Hoje:** acesso rápido a um estudo em destaque e a uma oração.
- **Estudar:** biblioteca de temas sobre Revelação, fé, Sagrada Escritura e Tradição, Igreja, sacramentos, vida espiritual e doutrina católica.
- **Rezar:** orações tradicionais, com leitura confortável e marcação de conclusão.
- **Jornada:** acompanhamento pessoal de estudos concluídos, orações e itens salvos.

A conta é individual: cada pessoa cria seu próprio acesso com um e-mail e uma senha. Não existe cadastro em casal, pareamento ou dependência de uma segunda conta.

## Conteúdo e fontes

Os roteiros de estudo são introduções editoriais e não substituem a leitura das fontes. Cada tema indica os parágrafos correspondentes do Catecismo da Igreja Católica; o leitor pode abrir o texto oficial no site da Santa Sé.

A seleção inicial de conteúdos inclui:
- Revelação divina e resposta da fé (CIC 50–73; 142–165).
- Sagrada Escritura, Sagrada Tradição e Magistério (CIC 74–100).
- O mistério da Igreja (CIC 748–810).
- Sacramentos (CIC 1113–1131).
- Oração cristã (CIC 2558–2565).
- Maria na vida da Igreja (CIC 963–975).

As orações apresentadas são fórmulas tradicionais da vida da Igreja. O aplicativo deve preservar os textos aprovados e suas formas reconhecidas, distinguindo claramente a oração oficial de qualquer comentário editorial.

## Dados e privacidade

- Supabase Auth mantém uma conta por usuário.
- O progresso é guardado por usuário em `public.fides_user_progress`, com Row Level Security para permitir que cada conta leia e altere somente o próprio registro.
- Uma cópia local permite manter o progresso disponível no dispositivo.
- Não são criados vínculos entre usuários.
- A migration de progresso está em `supabase/migrations/20261130120000_create_fides_user_progress.sql`. Ela segue o fluxo de integração GitHub → Supabase configurado no repositório e só deve ser considerada aplicada após confirmação do deploy.

## Stack

- React 19 e TypeScript
- Vite 8 e Tailwind CSS 4
- TanStack Router e TanStack Query
- Supabase para autenticação e progresso individual
- Capacitor 8 para Android
- Vitest e Testing Library

## Desenvolvimento

O projeto usa Bun e mantém o lockfile `bun.lock`.

```sh
bun install
bun run dev
```

Validação e compilação:

```sh
bun run test
bun run lint
bun run build
bun run build:android-web
bun run cap:sync
```

A configuração do cliente Supabase usa a chave publicável do projeto. Não colocar chaves privadas ou segredos no código do cliente ou no repositório.

## Android

A versão Android é empacotada com Capacitor. O nome exibido foi alterado para Fides et Oratio. O applicationId foi mantido como `com.morados.app.capacitor` nesta transição para preservar a possibilidade de atualização das instalações Android existentes; uma troca de applicationId exigiria tratar o app como um pacote separado.

O APK é produzido pelo workflow de build Android do GitHub Actions. Não declarar uma versão Android como validada em aparelho sem executar o build e testar em dispositivo físico.

## Arquitetura

- `src/routes/`: rotas TanStack.
- `src/components/FidesEtOratioApp.tsx`: autenticação, navegação e experiência principal.
- `src/styles/fides-et-oratio.css`: identidade visual isolada.
- `src/integrations/supabase/`: cliente Supabase e tipos.
- `supabase/migrations/`: alterações versionadas do banco.
- `public/manifest.webmanifest`, `public/fides-icon.svg` e `public/fides-sw.js`: identidade PWA.

O código histórico do produto anterior permanece no repositório, mas não faz parte da navegação nem do fluxo de autenticação da experiência Fides et Oratio.
