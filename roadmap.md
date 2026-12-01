
# Fides et Oratio — roadmap

## Base Flutter migration
- [x] Native Flutter/Dart application structure
- [x] Preserve original Fides studies, prayers, rosary mysteries and celebration catalog
- [x] Preserve offline Catholic Bible (73 books) and study notes
- [x] Preserve Brazilian liturgical calendars for 2026 and 2027
- [x] Local progress and optional per-user Supabase synchronization
- [x] Android and web build scaffolding

## Product development
- [ ] Validate all screens on small Android phones and tablets
- [ ] Improve Bible search, verse selection, cross-references and reading history
- [ ] Add daily prayer plans and reminders with explicit notification permission
- [ ] Add richer spiritual reading plans and completion history
- [ ] Expand catechesis theme by theme, preserving full treatment of Old and New Testament, Magisterium and patristic tradition
- [ ] Add diocesan/local liturgical calendar overrides where reliable sources are available
- [ ] Improve celebration planner export and sharing
- [ ] Add automated tests for Bible reference resolution, liturgical dates and progress synchronization

## Release quality
- [ ] Configure production Supabase public credentials through secure build variables
- [ ] Verify Android signing and release package identity
- [ ] Run Flutter CI and install the generated APK on a physical Android device
