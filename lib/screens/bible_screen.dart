
import 'package:flutter/material.dart';
import '../core/fides_content.dart';
import '../core/fides_progress.dart';
import '../core/fides_theme.dart';

class FidesBibleLibraryScreen extends StatefulWidget {
  const FidesBibleLibraryScreen({
    super.key,
    required this.content,
    required this.onOpenBook,
  });
  final FidesContent content;
  final ValueChanged<FidesJson> onOpenBook;

  @override
  State<FidesBibleLibraryScreen> createState() =>
      _FidesBibleLibraryScreenState();
}

class _FidesBibleLibraryScreenState extends State<FidesBibleLibraryScreen> {
  final _search = TextEditingController();
  String _testament = 'Todos';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final books = widget.content.bibleBooks.where((book) {
      final text = (book['name'].toString() + ' ' + book['abbrev'].toString())
          .toLowerCase();
      return text.contains(_search.text.trim().toLowerCase()) &&
          (_testament == 'Todos' || book['testament'] == _testament);
    }).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
      children: [
        Text('Bíblia Sagrada',
            style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 6),
        Text('Tradução do Pe. Manuel de Matos Soares · Vulgata Sixto-Clementina',
            style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        Text(
          widget.content.bibleIndex['digitalTextNotice'].toString(),
          style: const TextStyle(
              fontSize: 11, color: FidesPalette.muted, height: 1.45),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _BibleCount(
                value: widget.content.bibleIndex['totalBooks'].toString(),
                label: 'livros',
              ),
            ),
            Expanded(
              child: _BibleCount(
                value: widget.content.bibleIndex['totalChapters'].toString(),
                label: 'capítulos',
              ),
            ),
            Expanded(
              child: _BibleCount(
                value: widget.content.bibleIndex['totalVerses'].toString(),
                label: 'versículos',
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'Buscar livro bíblico…',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 7,
          children: ['Todos', 'AT', 'NT']
              .map((value) => ChoiceChip(
                    label: Text(value == 'AT'
                        ? 'Antigo Testamento'
                        : value == 'NT'
                            ? 'Novo Testamento'
                            : 'Todos'),
                    selected: _testament == value,
                    onSelected: (_) => setState(() => _testament = value),
                  ))
              .toList(),
        ),
        const SizedBox(height: 14),
        ...books.map((book) => Card(
              margin: const EdgeInsets.only(bottom: 7),
              child: ListTile(
                onTap: () => widget.onOpenBook(book),
                leading: CircleAvatar(
                  radius: 19,
                  backgroundColor: FidesPalette.leaf.withOpacity(.13),
                  child: Text(
                    book['abbrev'].toString(),
                    style: const TextStyle(
                        color: FidesPalette.forest,
                        fontSize: 11,
                        fontWeight: FontWeight.w700),
                  ),
                ),
                title: Text(book['name'].toString(),
                    style: const TextStyle(
                        color: FidesPalette.deep,
                        fontWeight: FontWeight.w700)),
                subtitle: Text(
                  book['testament'] == 'AT'
                      ? 'Antigo Testamento'
                      : 'Novo Testamento',
                  style: const TextStyle(
                      color: FidesPalette.muted, fontSize: 12),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(book['chaptersCount'].toString(),
                        style: const TextStyle(
                            color: FidesPalette.forest,
                            fontWeight: FontWeight.w700)),
                    const Text('capítulos',
                        style: TextStyle(
                            color: FidesPalette.muted, fontSize: 10)),
                  ],
                ),
              ),
            )),
        if (books.isEmpty)
          const Padding(
            padding: EdgeInsets.all(22),
            child: Text('Nenhum livro encontrado.'),
          ),
        const SizedBox(height: 12),
        const Text(
          'A transcrição digital é independente e pode conter erros residuais. A indicação histórica de Nihil Obstat e Imprimatur refere-se à edição histórica, não a uma aprovação editorial desta transcrição.',
          style: TextStyle(color: FidesPalette.muted, fontSize: 11, height: 1.45),
        ),
      ],
    );
  }
}

class FidesBibleReaderScreen extends StatefulWidget {
  const FidesBibleReaderScreen({
    super.key,
    required this.content,
    required this.progress,
    this.bookId,
    this.initialChapter = 1,
  });
  final FidesContent content;
  final FidesProgress progress;
  final String? bookId;
  final int initialChapter;

  @override
  State<FidesBibleReaderScreen> createState() => _FidesBibleReaderScreenState();
}

class _FidesBibleReaderScreenState extends State<FidesBibleReaderScreen> {
  late String _bookId;
  late int _chapter;
  late Future<FidesJson> _volumeFuture;
  int? _selectedVerse;

  @override
  void initState() {
    super.initState();
    final books = widget.content.bibleBooks;
    _bookId = widget.bookId ??
        (books.isEmpty ? 'GEN' : books.first['id'].toString());
    _chapter = widget.initialChapter < 1 ? 1 : widget.initialChapter;
    _volumeFuture = _loadVolume();
  }

  Future<FidesJson> _loadVolume() async {
    final book = widget.content.bibleBooks.firstWhere(
      (item) => item['id'] == _bookId,
      orElse: () => widget.content.bibleBooks.first,
    );
    final number = int.tryParse(book['volume'].toString()) ?? 1;
    return widget.content.bibleVolume(number);
  }

  Future<void> _selectBook(String id) async {
    setState(() {
      _bookId = id;
      _chapter = 1;
      _selectedVerse = null;
      _volumeFuture = _loadVolume();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bookMeta = widget.content.bibleBooks.firstWhere(
      (item) => item['id'] == _bookId,
      orElse: () => widget.content.bibleBooks.first,
    );
    final favoriteId = 'bible:' + _bookId + '-' + _chapter.toString();
    return Scaffold(
      appBar: AppBar(
        title: Text(bookMeta['name'].toString()),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Escolher livro',
            icon: const Icon(Icons.library_books_outlined),
            onSelected: _selectBook,
            itemBuilder: (_) => widget.content.bibleBooks
                .map((book) => PopupMenuItem<String>(
                      value: book['id'].toString(),
                      child: Text(book['name'].toString()),
                    ))
                .toList(),
          ),
          AnimatedBuilder(
            animation: widget.progress,
            builder: (_, __) => IconButton(
              tooltip: widget.progress.isFavorite(favoriteId)
                  ? 'Remover capítulo dos salvos'
                  : 'Salvar capítulo',
              onPressed: () => widget.progress.toggleFavorite(favoriteId),
              icon: Icon(widget.progress.isFavorite(favoriteId)
                  ? Icons.bookmark
                  : Icons.bookmark_border),
            ),
          ),
        ],
      ),
      body: FutureBuilder<FidesJson>(
        future: _volumeFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
                child: CircularProgressIndicator(color: FidesPalette.forest));
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(
                child: Text('Não foi possível carregar este volume da Bíblia.'));
          }
          final books = (snapshot.data!['books'] as List? ?? const [])
              .whereType<Map>()
              .toList();
          final selectedBook = books.firstWhere(
            (item) => item['id'] == _bookId,
            orElse: () => books.isEmpty ? <String, dynamic>{} : books.first,
          );
          if (selectedBook.isEmpty) {
            return const Center(child: Text('Livro não encontrado neste volume.'));
          }
          final chapters = selectedBook['chapters'] as Map? ?? const {};
          final chapterCount =
              int.tryParse(selectedBook['chaptersCount'].toString()) ?? 1;
          final chapterKey = _chapter.toString();
          final verses = (chapters[chapterKey] as List? ?? const [])
              .whereType<Map>()
              .toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
            children: [
              Text(
                selectedBook['testament'] == 'AT'
                    ? 'ANTIGO TESTAMENTO'
                    : 'NOVO TESTAMENTO',
                style: const TextStyle(
                    color: FidesPalette.clay,
                    fontSize: 10,
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(selectedBook['name'].toString(),
                  style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 4),
              Text(
                selectedBook['abbrev'].toString() +
                    ' · capítulo ' +
                    _chapter.toString(),
                style: const TextStyle(color: FidesPalette.muted),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Capítulo',
                      style: TextStyle(
                          color: FidesPalette.muted,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(width: 10),
                  DropdownButton<int>(
                    value: _chapter.clamp(1, chapterCount).toInt(),
                    items: List.generate(
                      chapterCount,
                      (index) => DropdownMenuItem(
                        value: index + 1,
                        child: Text((index + 1).toString()),
                      ),
                    ),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _chapter = value;
                          _selectedVerse = null;
                        });
                      }
                    },
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Capítulo anterior',
                    onPressed: _chapter > 1
                        ? () => setState(() {
                              _chapter--;
                              _selectedVerse = null;
                            })
                        : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  IconButton(
                    tooltip: 'Próximo capítulo',
                    onPressed: _chapter < chapterCount
                        ? () => setState(() {
                              _chapter++;
                              _selectedVerse = null;
                            })
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              const Divider(color: FidesPalette.line),
              if (verses.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('Nenhum versículo disponível para este capítulo.'),
                ),
              ...verses.map((verse) {
                final number = int.tryParse(verse['v'].toString()) ?? 0;
                final selected = number == _selectedVerse;
                return InkWell(
                  onTap: () => setState(() => _selectedVerse = number),
                  onLongPress: () => widget.progress.toggleFavorite(favoriteId),
                  child: Container(
                    color: selected
                        ? FidesPalette.gold.withOpacity(.12)
                        : Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 7),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 27,
                          child: Text(
                            number.toString(),
                            style: const TextStyle(
                                color: FidesPalette.gold,
                                fontSize: 12,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            verse['t'].toString(),
                            style: const TextStyle(
                                color: FidesPalette.ink,
                                fontFamily: 'serif',
                                fontSize: 17,
                                height: 1.62),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              if (_selectedVerse != null) ...[
                const SizedBox(height: 14),
                _VerseNotes(
                  bookId: _bookId,
                  chapter: _chapter,
                  verse: _selectedVerse!,
                  notes: widget.content.studyNotes,
                ),
              ],
              const SizedBox(height: 20),
              Text(
                widget.content.bibleIndex['digitalTextNotice'].toString(),
                style: const TextStyle(
                    color: FidesPalette.muted, fontSize: 11, height: 1.5),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _VerseNotes extends StatelessWidget {
  const _VerseNotes({
    required this.bookId,
    required this.chapter,
    required this.verse,
    required this.notes,
  });
  final String bookId;
  final int chapter;
  final int verse;
  final List<FidesJson> notes;

  @override
  Widget build(BuildContext context) {
    final matches = notes.where((note) =>
        note['bookId'] == bookId &&
        note['chapter'] == chapter &&
        (int.tryParse(note['start'].toString()) ?? 0) <= verse &&
        (int.tryParse(note['end'].toString()) ?? 0) >= verse);
    if (matches.isEmpty) {
      return Card(
        color: FidesPalette.paper,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Text(
            'Versículo ' + verse.toString() +
                '. Toque em outro versículo para selecionar.',
            style: const TextStyle(color: FidesPalette.muted),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('NOTA DE ESTUDO',
            style: TextStyle(
                color: FidesPalette.clay,
                fontSize: 10,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        ...matches.map((note) => Card(
              color: FidesPalette.paper,
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(note['title'].toString(),
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(note['comment'].toString()),
                    if (note['tradition'] != null) ...[
                      const SizedBox(height: 9),
                      Text(note['tradition'].toString(),
                          style: const TextStyle(
                              fontStyle: FontStyle.italic, height: 1.5)),
                    ],
                    if (note['catechism'] != null) ...[
                      const SizedBox(height: 8),
                      Text('Catecismo: ' + note['catechism'].toString(),
                          style: const TextStyle(
                              color: FidesPalette.clay,
                              fontWeight: FontWeight.w700,
                              fontSize: 12)),
                    ],
                  ],
                ),
              ),
            )),
      ],
    );
  }
}

class _BibleCount extends StatelessWidget {
  const _BibleCount({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Column(
          children: [
            Text(value,
                style: const TextStyle(
                    color: FidesPalette.forest,
                    fontFamily: 'serif',
                    fontSize: 22,
                    fontWeight: FontWeight.w700)),
            Text(label,
                style: const TextStyle(
                    color: FidesPalette.muted, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
