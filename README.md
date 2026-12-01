
# Fides et Oratio

Aplicativo católico de formação, leitura da Sagrada Escritura, liturgia e oração, desenvolvido em **Flutter e Dart**.

> Conhecer a fé. Aprender a rezar.

## Módulos

- **Início:** celebração do dia, acesso rápido aos módulos e resumo da jornada.
- **Bíblia Sagrada:** 73 livros, 1.334 capítulos e 35.816 versículos, com leitura offline, navegação por livro e capítulo e notas de estudo.
- **Biblioteca:** 38 estudos bíblicos e catequéticos, com referências às Escrituras, ao Catecismo, ao Magistério e à tradição cristã.
- **Orações:** 17 orações, com textos completos e versões em latim quando disponíveis.
- **Terço:** mistérios gozosos, dolorosos, gloriosos e luminosos; roteiro guiado, referências bíblicas e orações.
- **Exame de consciência:** roteiro de reflexão organizado pelos Dez Mandamentos. As marcações ficam apenas na sessão e não são enviadas.
- **Preparar celebração:** etapas, leituras, monições e catálogo de 250 cantos.
- **Jornada:** favoritos, estudos concluídos e orações concluídas.

Os estudos, orações, Bíblia e calendários são empacotados como assets. O aplicativo não depende de uma página React, de uma PWA ou de um WebView para funcionar.

## Tecnologia

- Flutter / Dart
- Material 3 com identidade editorial própria
- shared_preferences para progresso local
- Supabase Auth e Postgres opcionais para conta individual e sincronização
- url_launcher para documentos e fontes externas
- flutter_svg para a marca vetorial

## Executar

Instale o Flutter stable e configure o Android SDK.

~~~sh
flutter pub get
flutter run
~~~

Para gerar o APK:

~~~sh
flutter build apk --release
~~~

O artefato será gerado em build/app/outputs/flutter-apk/app-release.apk.

Para gerar a versão web:

~~~sh
flutter build web --release
~~~

## Supabase (opcional)

O aplicativo pode ser executado sem credenciais, com progresso armazenado localmente. Para habilitar login individual e sincronização, use as credenciais públicas do projeto Supabase por variáveis de compilação:

~~~sh
flutter run \
  --dart-define=FIDES_SUPABASE_ENABLED=true \
  --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=SUA_CHAVE_PUBLICA
~~~

A tabela public.fides_user_progress guarda somente o progresso do usuário autenticado: estudos concluídos, orações concluídas e favoritos. A migração existente aplica RLS para que cada usuário consulte e altere apenas sua própria linha. Não coloque service-role keys no aplicativo.

## Conteúdo e fontes

- A Bíblia utiliza a transcrição digital da tradução histórica de Pe. Manuel de Matos Soares, baseada na Vulgata Sixto-Clementina. A licença e os créditos do conjunto estão em assets/data/bible/. O aviso de transcrição digital é exibido no aplicativo: a indicação histórica de Nihil Obstat e Imprimatur não é uma aprovação editorial desta transcrição digital.
- Os calendários litúrgicos para o Brasil de 2026 e 2027 e seus créditos estão em assets/data/liturgy/.
- Cada estudo preserva referências e links para documentos e obras indicados. Consulte as fontes originais e considere o contexto de cada texto.

## Estrutura

~~~text
assets/
  data/
    bible/                 # Índice, notas e quatro volumes da Bíblia
    liturgy/               # Calendários de 2026 e 2027
    studies.json
    prayers.json
    conscience.json
    rosary-mysteries.json
    celebration-catalog.json
  images/
    fides-icon.svg
lib/
  core/                    # Conteúdo, progresso, tema e links externos
  screens/                 # Aplicativo, Bíblia e módulos auxiliares
android/
web/
supabase/
  migrations/              # Histórico de migrações preservado
~~~

## Desenvolvimento

- A branch de trabalho é main.
- prod é uma branch de publicação; após a sincronização inicial deste projeto Flutter, não deve receber commits de desenvolvimento.
- Preserve o histórico de migrações do Supabase. Remover arquivos de migração já aplicados não é uma limpeza segura do histórico do banco.
- Não adicione dados pessoais, credenciais ou chaves privadas ao repositório.
