
# Fides et Oratio — project instructions

## Product scope
This repository contains only the Fides et Oratio Catholic study and prayer app. Do not add unrelated products, couple/social-network features, or old project UI.

## Branch discipline
- Develop and commit only on main.
- prod is a publication branch. It was synchronized once with the Flutter migration; do not use it for ordinary development and do not update it again unless the user explicitly requests another release.
- Do not force-push, rewrite published history, or amend/squash published commits.

## Technology
- The application is Flutter/Dart. Do not reintroduce React, Vite, Capacitor, npm, or a WebView wrapper.
- Keep the Android application native through Flutter's Android embedding.
- Preserve Material 3, the Fides visual identity and its paper/forest/gold palette.

## Catholic content
- Preserve source texts and data when refactoring. Do not shorten studies or replace source-backed content with placeholders.
- Keep biblical references tappable where possible.
- Preserve source, license, attribution and transcription notices for Bible and liturgical data.
- For new doctrinal material, prioritize Sacred Scripture, the Catechism, documents of the Magisterium, councils, and reliable patristic sources. Clearly distinguish quotations from paraphrases.

## Backend and data
- The Supabase project is external to the Flutter client. Never put service-role keys or other secrets in the application.
- User progress is private and scoped to the authenticated user with row-level security.
- Do not delete or rewrite migrations that may already have been applied. Keep schema changes additive and transactional.
- The app must remain usable locally when Supabase credentials or network access are unavailable.

## Quality
- Run flutter analyze, flutter test, and Android release build through CI.
- Keep the complete app compilable; do not commit placeholder screens or broken imports.
