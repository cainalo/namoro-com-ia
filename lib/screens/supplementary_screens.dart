
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/fides_content.dart';
import '../core/fides_theme.dart';
import '../core/fides_links.dart';

class FidesLiturgyScreen extends StatefulWidget {
  const FidesLiturgyScreen({
    super.key,
    required this.content,
    required this.onOpenBible,
    this.embedded = false,
  });
  final FidesContent content;
  final ValueChanged<String> onOpenBible;
  final bool embedded;

  @override
  State<FidesLiturgyScreen> createState() => _FidesLiturgyScreenState();
}

class _FidesLiturgyScreenState extends State<FidesLiturgyScreen> {
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    _date = DateTime.now();
  }

  Future<void> _chooseDate() async {
    final chosen = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2027, 12, 31),
      locale: const Locale('pt', 'BR'),
    );
    if (chosen != null) setState(() => _date = chosen);
  }

  @override
  Widget build(BuildContext context) {
    final calendar = widget.content.liturgicalYears[_date.year];
    FidesJson? day;
    if (calendar != null) {
      final key = _date.year.toString().padLeft(4, '0') + '-' +
          _date.month.toString().padLeft(2, '0') + '-' +
          _date.day.toString().padLeft(2, '0');
      for (final item in (calendar['days'] as List? ?? const []).whereType<Map>()) {
        if (item['date'] == key) {
          day = Map<String, dynamic>.from(item);
          break;
        }
      }
    }
    final title =
        day?['celebration']?['title']?['pt-BR']?.toString() ?? 'Dia sem registro';
    final rank =
        day?['celebration']?['rank']?['name']?['pt-BR']?.toString() ?? '';
    final season =
        day?['season']?['name']?['pt-BR']?.toString() ?? 'Calendário litúrgico';
    final readings = (day?['readings'] as List? ?? const [])
        .whereType<Map>()
        .toList();
    const labels = <String, String>{
      'first-reading': 'Primeira leitura',
      'responsorial-psalm': 'Salmo responsorial',
      'second-reading': 'Segunda leitura',
      'gospel': 'Evangelho',
      'epistle': 'Epístola',
      'lesson': 'Leitura',
    };
    return Scaffold(
      appBar: widget.embedded ? null : AppBar(title: const Text('Liturgia diária')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
        children: [
          const Text('CALENDÁRIO LITÚRGICO DO BRASIL',
              style: TextStyle(
                  color: FidesPalette.clay,
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            _date.day.toString().padLeft(2, '0') + '/' +
                _date.month.toString().padLeft(2, '0') + '/' +
                _date.year.toString(),
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          TextButton.icon(
            onPressed: _chooseDate,
            icon: const Icon(Icons.calendar_month_outlined),
            label: const Text('Escolher outra data'),
          ),
          const SizedBox(height: 10),
          if (day == null)
            const _NoteCard(
                text:
                    'Não há calendário carregado para esta data. Os calendários disponíveis nesta versão são 2026 e 2027.')
          else ...[
            Container(
              decoration: BoxDecoration(
                color: FidesPalette.forest,
                borderRadius: BorderRadius.circular(22),
              ),
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(season.toUpperCase(),
                      style: const TextStyle(
                          color: Color(0xFFE4C995),
                          fontSize: 10,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontFamily: 'serif',
                          fontSize: 25,
                          height: 1.2,
                          fontWeight: FontWeight.w600)),
                  if (rank.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(rank,
                        style: const TextStyle(color: Colors.white70)),
                  ],
                ],
              ),
            ),
            if (day['status'] != null) ...[
              const SizedBox(height: 14),
              _NoteCard(
                text: day['status'] is Map
                    ? (day['status']['text']?['pt-BR'] ?? '').toString()
                    : '',
              ),
            ],
            const SizedBox(height: 22),
            Text('Leituras do dia',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 10),
            ...readings.map((reading) {
              final id = reading['id'].toString();
              final citation = reading['citation'].toString();
              return Card(
                margin: const EdgeInsets.only(bottom: 9),
                child: ListTile(
                  leading: const Icon(Icons.menu_book_outlined,
                      color: FidesPalette.leaf),
                  title: Text(labels[id] ?? id),
                  subtitle: Text(citation),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => widget.onOpenBible(citation),
                ),
              );
            }),
            if ((day['alternatives'] as List? ?? const []).isNotEmpty) ...[
              const SizedBox(height: 14),
              Text('Celebrações alternativas',
                  style: Theme.of(context).textTheme.titleLarge),
              ...(day['alternatives'] as List)
                  .whereType<Map>()
                  .map((item) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                            item['title']?['pt-BR']?.toString() ?? ''),
                        subtitle: Text(item['rank']?['name']?['pt-BR']
                                ?.toString() ??
                            ''),
                      )),
            ],
          ],
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => fidesOpenUrl('https://www.cnbb.org.br/liturgia-diaria/'),
            icon: const Icon(Icons.open_in_new),
            label: const Text('Consultar a liturgia na CNBB'),
          ),
          const SizedBox(height: 8),
          const Text(
            'Calendário romano para o Brasil. A celebração local pode variar por diocese, paróquia ou ocasião própria.',
            style: TextStyle(
                color: FidesPalette.muted, fontSize: 11, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class FidesCelebrationScreen extends StatefulWidget {
  const FidesCelebrationScreen({
    super.key,
    required this.content,
    this.embedded = false,
  });
  final FidesContent content;
  final bool embedded;

  @override
  State<FidesCelebrationScreen> createState() =>
      _FidesCelebrationScreenState();
}

class _FidesCelebrationScreenState extends State<FidesCelebrationScreen> {
  static const _storageKey = 'fides:celebrations:flutter:v1';
  final _title = TextEditingController();
  final _date = TextEditingController();
  final _notes = TextEditingController();
  final Map<String, TextEditingController> _chapters = {};
  final Map<String, TextEditingController> _verses = {};
  final Map<String, TextEditingController> _monitions = {};
  final Map<String, String> _books = {};
  final Map<String, String?> _chants = {};
  List<Map<String, dynamic>> _saved = [];
  String _stage = 'pre-catecumenato';
  bool _loading = true;

  Map<String, dynamic> get _catalog => widget.content.celebrationCatalog;
  List<Map<String, dynamic>> get _groups =>
      ( _catalog['groups'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
  List<Map<String, dynamic>> get _stages =>
      (_catalog['stages'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _date.text = now.day.toString().padLeft(2, '0') + '/' +
        now.month.toString().padLeft(2, '0') + '/' +
        now.year.toString();
    for (final group in _groups) {
      final id = group['id'].toString();
      _chapters[id] = TextEditingController();
      _verses[id] = TextEditingController();
      _monitions[id] = TextEditingController();
      final books = (group['books'] as List? ?? const []).whereType<Map>().toList();
      if (books.isNotEmpty) _books[id] = books.first['id'].toString();
    }
    for (final key in ['entrance', 'response1', 'response2', 'response3', 'final']) {
      _chants[key] = null;
    }
    _loadSaved();
  }

  @override
  void dispose() {
    _title.dispose();
    _date.dispose();
    _notes.dispose();
    for (final item in _chapters.values) {
      item.dispose();
    }
    for (final item in _verses.values) {
      item.dispose();
    }
    for (final item in _monitions.values) {
      item.dispose();
    }
    super.dispose();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      try {
        final parsed = jsonDecode(raw) as List;
        _saved = parsed
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      } catch (_) {
        _saved = [];
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _savePlan() async {
    if (_title.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dê um nome à celebração.')));
      return;
    }
    final readings = <String, dynamic>{};
    final monitions = <String, String>{};
    for (final group in _groups) {
      final id = group['id'].toString();
      final bookId = _books[id];
      final books = (group['books'] as List? ?? const []).whereType<Map>();
      final book = books.where((item) => item['id'] == bookId);
      readings[id] = {
        'book': book.isEmpty ? '' : book.first['name'],
        'abbrev': book.isEmpty ? '' : book.first['abbrev'],
        'chapter': _chapters[id]!.text.trim(),
        'verses': _verses[id]!.text.trim(),
      };
      monitions[id] = _monitions[id]!.text.trim();
    }
    final plan = <String, dynamic>{
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'title': _title.text.trim(),
      'date': _date.text.trim(),
      'stage': _stage,
      'readings': readings,
      'monitions': monitions,
      'chants': _chants,
      'notes': _notes.text.trim(),
    };
    setState(() => _saved.insert(0, plan));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_saved));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Celebração salva neste aparelho.')));
    }
  }

  Future<void> _deletePlan(String id) async {
    setState(() => _saved.removeWhere((plan) => plan['id'] == id));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_saved));
  }

  List<String> get _songs {
    final source = _catalog['songs'];
    if (source is Map && source[_stage] is List) {
      return (source[_stage] as List).whereType<String>().toList();
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
          body: Center(
              child: CircularProgressIndicator(color: FidesPalette.forest)));
    }
    return Scaffold(
      appBar: widget.embedded ? null : AppBar(title: const Text('Preparar celebração')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
        children: [
          const Text('PREPARAÇÃO COMUNITÁRIA',
              style: TextStyle(
                  color: FidesPalette.clay,
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Organize a celebração.',
              style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 8),
          const Text(
            'Reúna as leituras, as monições, os cantos e as anotações em um único roteiro de preparação.',
            style: TextStyle(height: 1.5),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Nome da celebração'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _date,
            decoration: const InputDecoration(
              labelText: 'Data',
              prefixIcon: Icon(Icons.calendar_today_outlined),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _stage,
            decoration: const InputDecoration(labelText: 'Etapa'),
            items: _stages.map((stage) {
              return DropdownMenuItem(
                value: stage['id'].toString(),
                child: Text(stage['label'].toString()),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) setState(() => _stage = value);
            },
          ),
          const SizedBox(height: 24),
          Text('Leituras e monições',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 10),
          ..._groups.map((group) => _buildReadingGroup(group)),
          const SizedBox(height: 22),
          Text('Cantos',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          _buildSong('entrance', 'Canto de entrada'),
          _buildSong('response1', 'Salmo responsorial'),
          _buildSong('response2', 'Aclamação ao Evangelho'),
          _buildSong('response3', 'Canto de comunhão'),
          _buildSong('final', 'Canto final'),
          const SizedBox(height: 18),
          TextField(
            controller: _notes,
            minLines: 3,
            maxLines: 6,
            decoration: const InputDecoration(
              labelText: 'Outras anotações',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _savePlan,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Salvar roteiro'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => fidesOpenUrl(
                'https://neocatechumenaleiter.org/pt-br/evangelizacao/livro-de-cantos-ressuscitou/'),
            icon: const Icon(Icons.library_music_outlined),
            label: const Text('Consultar livro de cantos'),
          ),
          const SizedBox(height: 26),
          Text('Roteiros salvos',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          if (_saved.isEmpty)
            const _NoteCard(
                text:
                    'Os roteiros que você salvar ficarão disponíveis neste aparelho.'),
          ..._saved.map((plan) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.event_note_outlined,
                      color: FidesPalette.leaf),
                  title: Text(plan['title'].toString()),
                  subtitle: Text(
                      plan['date'].toString() + ' · ' + plan['stage'].toString()),
                  trailing: IconButton(
                    tooltip: 'Excluir roteiro',
                    onPressed: () => _deletePlan(plan['id'].toString()),
                    icon: const Icon(Icons.delete_outline,
                        color: FidesPalette.clay),
                  ),
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildReadingGroup(Map<String, dynamic> group) {
    final id = group['id'].toString();
    final books =
        (group['books'] as List? ?? const []).whereType<Map>().toList();
    final selectedBook = _books[id];
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(group['title'].toString(),
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: books.any((book) => book['id'] == selectedBook)
                  ? selectedBook
                  : (books.isEmpty ? null : books.first['id'].toString()),
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Livro'),
              items: books
                  .map((book) => DropdownMenuItem(
                        value: book['id'].toString(),
                        child: Text(book['name'].toString()),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _books[id] = value);
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _chapters[id],
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Capítulo'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _verses[id],
                    decoration:
                        const InputDecoration(labelText: 'Versículos'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _monitions[id],
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Monição',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSong(String key, String label) {
    final songs = _songs;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DropdownButtonFormField<String>(
        value: songs.contains(_chants[key]) ? _chants[key] : null,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        hint: const Text('Escolher canto'),
        items: songs
            .map((song) =>
                DropdownMenuItem(value: song, child: Text(song)))
            .toList(),
        onChanged: (value) => setState(() => _chants[key] = value),
      ),
    );
  }
}

class FidesConscienceScreen extends StatefulWidget {
  const FidesConscienceScreen({super.key, required this.content});
  final FidesContent content;

  @override
  State<FidesConscienceScreen> createState() => _FidesConscienceScreenState();
}

class _FidesConscienceScreenState extends State<FidesConscienceScreen> {
  final Set<String> _considered = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Exame de consciência')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          const Text('PREPARAÇÃO PESSOAL PARA A RECONCILIAÇÃO',
              style: TextStyle(
                  color: FidesPalette.clay,
                  fontSize: 11,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Text('Exame de consciência.',
              style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 10),
          const Text(
            'Peça a luz do Espírito Santo. Leia cada ponto com serenidade, sem escrúpulo e sem pressa. As marcações servem apenas para sua reflexão nesta tela: não são salvas, enviadas ou associadas à sua conta.',
            style: TextStyle(height: 1.55),
          ),
          const SizedBox(height: 18),
          const _NoteCard(
            title: 'Oração inicial',
            text:
                'Vinde, Espírito Santo, iluminai minha consciência para que eu reconheça com verdade meus pecados, confie na misericórdia de Deus e me disponha a uma conversão sincera. Amém.',
          ),
          const SizedBox(height: 18),
          ...widget.content.conscience.map((item) {
            final commandment = item['commandment'].toString();
            final prompts = (item['prompts'] as List? ?? const []);
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(commandment,
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(item['reference'].toString(),
                        style: const TextStyle(
                            color: FidesPalette.clay, fontSize: 12)),
                    const SizedBox(height: 8),
                    ...List.generate(prompts.length, (index) {
                      final key = commandment + '-' + index.toString();
                      return CheckboxListTile(
                        value: _considered.contains(key),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        title: Text(prompts[index].toString(),
                            style: const TextStyle(height: 1.4)),
                        onChanged: (value) => setState(() {
                          if (value == true) {
                            _considered.add(key);
                          } else {
                            _considered.remove(key);
                          }
                        }),
                      );
                    }),
                  ],
                ),
              ),
            );
          }),
          const _NoteCard(
            title: 'Depois do exame',
            text:
                'Desperte a contrição, procure o sacramento da Reconciliação e confesse com simplicidade e sinceridade os pecados de que se recorda. O exame não substitui a confissão nem a absolvição sacramental.',
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => setState(_considered.clear),
            icon: const Icon(Icons.refresh),
            label: const Text('Apagar marcações desta sessão'),
          ),
        ],
      ),
    );
  }
}

class FidesRosaryScreen extends StatefulWidget {
  const FidesRosaryScreen({
    super.key,
    required this.content,
    required this.onOpenBible,
  });
  final FidesContent content;
  final ValueChanged<String> onOpenBible;

  @override
  State<FidesRosaryScreen> createState() => _FidesRosaryScreenState();
}

class _FidesRosaryScreenState extends State<FidesRosaryScreen> {
  int _step = 0;

  String _prayer(String id) {
    final found =
        widget.content.prayers.where((item) => item['id'] == id);
    if (found.isEmpty) return '';
    final lines = found.first['text'] as List? ?? const [];
    return lines.join('\n\n');
  }

  List<Map<String, String>> _buildSteps(Map crown) {
    final steps = <Map<String, String>>[];
    void add(String title, String instruction, String text,
        {String? scripture}) {
      steps.add({
        'title': title,
        'instruction': instruction,
        'text': text,
        if (scripture != null) 'scripture': scripture,
      });
    }

    add('Sinal da Cruz', 'Comece invocando a Santíssima Trindade.',
        _prayer('sign-of-cross'));
    add('Símbolo dos Apóstolos', 'Professe a fé da Igreja.',
        _prayer('apostles-creed'));
    add('Pai-Nosso', 'Na primeira conta grande, reze o Pai-Nosso.',
        _prayer('our-father'));
    for (var i = 1; i <= 3; i++) {
      add('Ave-Maria · ' + i.toString() + ' de 3',
          'Peça o crescimento da fé, da esperança e da caridade.',
          _prayer('hail-mary'));
    }
    add('Glória ao Pai', 'Dê glória à Santíssima Trindade.',
        _prayer('glory-be'));

    final mysteries =
        (crown['mysteries'] as List? ?? const []).whereType<Map>().toList();
    for (var i = 0; i < mysteries.length; i++) {
      final mystery = mysteries[i];
      final number = i + 1;
      add(number.toString() + 'º mistério · ' + mystery['title'].toString(),
          mystery['reflection'].toString(),
          'Contemple em silêncio a vida de Cristo.',
          scripture: mystery['reference'].toString());
      add('Pai-Nosso', 'Na conta grande, reze o Pai-Nosso.',
          _prayer('our-father'));
      for (var bead = 1; bead <= 10; bead++) {
        add('Ave-Maria · ' + bead.toString() + ' de 10',
            'Contemple o mistério enquanto reza.', _prayer('hail-mary'));
      }
      add('Glória ao Pai', 'Conclua a dezena louvando a Trindade.',
          _prayer('glory-be'));
      add(
          'Oração de Fátima',
          'O costume permite acrescentar esta oração.',
          'Ó meu Jesus, perdoai-nos, livrai-nos do fogo do inferno; levai as almas todas para o céu e socorrei principalmente as que mais precisarem.');
    }
    add('Salve-Rainha', 'Conclua o Rosário com a antífona mariana.',
        _prayer('hail-holy-queen'));
    return steps;
  }

  @override
  Widget build(BuildContext context) {
    final weekday = DateTime.now().weekday % 7;
    final crown = widget.content.rosaryMysteries.firstWhere(
      (item) => (item['weekdays'] as List? ?? const []).contains(weekday),
      orElse: () => widget.content.rosaryMysteries.first,
    );
    final steps = _buildSteps(crown);
    final current = steps[_step];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terço do Rosário'),
        actions: [
          TextButton.icon(
            onPressed: () => setState(() => _step = 0),
            icon: const Icon(Icons.refresh, size: 17),
            label: const Text('Recomeçar'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
        children: [
          Text(crown['label'].toString().toUpperCase(),
              style: const TextStyle(
                  color: FidesPalette.clay,
                  fontSize: 11,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Reze com Maria.',
              style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (_step + 1) / steps.length,
              minHeight: 7,
              backgroundColor: FidesPalette.line,
              color: FidesPalette.forest,
            ),
          ),
          const SizedBox(height: 8),
          Text('Passo ' + (_step + 1).toString() + ' de ' + steps.length.toString(),
              style: const TextStyle(color: FidesPalette.muted)),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(current['title']!,
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 10),
                  Text(current['instruction']!,
                      style: Theme.of(context).textTheme.bodyMedium),
                  if (current['scripture'] != null) ...[
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: () =>
                          widget.onOpenBible(current['scripture']!),
                      icon: const Icon(Icons.menu_book_outlined),
                      label: Text('Ler ' + current['scripture']!),
                    ),
                  ],
                  const Divider(height: 28),
                  Text(current['text']!,
                      style: const TextStyle(
                          fontFamily: 'serif', fontSize: 19, height: 1.7)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _step == 0 ? null : () => setState(() => _step--),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Anterior'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    if (_step == steps.length - 1) {
                      setState(() => _step = 0);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Rosário concluído. Deus te abençoe.')),
                      );
                    } else {
                      setState(() => _step++);
                    }
                  },
                  icon: Icon(_step == steps.length - 1
                      ? Icons.check
                      : Icons.arrow_forward),
                  label: Text(_step == steps.length - 1 ? 'Concluir' : 'Próximo'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.text, this.title});
  final String text;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: FidesPalette.surface,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Text(title!,
                  style: const TextStyle(
                      color: FidesPalette.forest,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 7),
            ],
            Text(text, style: const TextStyle(height: 1.55)),
          ],
        ),
      ),
    );
  }
}
