
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/fides_content.dart';
import '../core/fides_progress.dart';
import '../core/fides_theme.dart';
import '../core/fides_links.dart';
import 'bible_screen.dart';
import 'supplementary_screens.dart';





class FidesAuthGate extends StatefulWidget {
  const FidesAuthGate({
    super.key,
    required this.content,
    required this.supabaseEnabled,
  });
  final FidesContent content;
  final bool supabaseEnabled;

  @override
  State<FidesAuthGate> createState() => _FidesAuthGateState();
}

class _FidesAuthGateState extends State<FidesAuthGate> {
  Session? _session;
  StreamSubscription<AuthState>? _subscription;

  @override
  void initState() {
    super.initState();
    if (widget.supabaseEnabled) {
      _session = Supabase.instance.client.auth.currentSession;
      _subscription =
          Supabase.instance.client.auth.onAuthStateChange.listen((event) {
        if (mounted) setState(() => _session = event.session);
      });
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.supabaseEnabled) {
      return FidesShell(content: widget.content, supabaseEnabled: false);
    }
    if (_session == null) {
      return FidesAuthScreen(onAuthenticated: () {
        if (mounted) {
          setState(() =>
              _session = Supabase.instance.client.auth.currentSession);
        }
      });
    }
    return FidesShell(
      content: widget.content,
      supabaseEnabled: true,
      userId: _session!.user.id,
      userEmail: _session!.user.email,
    );
  }
}

class FidesAuthScreen extends StatefulWidget {
  const FidesAuthScreen({super.key, required this.onAuthenticated});
  final VoidCallback onAuthenticated;

  @override
  State<FidesAuthScreen> createState() => _FidesAuthScreenState();
}

class _FidesAuthScreenState extends State<FidesAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  String _mode = 'signin';
  bool _busy = false;
  bool _showPassword = false;
  String? _error;
  String? _message;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
      _message = null;
    });
    try {
      final auth = Supabase.instance.client.auth;
      if (_mode == 'signin') {
        await auth.signInWithPassword(
            email: _email.text.trim(), password: _password.text);
        widget.onAuthenticated();
      } else if (_mode == 'signup') {
        final result = await auth.signUp(
          email: _email.text.trim(),
          password: _password.text,
          data: {'name': _name.text.trim()},
        );
        if (result.session != null) {
          widget.onAuthenticated();
        } else {
          setState(() => _message =
              'Cadastro recebido. Confirme o endereço de e-mail para entrar.');
        }
      } else {
        await auth.resetPasswordForEmail(_email.text.trim());
        setState(() =>
            _message = 'Enviamos as instruções de recuperação para seu e-mail.');
      }
    } on AuthException catch (error) {
      setState(() => _error = error.message);
    } catch (_) {
      setState(() => _error = 'Não foi possível concluir a operação. Tente novamente.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final signup = _mode == 'signup';
    final reset = _mode == 'reset';
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(26, 42, 26, 30),
              children: [
                const FidesBrand(centered: true, large: true),
                const SizedBox(height: 44),
                Text(
                  reset
                      ? 'Recupere seu acesso.'
                      : signup
                          ? 'Comece sua jornada.'
                          : 'Volte ao essencial.',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 10),
                Text(
                  reset
                      ? 'Informe o e-mail associado à sua conta.'
                      : 'Conhecer a fé. Aprender a rezar.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 28),
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (signup) ...[
                        TextFormField(
                          controller: _name,
                          decoration: const InputDecoration(labelText: 'Nome'),
                          textCapitalization: TextCapitalization.words,
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Informe seu nome.'
                                  : null,
                        ),
                        const SizedBox(height: 14),
                      ],
                      TextFormField(
                        controller: _email,
                        decoration: const InputDecoration(
                            labelText: 'E-mail',
                            prefixIcon: Icon(Icons.mail_outline)),
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        validator: (value) => value == null ||
                                !value.contains('@') ||
                                !value.contains('.')
                            ? 'Informe um e-mail válido.'
                            : null,
                      ),
                      if (!reset) ...[
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _password,
                          obscureText: !_showPassword,
                          decoration: InputDecoration(
                            labelText: 'Senha',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                  () => _showPassword = !_showPassword),
                              icon: Icon(_showPassword
                                  ? Icons.visibility_off
                                  : Icons.visibility),
                            ),
                          ),
                          validator: (value) => value == null ||
                                  value.length < (signup ? 8 : 1)
                              ? signup
                                  ? 'Use pelo menos 8 caracteres.'
                                  : 'Informe sua senha.'
                              : null,
                        ),
                      ],
                    ],
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 14),
                  _MessagePanel(text: _error!, isError: true),
                ],
                if (_message != null) ...[
                  const SizedBox(height: 14),
                  _MessagePanel(text: _message!),
                ],
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: FidesPalette.forest,
                    padding: const EdgeInsets.symmetric(vertical: 17),
                  ),
                  child: _busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : Text(reset
                          ? 'Enviar instruções'
                          : signup
                              ? 'Criar conta'
                              : 'Entrar'),
                ),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                            _mode = reset
                                ? 'signin'
                                : signup
                                    ? 'signin'
                                    : 'signup';
                            _error = null;
                            _message = null;
                          }),
                  child: Text(reset
                      ? 'Voltar ao login'
                      : signup
                          ? 'Já tenho uma conta'
                          : 'Criar uma conta'),
                ),
                if (!reset && !signup)
                  TextButton(
                    onPressed: () => setState(() {
                      _mode = 'reset';
                      _message = null;
                      _error = null;
                    }),
                    child: const Text('Esqueci minha senha'),
                  ),
                const SizedBox(height: 24),
                const Text(
                  'Uma conta individual. Seus estudos, orações e favoritos pertencem a você.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: FidesPalette.muted, height: 1.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FidesShell extends StatefulWidget {
  const FidesShell({
    super.key,
    required this.content,
    required this.supabaseEnabled,
    this.userId,
    this.userEmail,
  });
  final FidesContent content;
  final bool supabaseEnabled;
  final String? userId;
  final String? userEmail;

  @override
  State<FidesShell> createState() => _FidesShellState();
}

class _FidesShellState extends State<FidesShell> {
  late final FidesProgress _progress = FidesProgress(
    userId: widget.userId,
    supabaseEnabled: widget.supabaseEnabled,
  );
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _progress.load();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _openStudy(FidesJson study) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => StudyReaderScreen(
        study: study,
        progress: _progress,
        onOpenBible: _openBibleReference,
      ),
    ));
  }

  void _openPrayer(FidesJson prayer) {
    final id = prayer['id'];
    Widget screen;
    if (id == 'rosary') {
      screen = FidesRosaryScreen(
          content: widget.content, onOpenBible: _openBibleReference);
    } else if (id == 'examination-of-conscience') {
      screen = FidesConscienceScreen(content: widget.content);
    } else {
      screen = PrayerReaderScreen(prayer: prayer, progress: _progress);
    }
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  void _openBible({String? bookId, int chapter = 1}) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => FidesBibleReaderScreen(
        content: widget.content,
        bookId: bookId,
        initialChapter: chapter,
        progress: _progress,
      ),
    ));
  }

  void _openBibleReference(String reference) {
    final clean = reference.split('·').first.trim();
    final match = RegExp(r'^(.+?)\s+(\d+)').firstMatch(clean);
    if (match == null) {
      _openBible();
      return;
    }
    final bookName = _normalize(match.group(1)!);
    final chapter = int.tryParse(match.group(2)!) ?? 1;
    const aliases = <String, String>{
      'genesis': 'GEN', 'gen': 'GEN', 'gn': 'GEN',
      'exodus': 'EXO', 'ex': 'EXO',
      'leviticus': 'LEV', 'lev': 'LEV', 'lv': 'LEV',
      'numbers': 'NUM', 'num': 'NUM', 'nm': 'NUM',
      'deuteronomy': 'DEU', 'deut': 'DEU', 'dt': 'DEU',
      'joshua': 'JOS', 'jos': 'JOS', 'js': 'JOS',
      'judges': 'JDG', 'jz': 'JDG',
      'ruth': 'RUT', 'rt': 'RUT',
      '1 samuel': '1SA', '1sm': '1SA', '1sam': '1SA',
      '2 samuel': '2SA', '2sm': '2SA', '2sam': '2SA',
      '1 kings': '1KI', '1rs': '1KI', '1ki': '1KI',
      '2 kings': '2KI', '2rs': '2KI', '2ki': '2KI',
      '1 chronicles': '1CH', '1cr': '1CH', '1chr': '1CH',
      '2 chronicles': '2CH', '2cr': '2CH', '2chr': '2CH',
      'ezra': 'EZR', 'esd': 'EZR',
      'nehemiah': 'NEH', 'neh': 'NEH',
      'tobit': 'TOB', 'tob': 'TOB',
      'judith': 'JDT', 'jdt': 'JDT',
      'esther': 'EST', 'est': 'EST',
      '1 maccabees': '1MA', '1mc': '1MA',
      '2 maccabees': '2MA', '2mc': '2MA',
      'job': 'JOB', 'psalm': 'PSA', 'psalms': 'PSA', 'ps': 'PSA', 'sl': 'PSA',
      'proverbs': 'PRO', 'prov': 'PRO', 'pr': 'PRO',
      'ecclesiastes': 'ECC', 'eccl': 'ECC', 'ecl': 'ECC',
      'song of solomon': 'SNG', 'song of songs': 'SNG', 'canticles': 'SNG',
      'wisdom': 'WIS', 'wis': 'WIS',
      'sirach': 'SIR', 'ecclesiasticus': 'SIR', 'sira': 'SIR',
      'isaiah': 'ISA', 'isa': 'ISA', 'is': 'ISA',
      'jeremiah': 'JER', 'jer': 'JER', 'jr': 'JER',
      'lamentations': 'LAM', 'lam': 'LAM',
      'baruch': 'BAR', 'bar': 'BAR',
      'ezekiel': 'EZE', 'ezek': 'EZE', 'ez': 'EZE',
      'daniel': 'DAN', 'dan': 'DAN', 'dn': 'DAN',
      'hosea': 'HOS', 'hos': 'HOS', 'os': 'HOS',
      'joel': 'JOE', 'joe': 'JOE', 'jl': 'JOE',
      'amos': 'AMO', 'amo': 'AMO',
      'obadiah': 'OBA', 'oba': 'OBA',
      'jonah': 'JON', 'jon': 'JON',
      'micah': 'MIC', 'mic': 'MIC',
      'nahum': 'NAH', 'nah': 'NAH',
      'habakkuk': 'HAB', 'hab': 'HAB',
      'zephaniah': 'ZEP', 'zep': 'ZEP',
      'haggai': 'HAG', 'hag': 'HAG',
      'zechariah': 'ZEC', 'zec': 'ZEC', 'zc': 'ZEC',
      'malachi': 'MAL', 'mal': 'MAL',
      'matthew': 'MAT', 'matt': 'MAT', 'mt': 'MAT',
      'mark': 'MRK', 'mk': 'MRK', 'mc': 'MRK',
      'luke': 'LUK', 'lk': 'LUK', 'lc': 'LUK',
      'john': 'JHN', 'jn': 'JHN', 'jo': 'JHN',
      'acts': 'ACT', 'at': 'ACT',
      'romans': 'ROM', 'rom': 'ROM', 'rm': 'ROM',
      '1 corinthians': '1CO', '1cor': '1CO',
      '2 corinthians': '2CO', '2cor': '2CO',
      'galatians': 'GAL', 'gal': 'GAL', 'gl': 'GAL',
      'ephesians': 'EPH', 'eph': 'EPH', 'ef': 'EPH',
      'philippians': 'PHP', 'phil': 'PHP', 'fl': 'PHP',
      'colossians': 'COL', 'col': 'COL', 'cl': 'COL',
      '1 thessalonians': '1TH', '1thess': '1TH', '1ts': '1TH',
      '2 thessalonians': '2TH', '2thess': '2TH', '2ts': '2TH',
      '1 timothy': '1TI', '1tim': '1TI', '1tm': '1TI',
      '2 timothy': '2TI', '2tim': '2TI', '2tm': '2TI',
      'titus': 'TIT', 'tit': 'TIT', 'tt': 'TIT',
      'philemon': 'PHM', 'phm': 'PHM', 'fm': 'PHM',
      'hebrews': 'HEB', 'heb': 'HEB', 'hb': 'HEB',
      'james': 'JAS', 'jas': 'JAS', 'tg': 'JAS',
      '1 peter': '1PE', '1pet': '1PE', '1pd': '1PE',
      '2 peter': '2PE', '2pet': '2PE', '2pd': '2PE',
      '1 john': '1JN', '1jn': '1JN',
      '2 john': '2JN', '2jn': '2JN',
      '3 john': '3JN', '3jn': '3JN',
      'jude': 'JUD', 'jud': 'JUD', 'jd': 'JUD',
      'revelation': 'REV', 'rev': 'REV', 'apocalypse': 'REV', 'ap': 'REV',
    };
    String? id = aliases[bookName];
    if (id == null) {
      for (final book in widget.content.bibleBooks) {
        if (_normalize(book['abbrev'].toString()) == bookName ||
            _normalize(book['name'].toString()) == bookName) {
          id = book['id'].toString();
          break;
        }
      }
    }
    _openBible(bookId: id, chapter: chapter);
  }

  String _normalize(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'[áàâã]'), 'a')
      .replaceAll(RegExp(r'[éê]'), 'e')
      .replaceAll(RegExp(r'[í]'), 'i')
      .replaceAll(RegExp(r'[óôõ]'), 'o')
      .replaceAll(RegExp(r'[ú]'), 'u')
      .replaceAll('ç', 'c')
      .replaceAll('.', '')
      .trim();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      builder: (context, _) {
        if (_progress.loading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: FidesPalette.forest),
            ),
          );
        }
        final pages = <Widget>[
          FidesHomeScreen(
            content: widget.content,
            progress: _progress,
            onOpenBible: () => _openBible(),
            onOpenBibleReference: _openBibleReference,
            onOpenPrayer: (id) {
              final prayer = widget.content.prayers.firstWhere(
                (item) => item['id'] == id,
              );
              _openPrayer(prayer);
            },
            onOpenLiturgy: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => FidesLiturgyScreen(
                content: widget.content,
                onOpenBible: _openBibleReference,
              ),
            )),
            onOpenRosary: () => _openPrayer(widget.content.prayers
                .firstWhere((item) => item['id'] == 'rosary')),
            onOpenPlanner: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => FidesCelebrationScreen(content: widget.content),
            )),
            onOpenStudy: _openStudy,
          ),
          FidesBibleLibraryScreen(
            content: widget.content,
            onOpenBook: (book) => _openBible(bookId: book['id'].toString()),
          ),
          FidesStudiesScreen(
              content: widget.content,
              progress: _progress,
              onOpenStudy: _openStudy),
          FidesLiturgyScreen(
            content: widget.content,
            onOpenBible: _openBibleReference,
            embedded: true,
          ),
          FidesPrayersScreen(
              content: widget.content,
              progress: _progress,
              onOpenPrayer: _openPrayer),
          FidesCelebrationScreen(content: widget.content, embedded: true),
          FidesJourneyScreen(
            content: widget.content,
            progress: _progress,
            onOpenStudy: _openStudy,
            onOpenPrayer: _openPrayer,
            onOpenBible: (book, chapter) =>
                _openBible(bookId: book, chapter: chapter),
          ),
        ];
        return Scaffold(
          appBar: AppBar(
            titleSpacing: 18,
            title: const FidesBrand(compact: true),
            actions: [
              if (_progress.syncing)
                const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Center(
                    child: SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
              PopupMenuButton<String>(
                tooltip: 'Conta e informações',
                icon: const Icon(Icons.account_circle_outlined),
                onSelected: (value) async {
                  if (value == 'about') {
                    showAboutDialog(
                      context: context,
                      applicationName: 'Fides et Oratio',
                      applicationVersion: '1.0.0',
                      applicationLegalese: 'Conhecer a fé. Aprender a rezar.',
                    );
                  } else if (value == 'logout' && widget.supabaseEnabled) {
                    await Supabase.instance.client.auth.signOut();
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    enabled: false,
                    child: SizedBox(
                      width: 210,
                      child: Text(widget.userEmail ??
                          'Progresso salvo neste aparelho'),
                    ),
                  ),
                  const PopupMenuItem(
                      value: 'about', child: Text('Sobre o aplicativo')),
                  if (widget.supabaseEnabled)
                    const PopupMenuItem(
                        value: 'logout', child: Text('Sair da conta')),
                ],
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: SafeArea(
            top: false,
            child: Column(
              children: [
                if (_progress.syncMessage != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: _MessagePanel(text: _progress.syncMessage!),
                  ),
                Expanded(child: IndexedStack(index: _tab, children: pages)),
              ],
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (index) => setState(() => _tab = index),
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Início'),
              NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book),
                  label: 'Bíblia'),
              NavigationDestination(
                  icon: Icon(Icons.auto_stories_outlined),
                  selectedIcon: Icon(Icons.auto_stories),
                  label: 'Biblioteca'),
              NavigationDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  selectedIcon: Icon(Icons.calendar_month),
                  label: 'Liturgia'),
              NavigationDestination(
                  icon: Icon(Icons.self_improvement_outlined),
                  selectedIcon: Icon(Icons.self_improvement),
                  label: 'Orações'),
              NavigationDestination(
                  icon: Icon(Icons.church_outlined),
                  selectedIcon: Icon(Icons.church),
                  label: 'Preparar'),
              NavigationDestination(
                  icon: Icon(Icons.bookmark_outline),
                  selectedIcon: Icon(Icons.bookmark),
                  label: 'Salvos'),
            ],
          ),
        );
      },
    );
  }
}

class FidesHomeScreen extends StatelessWidget {
  const FidesHomeScreen({
    super.key,
    required this.content,
    required this.progress,
    required this.onOpenBible,
    required this.onOpenBibleReference,
    required this.onOpenPrayer,
    required this.onOpenLiturgy,
    required this.onOpenRosary,
    required this.onOpenPlanner,
    required this.onOpenStudy,
  });

  final FidesContent content;
  final FidesProgress progress;
  final VoidCallback onOpenBible;
  final ValueChanged<String> onOpenBibleReference;
  final ValueChanged<String> onOpenPrayer;
  final VoidCallback onOpenLiturgy;
  final VoidCallback onOpenRosary;
  final VoidCallback onOpenPlanner;
  final ValueChanged<FidesJson> onOpenStudy;

  @override
  Widget build(BuildContext context) {
    final completed =
        progress.completedStudies.length + progress.completedPrayers.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
      children: [
        Text(_greeting(),
            style: const TextStyle(
                color: FidesPalette.clay,
                fontSize: 12,
                letterSpacing: 1.8,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text('Um caminho de fé.',
            style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 6),
        Text('Conhecer a fé. Aprender a rezar.',
            style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 22),
        _FidesDailyCarousel(
          content: content,
          onOpenLiturgy: onOpenLiturgy,
          onOpenBible: onOpenBibleReference,
          onOpenPrayer: onOpenPrayer,
        ),
        const SizedBox(height: 22),
        const _SectionTitle(
            overline: 'COMECE POR AQUI', title: 'A Palavra e a oração'),
        const SizedBox(height: 12),
        _EntryGrid(items: [
          _EntryItem(Icons.menu_book_rounded, 'Bíblia Sagrada',
              '73 livros · leitura offline', onOpenBible),
          _EntryItem(Icons.calendar_month_outlined, 'Liturgia diária',
              'Celebração e leituras do dia', onOpenLiturgy),
          _EntryItem(Icons.brightness_7_outlined, 'Terço guiado',
              'Mistérios e orações passo a passo', onOpenRosary),
          _EntryItem(Icons.church_outlined, 'Preparar celebração',
              'Leituras, monições e cantos', onOpenPlanner),
        ]),
        const SizedBox(height: 24),
        _SectionTitle(
          overline: 'SUA JORNADA',
          title: 'Crescer um dia de cada vez',
          trailing: Text('$completed concluídos',
              style: const TextStyle(
                  color: FidesPalette.muted, fontSize: 12)),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: FidesPalette.leaf.withOpacity(.14),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(Icons.spa_outlined,
                      color: FidesPalette.forest, size: 25),
                ),
                const SizedBox(width: 13),
                const Expanded(
                  child: Text(
                    'O caminho se faz pela escuta da Palavra e pela oração fiel.',
                    style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 16,
                        height: 1.35,
                        color: FidesPalette.deep),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const _SectionTitle(
            overline: 'TEMAS PARA APROFUNDAR', title: 'Da Palavra à vida'),
        const SizedBox(height: 10),
        ...content.studies.take(4).map((study) => _StudyListTile(
              study: study,
              progress: progress,
              onTap: () => onOpenStudy(study),
            )),
        const SizedBox(height: 20),
        const Text(
          'O conteúdo de formação indica referências bíblicas, ao Catecismo e ao Magistério. Consulte sempre os documentos e as fontes indicadas.',
          style: TextStyle(
              color: FidesPalette.muted, fontSize: 12, height: 1.5),
        ),
      ],
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'BOM DIA';
    if (hour < 18) return 'BOA TARDE';
    return 'BOA NOITE';
  }
}


class _FidesDailyCarousel extends StatefulWidget {
  const _FidesDailyCarousel({
    required this.content,
    required this.onOpenLiturgy,
    required this.onOpenBible,
    required this.onOpenPrayer,
  });

  final FidesContent content;
  final VoidCallback onOpenLiturgy;
  final ValueChanged<String> onOpenBible;
  final ValueChanged<String> onOpenPrayer;

  @override
  State<_FidesDailyCarousel> createState() => _FidesDailyCarouselState();
}

class _FidesDailyCarouselState extends State<_FidesDailyCarousel> {
  final PageController _controller = PageController();
  Timer? _timer;
  int _activeIndex = 0;
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 7200), (_) {
      if (_paused || !_controller.hasClients) return;
      final next = (_activeIndex + 1) % 4;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final day = widget.content.liturgicalDay(now);
    final readings = (day?['readings'] as List? ?? const []);
    Map? gospel;
    for (final reading in readings) {
      if (reading is Map && reading['id'] == 'gospel') {
        gospel = reading;
        break;
      }
    }

    final currentMinutes = now.hour * 60 + now.minute;
    const moments = [
      {'hour': 6, 'minute': 0},
      {'hour': 12, 'minute': 0},
      {'hour': 18, 'minute': 0},
    ];
    Map<String, int> nextMoment = moments.first;
    for (final moment in moments) {
      if (moment['hour']! * 60 + moment['minute']! > currentMinutes) {
        nextMoment = moment;
        break;
      }
    }
    final tomorrow = currentMinutes >= 18 * 60;
    final seasonCode =
        day?['season']?['code']?.toString().toLowerCase() ?? '';
    final easter = seasonCode.contains('easter') ||
        seasonCode.contains('paschal') ||
        seasonCode.contains('pascoa');
    final prayerId = easter ? 'regina-caeli' : 'angelus';
    final prayerName = easter ? 'Regina Caeli' : 'Angelus';
    final dateLabel = _dateLabel(now);
    final celebration = day?['celebration']?['title']?['pt-BR']?.toString() ??
        'Caminhar com a Igreja';
    final rank = day?['celebration']?['rank']?['name']?['pt-BR']?.toString();
    final colorCode = day?['celebration']?['color']?.toString().toLowerCase();
    final colorName = const {
          'white': 'branco',
          'green': 'verde',
          'violet': 'roxo',
          'red': 'vermelho',
          'rose': 'rosa',
          'black': 'preto',
        }[colorCode] ??
        colorCode ??
        'não informado';
    final gospelCitation = gospel?['citation']?.toString();

    final slides = <Widget>[
      _CarouselSlide(
        color: FidesPalette.forest,
        eyebrow: 'A IGREJA HOJE',
        icon: Icons.calendar_month_outlined,
        kicker: dateLabel,
        heading: celebration,
        body: (rank == null ? '' : rank + ' · ') + 'Cor litúrgica: ' + colorName,
        actionLabel: 'Ver liturgia de hoje',
        onPressed: widget.onOpenLiturgy,
      ),
      _CarouselSlide(
        color: FidesPalette.deep,
        eyebrow: 'RITMO DE ORAÇÃO',
        icon: Icons.wb_sunny_outlined,
        kicker: 'PRÓXIMO HORÁRIO TRADICIONAL · ' +
            nextMoment['hour']!.toString().padLeft(2, '0') +
            ':' +
            nextMoment['minute']!.toString().padLeft(2, '0') +
            (tomorrow ? ' · AMANHÃ' : ''),
        heading: prayerName,
        body: easter
            ? 'No Tempo Pascal, a antífona mariana pascal substitui o Angelus. Reze com a Igreja a alegria da Ressurreição.'
            : 'Recorde o mistério da Encarnação às 6h, ao meio-dia ou às 18h, unindo sua oração à tradição da Igreja.',
        actionLabel: 'Rezar agora',
        onPressed: () => widget.onOpenPrayer(prayerId),
      ),
      _CarouselSlide(
        color: FidesPalette.leaf,
        eyebrow: 'PALAVRA DO DIA',
        icon: Icons.menu_book_outlined,
        kicker: 'LEITURA DO EVANGELHO',
        heading: gospelCitation ?? 'A Palavra de Deus',
        body: day == null
            ? 'Abra a Bíblia e continue sua leitura na presença de Deus.'
            : 'A passagem proclamada na liturgia de hoje pode ser lida no texto bíblico integrado ao aplicativo.',
        actionLabel: 'Ler na Bíblia',
        onPressed: gospelCitation == null
            ? null
            : () => widget.onOpenBible(gospelCitation),
      ),
      _CarouselSlide(
        color: FidesPalette.clay,
        eyebrow: 'UM CONVITE À ORAÇÃO',
        icon: Icons.spa_outlined,
        kicker: 'JOÃO 15, 4',
        heading: 'Permanecei em mim.',
        body: 'Reserve um instante de silêncio. A vida cristã nasce da comunhão com Cristo e amadurece na caridade.',
        actionLabel: 'Ler a passagem',
        onPressed: () => widget.onOpenBible('Jo 15:4'),
      ),
    ];

    return Column(
      children: [
        SizedBox(
          height: 258,
          child: Listener(
            onPointerDown: (_) => _paused = true,
            onPointerUp: (_) => _paused = false,
            child: PageView(
              controller: _controller,
              onPageChanged: (index) => setState(() => _activeIndex = index),
              children: slides,
            ),
          ),
        ),
        const SizedBox(height: 11),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (index) {
            final active = index == _activeIndex;
            return InkWell(
              onTap: () {
                _controller.animateToPage(
                  index,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                );
              },
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: active ? 22 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: active ? FidesPalette.forest : FidesPalette.line,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  String _dateLabel(DateTime date) {
    const weekdays = [
      'domingo',
      'segunda-feira',
      'terça-feira',
      'quarta-feira',
      'quinta-feira',
      'sexta-feira',
      'sábado',
    ];
    const months = [
      'janeiro',
      'fevereiro',
      'março',
      'abril',
      'maio',
      'junho',
      'julho',
      'agosto',
      'setembro',
      'outubro',
      'novembro',
      'dezembro',
    ];
    return weekdays[date.weekday % 7] +
        ', ' +
        date.day.toString() +
        ' de ' +
        months[date.month - 1];
  }
}

class _CarouselSlide extends StatelessWidget {
  const _CarouselSlide({
    required this.color,
    required this.eyebrow,
    required this.icon,
    required this.kicker,
    required this.heading,
    required this.body,
    required this.actionLabel,
    required this.onPressed,
  });

  final Color color;
  final String eyebrow;
  final IconData icon;
  final String kicker;
  final String heading;
  final String body;
  final String actionLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              right: -18,
              bottom: -20,
              child: Icon(icon, size: 132, color: Colors.white.withOpacity(.07)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 19, 22, 17),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          eyebrow,
                          style: const TextStyle(
                            color: Color(0xFFE4C995),
                            fontSize: 10,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Icon(icon, color: const Color(0xFFE4C995), size: 18),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    kicker,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      letterSpacing: .4,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        heading,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontFamily: 'serif',
                          fontWeight: FontWeight.w600,
                          fontSize: 24,
                          height: 1.15,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 9),
                  TextButton(
                    onPressed: onPressed,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      foregroundColor: const Color(0xFFE4C995),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(actionLabel,
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(width: 5),
                        const Icon(Icons.chevron_right, size: 18),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FidesStudiesScreen extends StatefulWidget {
  const FidesStudiesScreen({
    super.key,
    required this.content,
    required this.progress,
    required this.onOpenStudy,
  });
  final FidesContent content;
  final FidesProgress progress;
  final ValueChanged<FidesJson> onOpenStudy;

  @override
  State<FidesStudiesScreen> createState() => _FidesStudiesScreenState();
}

class _FidesStudiesScreenState extends State<FidesStudiesScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final studies = widget.content.studies.where((item) {
      final text = [
        item['title'],
        item['summary'],
        item['reference'],
        item['category'],
        item['keywords'],
      ].join(' ').toLowerCase();
      return text.contains(query);
    }).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
      children: [
        Text('Biblioteca', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 6),
        Text('Estudos bíblicos e catequéticos para aprofundar a fé.',
            style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 18),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
              hintText: 'Buscar Aliança, Fé, Cristo, Ressurreição…',
              prefixIcon: Icon(Icons.search)),
        ),
        const SizedBox(height: 16),
        Text(studies.length.toString() + ' temas',
            style: const TextStyle(
                color: FidesPalette.muted,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        ...studies.map((study) => _StudyListTile(
              study: study,
              progress: widget.progress,
              onTap: () => widget.onOpenStudy(study),
            )),
        if (studies.isEmpty)
          const Padding(
            padding: EdgeInsets.all(28),
            child: Text('Nenhum tema encontrado.'),
          ),
      ],
    );
  }
}

class FidesPrayersScreen extends StatefulWidget {
  const FidesPrayersScreen({
    super.key,
    required this.content,
    required this.progress,
    required this.onOpenPrayer,
  });
  final FidesContent content;
  final FidesProgress progress;
  final ValueChanged<FidesJson> onOpenPrayer;

  @override
  State<FidesPrayersScreen> createState() => _FidesPrayersScreenState();
}

class _FidesPrayersScreenState extends State<FidesPrayersScreen> {
  final _search = TextEditingController();
  String _category = 'Todas';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = <String>{
      'Todas',
      ...widget.content.prayers.map((item) => item['category'].toString()),
    };
    final query = _search.text.trim().toLowerCase();
    final prayers = widget.content.prayers.where((item) {
      final text = [
        item['title'],
        item['summary'],
        item['category'],
      ].join(' ').toLowerCase();
      return text.contains(query) &&
          (_category == 'Todas' || item['category'] == _category);
    }).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
      children: [
        Text('Orações', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 6),
        Text('Orações tradicionais e práticas da vida espiritual.',
            style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 18),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
              hintText: 'Buscar uma oração…',
              prefixIcon: Icon(Icons.search)),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: categories
                .map((category) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: _category == category,
                        onSelected: (_) =>
                            setState(() => _category = category),
                      ),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: 12),
        ...prayers.map((prayer) => _PrayerListTile(
              prayer: prayer,
              favorite: widget.progress
                  .isFavorite('prayer:' + prayer['id'].toString()),
              onTap: () => widget.onOpenPrayer(prayer),
            )),
      ],
    );
  }
}

class FidesJourneyScreen extends StatelessWidget {
  const FidesJourneyScreen({
    super.key,
    required this.content,
    required this.progress,
    required this.onOpenStudy,
    required this.onOpenPrayer,
    required this.onOpenBible,
  });
  final FidesContent content;
  final FidesProgress progress;
  final ValueChanged<FidesJson> onOpenStudy;
  final ValueChanged<FidesJson> onOpenPrayer;
  final void Function(String?, int) onOpenBible;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
      children: [
        Text('Sua jornada', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 6),
        Text('Leituras concluídas e conteúdos que você guardou.',
            style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(
              child: _StatCard(
                  label: 'Estudos',
                  value: progress.completedStudies.length.toString())),
          const SizedBox(width: 10),
          Expanded(
              child: _StatCard(
                  label: 'Orações',
                  value: progress.completedPrayers.length.toString())),
          const SizedBox(width: 10),
          Expanded(
              child: _StatCard(
                  label: 'Salvos', value: progress.favorites.length.toString())),
        ]),
        const SizedBox(height: 24),
        const _SectionTitle(overline: 'COLEÇÃO PESSOAL', title: 'Salvos'),
        const SizedBox(height: 10),
        if (progress.favorites.isEmpty)
          const _EmptyPanel(
              icon: Icons.bookmark_border,
              text:
                  'Ao salvar um estudo, uma oração ou um capítulo, ele aparecerá aqui.'),
        ...progress.favorites.map((id) {
          final parts = id.split(':');
          if (parts.length < 2) return const SizedBox.shrink();
          final type = parts[0];
          final itemId = parts.sublist(1).join(':');
          if (type == 'study') {
            final found =
                content.studies.where((item) => item['id'] == itemId);
            if (found.isEmpty) return const SizedBox.shrink();
            return _StudyListTile(
                study: found.first,
                progress: progress,
                onTap: () => onOpenStudy(found.first));
          }
          if (type == 'prayer') {
            final found =
                content.prayers.where((item) => item['id'] == itemId);
            if (found.isEmpty) return const SizedBox.shrink();
            return _PrayerListTile(
                prayer: found.first,
                favorite: true,
                onTap: () => onOpenPrayer(found.first));
          }
          if (type == 'bible') {
            final bits = itemId.split('-');
            if (bits.length >= 2) {
              final book = content.bibleBooks
                  .where((item) => item['id'] == bits[0]);
              return ListTile(
                leading: const Icon(Icons.menu_book_outlined),
                title: Text(book.isEmpty
                    ? 'Passagem bíblica'
                    : book.first['name'].toString()),
                subtitle: Text('Capítulo ' + bits[1]),
                onTap: () =>
                    onOpenBible(bits[0], int.tryParse(bits[1]) ?? 1),
              );
            }
          }
          return const SizedBox.shrink();
        }),
        const SizedBox(height: 24),
        const _SectionTitle(overline: 'SEU CAMINHO', title: 'Concluídos'),
        const SizedBox(height: 10),
        ...progress.completedStudies.map((id) {
          final found = content.studies.where((item) => item['id'] == id);
          if (found.isEmpty) return const SizedBox.shrink();
          return ListTile(
            leading:
                const Icon(Icons.check_circle_outline, color: FidesPalette.leaf),
            title: Text(found.first['title'].toString()),
            subtitle: const Text('Estudo concluído'),
            onTap: () => onOpenStudy(found.first),
          );
        }),
        ...progress.completedPrayers.map((id) {
          final found = content.prayers.where((item) => item['id'] == id);
          if (found.isEmpty) return const SizedBox.shrink();
          return ListTile(
            leading:
                const Icon(Icons.check_circle_outline, color: FidesPalette.leaf),
            title: Text(found.first['title'].toString()),
            subtitle: const Text('Oração concluída'),
            onTap: () => onOpenPrayer(found.first),
          );
        }),
      ],
    );
  }
}

class StudyReaderScreen extends StatelessWidget {
  const StudyReaderScreen({
    super.key,
    required this.study,
    required this.progress,
    required this.onOpenBible,
  });
  final FidesJson study;
  final FidesProgress progress;
  final ValueChanged<String> onOpenBible;

  @override
  Widget build(BuildContext context) {
    final id = study['id'].toString();
    final favoriteId = 'study:' + id;
    final sections = (study['sections'] as List? ?? const [])
        .whereType<Map>()
        .toList();
    final magisterium =
        (study['magisterium'] as List? ?? const []).whereType<Map>().toList();
    final tradition =
        (study['tradition'] as List? ?? const []).whereType<Map>().toList();
    final video = study['video'] is Map ? study['video'] as Map : null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Biblioteca'),
        actions: [
          AnimatedBuilder(
            animation: progress,
            builder: (_, __) => IconButton(
              tooltip: progress.isFavorite(favoriteId)
                  ? 'Remover dos salvos'
                  : 'Salvar estudo',
              onPressed: () => progress.toggleFavorite(favoriteId),
              icon: Icon(progress.isFavorite(favoriteId)
                  ? Icons.bookmark
                  : Icons.bookmark_border),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 34),
        children: [
          Text(study['category'].toString().toUpperCase(),
              style: const TextStyle(
                  color: FidesPalette.clay,
                  fontSize: 11,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 9),
          Text(study['title'].toString(),
              style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 10),
          Text(study['summary'].toString(),
              style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 14),
          _ReferenceChips(
              reference: (study['reference'] ?? '').toString(),
              onOpenBible: onOpenBible),
          const SizedBox(height: 20),
          ...sections.map((section) {
            final subs = (section['subsections'] as List? ?? const [])
                .whereType<Map>()
                .toList();
            final body = section['body']?.toString();
            return Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(section['heading'].toString(),
                      style: Theme.of(context).textTheme.headlineSmall),
                  if (body != null) ...[
                    const SizedBox(height: 9),
                    Text(body, style: Theme.of(context).textTheme.bodyLarge),
                    _BibleLinksInText(text: body, onOpenBible: onOpenBible),
                  ],
                  ...subs.map((sub) {
                    final subBody = sub['body'].toString();
                    return Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(sub['heading'].toString(),
                              style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 7),
                          Text(subBody,
                              style: Theme.of(context).textTheme.bodyLarge),
                          _BibleLinksInText(
                              text: subBody, onOpenBible: onOpenBible),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            );
          }),
          if (magisterium.isNotEmpty) ...[
            const _SectionTitle(
                overline: 'DOCUMENTOS E ENSINO',
                title: 'Magistério da Igreja'),
            const SizedBox(height: 10),
            ...magisterium.map((source) => _SourceCard(source: source)),
            const SizedBox(height: 16),
          ],
          if (tradition.isNotEmpty) ...[
            const _SectionTitle(
                overline: 'TESTEMUNHO DOS PRIMEIROS SÉCULOS',
                title: 'Padres e tradição da Igreja'),
            const SizedBox(height: 10),
            ...tradition.map((source) => _SourceCard(source: source)),
          ],
          if (video != null) ...[
            const SizedBox(height: 18),
            Text(video['title'].toString(),
                style: Theme.of(context).textTheme.headlineSmall),
            Text((video['source'] ?? '').toString() +
                '. ' +
                (video['note'] ?? '').toString()),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => fidesOpenUrl(
                  'https://www.youtube.com/watch?v=' + video['id'].toString()),
              icon: const Icon(Icons.play_circle_outline),
              label: const Text('Abrir vídeo'),
            ),
          ],
          const SizedBox(height: 22),
          AnimatedBuilder(
            animation: progress,
            builder: (_, __) {
              final done = progress.isStudyComplete(id);
              return FilledButton.icon(
                onPressed: () => progress.setStudyComplete(id, !done),
                icon: Icon(done
                    ? Icons.check_circle
                    : Icons.check_circle_outline),
                label: Text(done
                    ? 'Estudo concluído'
                    : 'Marcar como concluído'),
              );
            },
          ),
          const SizedBox(height: 8),
          const Text(
            'Este roteiro é uma introdução editorial. Leia as passagens bíblicas e os documentos indicados em seu contexto.',
            style: TextStyle(
                color: FidesPalette.muted, fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class PrayerReaderScreen extends StatefulWidget {
  const PrayerReaderScreen({
    super.key,
    required this.prayer,
    required this.progress,
  });
  final FidesJson prayer;
  final FidesProgress progress;

  @override
  State<PrayerReaderScreen> createState() => _PrayerReaderScreenState();
}

class _PrayerReaderScreenState extends State<PrayerReaderScreen> {
  bool _latin = false;

  @override
  Widget build(BuildContext context) {
    final prayer = widget.prayer;
    final id = prayer['id'].toString();
    final favoriteId = 'prayer:' + id;
    final rawText = _latin && prayer['latinText'] is List
        ? prayer['latinText']
        : prayer['text'];
    final lines = rawText is List ? rawText : const [];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orações'),
        actions: [
          AnimatedBuilder(
            animation: widget.progress,
            builder: (_, __) => IconButton(
              tooltip: widget.progress.isFavorite(favoriteId)
                  ? 'Remover dos salvos'
                  : 'Salvar oração',
              onPressed: () => widget.progress.toggleFavorite(favoriteId),
              icon: Icon(widget.progress.isFavorite(favoriteId)
                  ? Icons.bookmark
                  : Icons.bookmark_border),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
        children: [
          const Icon(Icons.spa_outlined,
              size: 30, color: FidesPalette.gold),
          const SizedBox(height: 12),
          Text(prayer['category'].toString().toUpperCase(),
              style: const TextStyle(
                  color: FidesPalette.clay,
                  fontSize: 11,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(prayer['title'].toString(),
              style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 10),
          Text(prayer['summary'].toString(),
              style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 8),
          Text((prayer['duration'] ?? '').toString(),
              style: const TextStyle(color: FidesPalette.muted)),
          if (prayer['latinText'] is List) ...[
            const SizedBox(height: 14),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Português')),
                ButtonSegment(value: true, label: Text('Latim')),
              ],
              selected: {_latin},
              onSelectionChanged: (selection) =>
                  setState(() => _latin = selection.first),
            ),
          ],
          const SizedBox(height: 22),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: lines
                    .map((line) => Padding(
                          padding: const EdgeInsets.only(bottom: 15),
                          child: Text(
                            line.toString(),
                            style: TextStyle(
                              fontFamily: 'serif',
                              fontSize: 19,
                              height: 1.75,
                              fontStyle: _latin
                                  ? FontStyle.italic
                                  : FontStyle.normal,
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ),
          ),
          if (prayer['note'] != null) ...[
            const SizedBox(height: 18),
            Text(prayer['note'].toString(),
                style: Theme.of(context).textTheme.bodyMedium),
          ],
          if (prayer['source'] != null) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => fidesOpenUrl(prayer['source'].toString()),
              icon: const Icon(Icons.open_in_new),
              label: Text('Consultar fonte: ' +
                  (prayer['sourceLabel'] ?? 'documento').toString()),
            ),
          ],
          const SizedBox(height: 20),
          AnimatedBuilder(
            animation: widget.progress,
            builder: (_, __) {
              final done = widget.progress.isPrayerComplete(id);
              return FilledButton.icon(
                onPressed: () => widget.progress.setPrayerComplete(id, !done),
                icon: Icon(done
                    ? Icons.check_circle
                    : Icons.check_circle_outline),
                label: Text(done
                    ? 'Oração concluída'
                    : 'Marcar como concluída'),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StudyListTile extends StatelessWidget {
  const _StudyListTile({
    required this.study,
    required this.progress,
    required this.onTap,
  });
  final FidesJson study;
  final FidesProgress progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final id = 'study:' + study['id'].toString();
    final title = study['title'].toString();
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(15, 14, 11, 14),
          child: Row(
            children: [
              SizedBox(
                width: 33,
                child: Text(
                  title.isNotEmpty ? title.substring(0, 1).toUpperCase() : '•',
                  style: const TextStyle(
                      color: FidesPalette.gold,
                      fontFamily: 'serif',
                      fontSize: 24),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: FidesPalette.deep,
                            fontWeight: FontWeight.w700,
                            fontSize: 15)),
                    const SizedBox(height: 4),
                    Text(study['summary'].toString(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: FidesPalette.muted,
                            fontSize: 12,
                            height: 1.4)),
                    const SizedBox(height: 4),
                    Text(study['reference'].toString(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: FidesPalette.clay, fontSize: 11)),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              AnimatedBuilder(
                animation: progress,
                builder: (_, __) => Icon(
                  progress.isFavorite(id)
                      ? Icons.bookmark
                      : Icons.chevron_right,
                  color: FidesPalette.leaf,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrayerListTile extends StatelessWidget {
  const _PrayerListTile({
    required this.prayer,
    required this.favorite,
    required this.onTap,
  });
  final FidesJson prayer;
  final bool favorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        onTap: onTap,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: FidesPalette.leaf.withOpacity(.13),
            borderRadius: BorderRadius.circular(14),
          ),
          child:
              const Icon(Icons.spa_outlined, color: FidesPalette.forest),
        ),
        title: Text(prayer['title'].toString(),
            style: const TextStyle(
                fontWeight: FontWeight.w700, color: FidesPalette.deep)),
        subtitle: Text(
            prayer['category'].toString() +
                ' · ' +
                (prayer['duration'] ?? '').toString(),
            style: const TextStyle(color: FidesPalette.muted, fontSize: 12)),
        trailing: Icon(
            favorite ? Icons.bookmark : Icons.chevron_right,
            color: FidesPalette.leaf),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(
      {required this.overline, required this.title, this.trailing});
  final String overline;
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(overline,
                  style: const TextStyle(
                      color: FidesPalette.clay,
                      fontSize: 10,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 5),
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _EntryItem {
  const _EntryItem(this.icon, this.title, this.subtitle, this.onTap);
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
}

class _EntryGrid extends StatelessWidget {
  const _EntryGrid({required this.items});
  final List<_EntryItem> items;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.1,
      ),
      itemBuilder: (_, index) {
        final item = items[index];
        return Card(
          child: InkWell(
            onTap: item.onTap,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(item.icon, color: FidesPalette.leaf, size: 24),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title,
                          style: const TextStyle(
                              color: FidesPalette.deep,
                              fontWeight: FontWeight.w700,
                              fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(item.subtitle,
                          style: const TextStyle(
                              color: FidesPalette.muted,
                              fontSize: 11,
                              height: 1.3)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ReferenceChips extends StatelessWidget {
  const _ReferenceChips(
      {required this.reference, required this.onOpenBible});
  final String reference;
  final ValueChanged<String> onOpenBible;

  @override
  Widget build(BuildContext context) {
    final parts = reference
        .split('·')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .take(8)
        .toList();
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: parts
          .map((part) => ActionChip(
                label: Text(part, style: const TextStyle(fontSize: 11)),
                onPressed: () => onOpenBible(part),
                backgroundColor: FidesPalette.surface,
                side: const BorderSide(color: FidesPalette.line),
              ))
          .toList(),
    );
  }
}

class _BibleLinksInText extends StatelessWidget {
  const _BibleLinksInText({required this.text, required this.onOpenBible});
  final String text;
  final ValueChanged<String> onOpenBible;

  @override
  Widget build(BuildContext context) {
    final refs = RegExp(
      r'\b(?:Gn|Ex|Lv|Nm|Dt|Js|Jz|Rt|1Sm|2Sm|1Rs|2Rs|1Cr|2Cr|Esd|Ne|Tb|Jt|Est|1Mc|2Mc|Jó|Sl|Pr|Ecl|Ct|Sb|Eclo|Is|Jr|Lm|Br|Ez|Dn|Os|Jl|Am|Abd|Jn|Mq|Na|Hab|Sf|Ag|Zc|Ml|Mt|Mc|Lc|Jo|At|Rm|1Cor|2Cor|Gl|Ef|Fl|Cl|1Ts|2Ts|1Tm|2Tm|Tt|Fm|Hb|Tg|1Pd|2Pd|1Jo|2Jo|3Jo|Jd|Ap)\s+\d+[:.]\d+(?:\s*[-–]\s*\d+)?',
    ).allMatches(text).map((m) => m.group(0)!).toSet().take(10).toList();
    if (refs.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 5,
        runSpacing: 4,
        children: refs
            .map((ref) => TextButton(
                  onPressed: () => onOpenBible(ref),
                  style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 7)),
                  child: Text('Abrir ' + ref,
                      style: const TextStyle(fontSize: 11)),
                ))
            .toList(),
      ),
    );
  }
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({required this.source});
  final Map source;

  @override
  Widget build(BuildContext context) {
    final author = (source['author'] ?? '').toString();
    final work = (source['work'] ?? '').toString();
    final heading = (source['title'] ??
            (work.isEmpty ? author : author + ' — ' + work))
        .toString();
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(heading,
                style: const TextStyle(
                    color: FidesPalette.deep, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(source['reference'].toString(),
                style: const TextStyle(
                    color: FidesPalette.clay, fontSize: 12)),
            if (source['quotation'] != null) ...[
              const SizedBox(height: 8),
              Text('“' + source['quotation'].toString() + '”',
                  style: const TextStyle(
                      fontFamily: 'serif',
                      fontSize: 17,
                      fontStyle: FontStyle.italic)),
            ],
            const SizedBox(height: 7),
            Text(source['note'].toString(),
                style: Theme.of(context).textTheme.bodyMedium),
            TextButton.icon(
              onPressed: () => fidesOpenUrl(source['url'].toString()),
              icon: const Icon(Icons.open_in_new, size: 16),
              label: const Text('Consultar documento'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8),
        child: Column(
          children: [
            Text(value,
                style: const TextStyle(
                    color: FidesPalette.forest,
                    fontFamily: 'serif',
                    fontSize: 25,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            Text(label,
                style: const TextStyle(
                    color: FidesPalette.muted, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            Icon(icon, color: FidesPalette.leaf, size: 26),
            const SizedBox(height: 10),
            Text(text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: FidesPalette.muted, height: 1.5)),
          ],
        ),
      ),
    );
  }
}

class _MessagePanel extends StatelessWidget {
  const _MessagePanel({required this.text, this.isError = false});
  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final color = isError ? FidesPalette.clay : FidesPalette.leaf;
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(.1),
        border: Border.all(color: color.withOpacity(.32)),
        borderRadius: BorderRadius.circular(13),
      ),
      padding: const EdgeInsets.all(13),
      child: Text(text,
          style: TextStyle(
              color: isError ? FidesPalette.clay : FidesPalette.deep)),
    );
  }
}

class FidesBrand extends StatelessWidget {
  const FidesBrand({
    super.key,
    this.compact = false,
    this.centered = false,
    this.large = false,
  });
  final bool compact;
  final bool centered;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final markSize = large ? 62.0 : compact ? 34.0 : 42.0;
    return Row(
      mainAxisAlignment:
          centered ? MainAxisAlignment.center : MainAxisAlignment.start,
      mainAxisSize: centered ? MainAxisSize.max : MainAxisSize.min,
      children: [
        SizedBox(
          width: markSize,
          height: markSize,
          child: SvgPicture.asset(
            'assets/images/fides-icon.svg',
            fit: BoxFit.contain,
            placeholderBuilder: (_) => Container(
              decoration: BoxDecoration(
                color: FidesPalette.forest,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text('f',
                  style: TextStyle(
                      color: FidesPalette.gold,
                      fontFamily: 'serif',
                      fontSize: markSize * .7)),
            ),
          ),
        ),
        if (!compact || large) ...[
          const SizedBox(width: 9),
          RichText(
            text: TextSpan(
              style: TextStyle(
                  fontFamily: 'serif',
                  color: FidesPalette.forest,
                  fontWeight: FontWeight.w600,
                  fontSize: large ? 26 : 19),
              children: const [
                TextSpan(text: 'Fides '),
                TextSpan(
                    text: 'et',
                    style: TextStyle(
                        color: FidesPalette.gold,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w400)),
                TextSpan(text: ' Oratio'),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
